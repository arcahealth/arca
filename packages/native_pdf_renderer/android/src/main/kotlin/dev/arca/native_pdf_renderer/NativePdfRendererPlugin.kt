package dev.arca.native_pdf_renderer

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Color
import android.graphics.pdf.PdfRenderer
import android.os.ParcelFileDescriptor
import io.flutter.embedding.engine.plugins.FlutterPlugin
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.io.ByteArrayOutputStream
import java.io.File
import kotlin.math.roundToInt

class NativePdfRendererPlugin :
    FlutterPlugin,
    NativePdfRendererHostApi {

    private class DocumentSession(
        val parcelFileDescriptor: ParcelFileDescriptor,
        val renderer: PdfRenderer,
        val tempFile: File?,
    ) {
        val renderLock = Any()

        fun close() {
            synchronized(renderLock) {
                runCatching { renderer.close() }
                runCatching { parcelFileDescriptor.close() }
                runCatching { tempFile?.delete() }
            }
        }
    }

    private val registrar = NativePdfRendererHostApiRegistrar()
    private val sessionsLock = Any()
    private val sessions = mutableMapOf<Long, DocumentSession>()
    private var nextDocumentId = 1L
    private var applicationContext: Context? = null

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        applicationContext = flutterPluginBinding.applicationContext
        registrar.register(this, flutterPluginBinding)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        registrar.unregister(this, binding)
        val remaining = synchronized(sessionsLock) {
            val copy = sessions.values.toList()
            sessions.clear()
            copy
        }
        for (session in remaining) {
            session.close()
        }
        applicationContext = null
    }

    override suspend fun openFile(pdfPath: String): Long = withContext(Dispatchers.IO) {
        val trimmedPath = pdfPath.trim()
        if (trimmedPath.isEmpty()) {
            throw FlutterError("invalid-argument", "pdfPath must not be empty.", null)
        }

        val file = File(trimmedPath)
        if (!file.exists() || !file.isFile) {
            throw FlutterError("file-not-found", "PDF file does not exist at path: $trimmedPath", null)
        }

        val pfd = try {
            ParcelFileDescriptor.open(file, ParcelFileDescriptor.MODE_READ_ONLY)
        } catch (error: Throwable) {
            throw FlutterError("pdf-open-failed", "Unable to open PDF file: ${error.message}", null)
        }

        val renderer = try {
            PdfRenderer(pfd)
        } catch (error: Throwable) {
            runCatching { pfd.close() }
            throw FlutterError("pdf-open-failed", "Unable to parse PDF file: ${error.message}", null)
        }

        storeSession(DocumentSession(parcelFileDescriptor = pfd, renderer = renderer, tempFile = null))
    }

    override suspend fun openBytes(pdfBytes: ByteArray): Long = withContext(Dispatchers.IO) {
        if (pdfBytes.isEmpty()) {
            throw FlutterError("invalid-argument", "pdfBytes must not be empty.", null)
        }

        val cacheDir = applicationContext?.cacheDir
            ?: throw FlutterError("disposed", "Android application context is not attached.", null)

        val tempFile = try {
            File.createTempFile("native_pdf_renderer_", ".pdf", cacheDir).apply {
                writeBytes(pdfBytes)
            }
        } catch (error: Throwable) {
            throw FlutterError("pdf-open-failed", "Unable to stage PDF bytes: ${error.message}", null)
        }

        val pfd = try {
            ParcelFileDescriptor.open(tempFile, ParcelFileDescriptor.MODE_READ_ONLY)
        } catch (error: Throwable) {
            runCatching { tempFile.delete() }
            throw FlutterError("pdf-open-failed", "Unable to open staged PDF bytes: ${error.message}", null)
        }

        val renderer = try {
            PdfRenderer(pfd)
        } catch (error: Throwable) {
            runCatching { pfd.close() }
            runCatching { tempFile.delete() }
            throw FlutterError("pdf-open-failed", "Unable to parse PDF bytes: ${error.message}", null)
        }

        storeSession(DocumentSession(parcelFileDescriptor = pfd, renderer = renderer, tempFile = tempFile))
    }

    override suspend fun getPageCount(documentId: Long): Long {
        val session = sessionFor(documentId)
        return synchronized(session.renderLock) {
            session.renderer.pageCount.toLong()
        }
    }

    override suspend fun renderPage(
        documentId: Long,
        pageIndex: Long,
        renderScale: Double,
    ): WirePdfRenderedPage = withContext(Dispatchers.IO) {
        if (!renderScale.isFinite() || renderScale <= 0.0) {
            throw FlutterError("invalid-argument", "renderScale must be a finite positive number.", null)
        }

        val session = sessionFor(documentId)
        synchronized(session.renderLock) {
            val pageCount = session.renderer.pageCount
            if (pageIndex < 0 || pageIndex >= pageCount.toLong()) {
                throw FlutterError(
                    "invalid-page",
                    "pageIndex $pageIndex is out of bounds for pageCount $pageCount.",
                    null,
                )
            }

            session.renderer.openPage(pageIndex.toInt()).use { page ->
                val width = maxOf(1, (page.width * renderScale).roundToInt())
                val height = maxOf(1, (page.height * renderScale).roundToInt())
                val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
                try {
                    bitmap.eraseColor(Color.WHITE)
                    page.render(bitmap, null, null, PdfRenderer.Page.RENDER_MODE_FOR_DISPLAY)

                    val stream = ByteArrayOutputStream()
                    if (!bitmap.compress(Bitmap.CompressFormat.PNG, 100, stream)) {
                        throw FlutterError(
                            "pdf-render-failed",
                            "Failed to encode rendered PDF page $pageIndex as PNG.",
                            null,
                        )
                    }

                    WirePdfRenderedPage(
                        pageIndex = pageIndex,
                        width = width.toLong(),
                        height = height.toLong(),
                        pngBytes = stream.toByteArray(),
                    )
                } finally {
                    bitmap.recycle()
                }
            }
        }
    }

    override suspend fun closeDocument(documentId: Long) {
        val session = synchronized(sessionsLock) {
            sessions.remove(documentId)
        }
        withContext(Dispatchers.IO) {
            session?.close()
        }
    }

    private fun storeSession(session: DocumentSession): Long = synchronized(sessionsLock) {
        val id = nextDocumentId
        nextDocumentId += 1L
        sessions[id] = session
        id
    }

    private fun sessionFor(documentId: Long): DocumentSession = synchronized(sessionsLock) {
        sessions[documentId]
            ?: throw FlutterError("invalid-document", "No open PDF document for id $documentId.", null)
    }
}
