package dev.arca.mlkit_text_recognition

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Color
import android.graphics.ImageFormat
import android.graphics.Rect
import android.graphics.pdf.PdfRenderer
import android.net.Uri
import android.os.ParcelFileDescriptor
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.Text
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.TextRecognizer
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import io.flutter.embedding.engine.plugins.FlutterPlugin
import java.io.File
import kotlin.math.roundToInt
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.tasks.await
import kotlinx.coroutines.withContext

/**
 * Android Flutter plugin for offline Google ML Kit Text Recognition using Pigeon Native Interop (JNI).
 */
class MlkitTextRecognitionPlugin : FlutterPlugin, MlkitTextRecognitionHostApi {
  private var applicationContext: Context? = null
  private val recognizerLock = Any()
  private var recognizer: TextRecognizer? = null

  override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    applicationContext = binding.applicationContext
    MlkitTextRecognitionHostApiRegistrar().register(this, binding)
  }

  override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    MlkitTextRecognitionHostApiRegistrar().unregister(this, binding)
    applicationContext = null
    synchronized(recognizerLock) {
      recognizer?.close()
      recognizer = null
    }
  }

  private fun getOrCreateRecognizer(): TextRecognizer {
    synchronized(recognizerLock) {
      val existing = recognizer
      if (existing != null) {
        return existing
      }
      return TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS).also {
        recognizer = it
      }
    }
  }

  private fun requireContext(): Context {
    return applicationContext
      ?: throw FlutterError(
        code = "not-attached",
        message = "MlkitTextRecognitionPlugin is not attached to a Flutter engine.",
      )
  }

  override suspend fun recognizeFromFile(filePath: String): WireMlkitOcrResult =
    withContext(Dispatchers.IO) {
      val context = requireContext()
      val file = File(filePath)
      if (!file.exists() || !file.isFile) {
        throw FlutterError(
          code = "file-not-found",
          message = "Image file does not exist: $filePath",
        )
      }
      val image =
        try {
          InputImage.fromFilePath(context, Uri.fromFile(file))
        } catch (e: Exception) {
          throw FlutterError(
            code = "invalid-image",
            message = "Failed to load image file '$filePath': ${e.message}",
          )
        }
      processImage(image)
    }

  override suspend fun recognizeFromBytes(imageBytes: ByteArray): WireMlkitOcrResult =
    withContext(Dispatchers.IO) {
      if (imageBytes.isEmpty()) {
        throw FlutterError(
          code = "invalid-image",
          message = "Image byte buffer must not be empty.",
        )
      }
      val bitmap =
        BitmapFactory.decodeByteArray(imageBytes, 0, imageBytes.size)
          ?: throw FlutterError(
            code = "invalid-image",
            message = "Failed to decode image bytes into a Bitmap.",
          )
      try {
        val image = InputImage.fromBitmap(bitmap, 0)
        processImage(image)
      } finally {
        bitmap.recycle()
      }
    }

  override suspend fun recognizeFromPdfFile(
    pdfPath: String,
    renderScale: Double,
  ): List<WireMlkitPageOcrResult> =
    withContext(Dispatchers.IO) {
      validateRenderScale(renderScale)
      val file = File(pdfPath)
      if (!file.exists() || !file.isFile) {
        throw FlutterError(
          code = "file-not-found",
          message = "PDF file does not exist: $pdfPath",
        )
      }
      recognizePdfFileInternal(file, renderScale)
    }

  override suspend fun recognizeFromPdfBytes(
    pdfBytes: ByteArray,
    renderScale: Double,
  ): List<WireMlkitPageOcrResult> =
    withContext(Dispatchers.IO) {
      if (pdfBytes.isEmpty()) {
        throw FlutterError(
          code = "invalid-pdf",
          message = "PDF byte buffer must not be empty.",
        )
      }
      validateRenderScale(renderScale)
      val context = requireContext()
      val tempFile = File.createTempFile("mlkit_ocr_", ".pdf", context.cacheDir)
      try {
        tempFile.writeBytes(pdfBytes)
        recognizePdfFileInternal(tempFile, renderScale)
      } finally {
        tempFile.delete()
      }
    }

  override suspend fun recognizeFromCameraFrame(
    bytes: ByteArray,
    width: Long,
    height: Long,
    rotationDegrees: Long,
    imageFormat: Long,
  ): WireMlkitOcrResult =
    withContext(Dispatchers.IO) {
      if (bytes.isEmpty()) {
        throw FlutterError(
          code = "invalid-frame",
          message = "Camera frame byte buffer must not be empty.",
        )
      }
      if (width <= 0 || height <= 0) {
        throw FlutterError(
          code = "invalid-frame",
          message = "Camera frame dimensions must be positive (got ${width}x$height).",
        )
      }
      if (rotationDegrees != 0L && rotationDegrees != 90L && rotationDegrees != 180L && rotationDegrees != 270L) {
        throw FlutterError(
          code = "invalid-frame",
          message = "Unsupported rotationDegrees: $rotationDegrees (expected 0, 90, 180, or 270).",
        )
      }
      val image =
        try {
          if (imageFormat.toInt() == ImageFormat.YUV_420_888) {
            val nv21Bytes = yuv420888ToNv21(bytes, width.toInt(), height.toInt())
            InputImage.fromByteArray(
              nv21Bytes,
              width.toInt(),
              height.toInt(),
              rotationDegrees.toInt(),
              InputImage.IMAGE_FORMAT_NV21,
            )
          } else {
            InputImage.fromByteArray(
              bytes,
              width.toInt(),
              height.toInt(),
              rotationDegrees.toInt(),
              imageFormat.toInt(),
            )
          }
        } catch (e: FlutterError) {
          throw e
        } catch (e: IllegalArgumentException) {
          throw FlutterError(
            code = "invalid-frame",
            message = "Invalid camera frame input: ${e.message ?: e::class.java.simpleName}",
          )
        }
      processImage(image)
    }

  private fun yuv420888ToNv21(
    bytes: ByteArray,
    width: Int,
    height: Int,
  ): ByteArray {
    val ySize = width * height
    val uvWidth = (width + 1) / 2
    val uvHeight = (height + 1) / 2
    val uvPlaneSize = uvWidth * uvHeight
    val expectedSize = ySize + uvPlaneSize * 2
    if (bytes.size < expectedSize) {
      throw FlutterError(
        code = "invalid-frame",
        message = "YUV_420_888 buffer too small (${bytes.size} bytes, expected at least $expectedSize for ${width}x$height).",
      )
    }

    val nv21 = ByteArray(ySize + uvWidth * 2 * uvHeight)
    System.arraycopy(bytes, 0, nv21, 0, ySize)
    var outIndex = ySize
    for (i in 0 until uvPlaneSize) {
      nv21[outIndex++] = bytes[ySize + uvPlaneSize + i]
      nv21[outIndex++] = bytes[ySize + i]
    }
    return nv21
  }

  private fun validateRenderScale(renderScale: Double) {
    if (!renderScale.isFinite() || renderScale <= 0.0) {
      throw FlutterError(
        code = "invalid-argument",
        message = "renderScale must be a finite positive number (got $renderScale).",
      )
    }
  }

  private suspend fun recognizePdfFileInternal(
    file: File,
    renderScale: Double,
  ): List<WireMlkitPageOcrResult> {
    val results = mutableListOf<WireMlkitPageOcrResult>()
    val descriptor =
      try {
        ParcelFileDescriptor.open(file, ParcelFileDescriptor.MODE_READ_ONLY)
      } catch (e: Exception) {
        throw FlutterError(
          code = "invalid-pdf",
          message = "Failed to open PDF file '${file.absolutePath}': ${e.message}",
        )
      }
    descriptor.use { pfd ->
      val renderer =
        try {
          PdfRenderer(pfd)
        } catch (e: Exception) {
          throw FlutterError(
            code = "invalid-pdf",
            message = "Failed to initialize PdfRenderer: ${e.message}",
          )
        }
      renderer.use { pdfRenderer ->
        for (pageIndex in 0 until pdfRenderer.pageCount) {
          pdfRenderer.openPage(pageIndex).use { page ->
            val bitmapWidth = maxOf(1, (page.width * renderScale).roundToInt())
            val bitmapHeight = maxOf(1, (page.height * renderScale).roundToInt())
            val bitmap = Bitmap.createBitmap(bitmapWidth, bitmapHeight, Bitmap.Config.ARGB_8888)
            try {
              bitmap.eraseColor(Color.WHITE)
              page.render(bitmap, null, null, PdfRenderer.Page.RENDER_MODE_FOR_DISPLAY)
              val image = InputImage.fromBitmap(bitmap, 0)
              val visionText = recognizeVisionText(image)
              results.add(
                WireMlkitPageOcrResult(
                  pageIndex = pageIndex.toLong(),
                  fullText = visionText.text,
                  blocks = mapBlocks(visionText),
                ),
              )
            } finally {
              bitmap.recycle()
            }
          }
        }
      }
    }
    return results
  }

  private suspend fun processImage(image: InputImage): WireMlkitOcrResult {
    val visionText = recognizeVisionText(image)
    return WireMlkitOcrResult(
      fullText = visionText.text,
      blocks = mapBlocks(visionText),
    )
  }

  private suspend fun recognizeVisionText(image: InputImage): Text {
    return try {
      getOrCreateRecognizer().process(image).await()
    } catch (e: Exception) {
      throw FlutterError(
        code = "ocr-failed",
        message = "ML Kit text recognition failed: ${e.message}",
      )
    }
  }

  private fun mapBlocks(visionText: Text): List<WireMlkitTextBlock> {
    return visionText.textBlocks.map { block ->
      WireMlkitTextBlock(
        text = block.text,
        boundingBox = mapRect(block.boundingBox),
        recognizedLanguage = block.recognizedLanguage.takeIf { it.isNotEmpty() },
        lines = block.lines.map { line ->
          WireMlkitTextLine(
            text = line.text,
            boundingBox = mapRect(line.boundingBox),
            confidence = line.confidence.toDouble(),
            recognizedLanguage = line.recognizedLanguage.takeIf { it.isNotEmpty() },
            elements = line.elements.map { element ->
              WireMlkitTextElement(
                text = element.text,
                boundingBox = mapRect(element.boundingBox),
                confidence = element.confidence.toDouble(),
                recognizedLanguage = element.recognizedLanguage.takeIf { it.isNotEmpty() },
              )
            },
          )
        },
      )
    }
  }

  private fun mapRect(rect: Rect?): WireMlkitRect {
    if (rect == null) {
      return WireMlkitRect(left = 0L, top = 0L, right = 0L, bottom = 0L)
    }
    return WireMlkitRect(
      left = rect.left.toLong(),
      top = rect.top.toLong(),
      right = rect.right.toLong(),
      bottom = rect.bottom.toLong(),
    )
  }
}
