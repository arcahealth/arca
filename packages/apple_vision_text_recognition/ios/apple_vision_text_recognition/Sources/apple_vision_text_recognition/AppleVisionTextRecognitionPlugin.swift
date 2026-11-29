import CoreGraphics
import CoreVideo
import Flutter
import ImageIO
import PDFKit
import UIKit
import Vision

public final class AppleVisionTextRecognitionPlugin: NSObject, FlutterPlugin, AppleVisionTextRecognitionHostApi {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let instance = AppleVisionTextRecognitionPlugin()
    registrar.publish(instance)
    AppleVisionTextRecognitionHostApiSetup.register(api: instance, registrar: registrar)
  }

  public func detachFromEngine(for registrar: FlutterPluginRegistrar) {
    AppleVisionTextRecognitionHostApiSetup.unregister(api: self, registrar: registrar)
  }

  func recognizeFromFile(
    filePath: String,
    languages: [String],
    accurate: Bool,
    usesLanguageCorrection: Bool
  ) async throws -> OcrResult {
    try await Task.detached(priority: .userInitiated) {
      guard FileManager.default.fileExists(atPath: filePath) else {
        throw VisionOcrPigeonError(
          code: "file-not-found",
          message: "Image file does not exist at path: \(filePath)",
          details: nil
        )
      }

      let url = URL(fileURLWithPath: filePath)
      let handler = VNImageRequestHandler(url: url, options: [:])
      return try Self.performTextRecognition(
        with: handler,
        languages: languages,
        accurate: accurate,
        usesLanguageCorrection: usesLanguageCorrection
      )
    }.value
  }

  func recognizeFromBytes(
    bytes: [UInt8],
    languages: [String],
    accurate: Bool,
    usesLanguageCorrection: Bool
  ) async throws -> OcrResult {
    try await Task.detached(priority: .userInitiated) {
      guard !bytes.isEmpty else {
        throw VisionOcrPigeonError(
          code: "invalid-argument",
          message: "Image bytes cannot be empty.",
          details: nil
        )
      }

      let data = Data(bytes)
      let handler = VNImageRequestHandler(data: data, options: [:])
      return try Self.performTextRecognition(
        with: handler,
        languages: languages,
        accurate: accurate,
        usesLanguageCorrection: usesLanguageCorrection
      )
    }.value
  }

  func recognizeFromPdfFile(
    pdfPath: String,
    languages: [String],
    accurate: Bool,
    usesLanguageCorrection: Bool,
    renderScale: Double
  ) async throws -> [PageOcrResult] {
    try await Task.detached(priority: .userInitiated) {
      try Self.validateRenderScale(renderScale)
      guard FileManager.default.fileExists(atPath: pdfPath) else {
        throw VisionOcrPigeonError(
          code: "file-not-found",
          message: "PDF file does not exist at path: \(pdfPath)",
          details: nil
        )
      }

      guard let document = PDFDocument(url: URL(fileURLWithPath: pdfPath)) else {
        throw VisionOcrPigeonError(
          code: "pdf-load-failed",
          message: "Failed to open PDF document at path: \(pdfPath)",
          details: nil
        )
      }

      return try Self.recognizePdfDocument(
        document,
        languages: languages,
        accurate: accurate,
        usesLanguageCorrection: usesLanguageCorrection,
        renderScale: renderScale
      )
    }.value
  }

  func recognizeFromPdfBytes(
    pdfBytes: [UInt8],
    languages: [String],
    accurate: Bool,
    usesLanguageCorrection: Bool,
    renderScale: Double
  ) async throws -> [PageOcrResult] {
    try await Task.detached(priority: .userInitiated) {
      try Self.validateRenderScale(renderScale)
      guard !pdfBytes.isEmpty else {
        throw VisionOcrPigeonError(
          code: "invalid-argument",
          message: "PDF bytes cannot be empty.",
          details: nil
        )
      }

      guard let document = PDFDocument(data: Data(pdfBytes)) else {
        throw VisionOcrPigeonError(
          code: "pdf-load-failed",
          message: "Failed to decode PDF document from bytes.",
          details: nil
        )
      }

      return try Self.recognizePdfDocument(
        document,
        languages: languages,
        accurate: accurate,
        usesLanguageCorrection: usesLanguageCorrection,
        renderScale: renderScale
      )
    }.value
  }

  func recognizeFromCameraFrame(
    bytes: [UInt8],
    width: Int64,
    height: Int64,
    bytesPerRow: Int64,
    pixelFormat: Int64,
    cgImageOrientation: Int64,
    languages: [String],
    accurate: Bool,
    usesLanguageCorrection: Bool
  ) async throws -> OcrResult {
    try await Task.detached(priority: .userInitiated) {
      let frameWidth = Int(width)
      let frameHeight = Int(height)
      let stride = Int(bytesPerRow)

      guard frameWidth > 0, frameHeight > 0, stride > 0 else {
        throw VisionOcrPigeonError(
          code: "invalid-argument",
          message: "Camera frame width, height, and bytesPerRow must be positive.",
          details: nil
        )
      }

      let orientation = try Self.resolveOrientation(cgImageOrientation)
      let pixelBuffer = try Self.createPixelBuffer(
        from: bytes,
        width: frameWidth,
        height: frameHeight,
        bytesPerRow: stride,
        pixelFormat: pixelFormat
      )

      let handler = VNImageRequestHandler(
        cvPixelBuffer: pixelBuffer,
        orientation: orientation,
        options: [:]
      )
      return try Self.performTextRecognition(
        with: handler,
        languages: languages,
        accurate: accurate,
        usesLanguageCorrection: usesLanguageCorrection
      )
    }.value
  }

  private static func performTextRecognition(
    with handler: VNImageRequestHandler,
    languages: [String],
    accurate: Bool,
    usesLanguageCorrection: Bool
  ) throws -> OcrResult {
    let request = VNRecognizeTextRequest()
    request.recognitionLevel = accurate ? .accurate : .fast
    request.usesLanguageCorrection = usesLanguageCorrection
    if !languages.isEmpty {
      request.recognitionLanguages = languages
    }

    do {
      try handler.perform([request])
    } catch let error as VisionOcrPigeonError {
      throw error
    } catch {
      throw VisionOcrPigeonError(
        code: "vision-error",
        message: "Vision text recognition failed: \(error.localizedDescription)",
        details: nil
      )
    }

    let observations = request.results ?? []
    var blocks: [OcrTextBlock] = []
    blocks.reserveCapacity(observations.count)
    var lines: [String] = []
    lines.reserveCapacity(observations.count)

    for observation in observations {
      guard let candidate = observation.topCandidates(1).first else {
        continue
      }

      let box = observation.boundingBox
      // Vision coordinates use a bottom-left normalized origin; convert to top-left origin.
      let left = clampUnit(Double(box.origin.x))
      let width = clampUnit(Double(box.size.width))
      let height = clampUnit(Double(box.size.height))
      let top = clampUnit(1.0 - Double(box.origin.y) - height)

      lines.append(candidate.string)
      blocks.append(
        OcrTextBlock(
          text: candidate.string,
          confidence: Double(candidate.confidence),
          boundingBox: OcrNormalizedRect(
            left: left,
            top: top,
            width: width,
            height: height
          )
        )
      )
    }

    return OcrResult(
      fullText: lines.joined(separator: "\n"),
      blocks: blocks
    )
  }

  private static func recognizePdfDocument(
    _ document: PDFDocument,
    languages: [String],
    accurate: Bool,
    usesLanguageCorrection: Bool,
    renderScale: Double
  ) throws -> [PageOcrResult] {
    var results: [PageOcrResult] = []
    results.reserveCapacity(document.pageCount)

    for pageIndex in 0..<document.pageCount {
      guard let page = document.page(at: pageIndex) else {
        throw VisionOcrPigeonError(
          code: "pdf-render-failed",
          message: "Failed to load PDF page at index \(pageIndex).",
          details: nil
        )
      }

      let cgImage = try renderPdfPage(page, pageIndex: pageIndex, renderScale: renderScale)
      let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
      let pageResult = try performTextRecognition(
        with: handler,
        languages: languages,
        accurate: accurate,
        usesLanguageCorrection: usesLanguageCorrection
      )

      results.append(
        PageOcrResult(
          pageIndex: Int64(pageIndex),
          fullText: pageResult.fullText,
          blocks: pageResult.blocks
        )
      )
    }

    return results
  }

  private static func renderPdfPage(
    _ page: PDFPage,
    pageIndex: Int,
    renderScale: Double
  ) throws -> CGImage {
    let cropBounds = page.bounds(for: .cropBox)
    let useCropBox = !cropBounds.isEmpty
    let box: PDFDisplayBox = useCropBox ? .cropBox : .mediaBox
    let pageBounds = useCropBox ? cropBounds : page.bounds(for: .mediaBox)

    guard pageBounds.width > 0, pageBounds.height > 0 else {
      throw VisionOcrPigeonError(
        code: "pdf-render-failed",
        message: "PDF page \(pageIndex) has empty bounds.",
        details: nil
      )
    }

    let normalizedRotation = ((page.rotation % 360) + 360) % 360
    let isSideways = normalizedRotation == 90 || normalizedRotation == 270
    let scale = CGFloat(renderScale)
    let targetWidth = max(1, Int(((isSideways ? pageBounds.height : pageBounds.width) * scale).rounded(.up)))
    let targetHeight = max(1, Int(((isSideways ? pageBounds.width : pageBounds.height) * scale).rounded(.up)))

    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let bitmapInfo = CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue

    guard let context = CGContext(
      data: nil,
      width: targetWidth,
      height: targetHeight,
      bitsPerComponent: 8,
      bytesPerRow: 0,
      space: colorSpace,
      bitmapInfo: bitmapInfo
    ) else {
      throw VisionOcrPigeonError(
        code: "pdf-render-failed",
        message: "Failed to create graphics context for PDF page \(pageIndex).",
        details: nil
      )
    }

    context.setFillColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0)
    context.fill(CGRect(x: 0, y: 0, width: targetWidth, height: targetHeight))
    context.interpolationQuality = .high
    context.scaleBy(x: scale, y: scale)
    page.draw(with: box, to: context)

    guard let cgImage = context.makeImage() else {
      throw VisionOcrPigeonError(
        code: "pdf-render-failed",
        message: "Failed to render CGImage for PDF page \(pageIndex).",
        details: nil
      )
    }

    return cgImage
  }

  private static func createPixelBuffer(
    from bytes: [UInt8],
    width: Int,
    height: Int,
    bytesPerRow: Int,
    pixelFormat: Int64
  ) throws -> CVPixelBuffer {
    switch pixelFormat {
    case 0:
      return try createBgraPixelBuffer(from: bytes, width: width, height: height, bytesPerRow: bytesPerRow)
    case 1:
      return try createNv12PixelBuffer(from: bytes, width: width, height: height, bytesPerRow: bytesPerRow)
    case 2:
      return try createYuv420PixelBuffer(from: bytes, width: width, height: height, bytesPerRow: bytesPerRow)
    default:
      throw VisionOcrPigeonError(
        code: "invalid-argument",
        message: "Unsupported pixelFormat: \(pixelFormat). Expected 0 (bgra8888), 1 (nv12), or 2 (yuv420).",
        details: nil
      )
    }
  }

  private static func createBgraPixelBuffer(
    from bytes: [UInt8],
    width: Int,
    height: Int,
    bytesPerRow: Int
  ) throws -> CVPixelBuffer {
    let minRowBytes = width * 4
    guard bytesPerRow >= minRowBytes else {
      throw VisionOcrPigeonError(
        code: "invalid-argument",
        message: "bytesPerRow (\(bytesPerRow)) is smaller than width * 4 (\(minRowBytes)) for bgra8888.",
        details: nil
      )
    }
    let requiredBytes = bytesPerRow * height
    guard bytes.count >= requiredBytes else {
      throw VisionOcrPigeonError(
        code: "invalid-argument",
        message: "Camera frame buffer too small (\(bytes.count) bytes, expected at least \(requiredBytes)).",
        details: nil
      )
    }

    let pixelBuffer = try allocatePixelBuffer(
      width: width,
      height: height,
      pixelFormatType: kCVPixelFormatType_32BGRA
    )

    CVPixelBufferLockBaseAddress(pixelBuffer, [])
    defer { CVPixelBufferUnlockBaseAddress(pixelBuffer, []) }

    guard let destBase = CVPixelBufferGetBaseAddress(pixelBuffer) else {
      throw VisionOcrPigeonError(
        code: "pixel-buffer-error",
        message: "Failed to access CVPixelBuffer base address.",
        details: nil
      )
    }

    let destBytesPerRow = CVPixelBufferGetBytesPerRow(pixelBuffer)
    bytes.withUnsafeBytes { rawBuffer in
      guard let srcBase = rawBuffer.baseAddress else { return }
      copyRows(
        from: srcBase,
        srcBytesPerRow: bytesPerRow,
        to: destBase,
        destBytesPerRow: destBytesPerRow,
        activeRowBytes: minRowBytes,
        rowCount: height
      )
    }

    return pixelBuffer
  }

  private static func createNv12PixelBuffer(
    from bytes: [UInt8],
    width: Int,
    height: Int,
    bytesPerRow: Int
  ) throws -> CVPixelBuffer {
    guard bytesPerRow >= width else {
      throw VisionOcrPigeonError(
        code: "invalid-argument",
        message: "bytesPerRow (\(bytesPerRow)) is smaller than width (\(width)) for nv12.",
        details: nil
      )
    }

    let yPlaneSize = bytesPerRow * height
    let uvRowCount = (height + 1) / 2
    let uvActiveBytes = ((width + 1) / 2) * 2
    let remaining = bytes.count - yPlaneSize

    let uvSrcStride: Int
    if remaining >= bytesPerRow * uvRowCount {
      uvSrcStride = bytesPerRow
    } else if remaining >= uvActiveBytes * uvRowCount {
      uvSrcStride = uvActiveBytes
    } else {
      throw VisionOcrPigeonError(
        code: "invalid-argument",
        message: "NV12 buffer too small (\(bytes.count) bytes for \(width)x\(height) with bytesPerRow \(bytesPerRow)).",
        details: nil
      )
    }

    let pixelBuffer = try allocatePixelBuffer(
      width: width,
      height: height,
      pixelFormatType: kCVPixelFormatType_420YpCbCr8BiPlanarFullRange
    )

    CVPixelBufferLockBaseAddress(pixelBuffer, [])
    defer { CVPixelBufferUnlockBaseAddress(pixelBuffer, []) }

    guard
      let yDest = CVPixelBufferGetBaseAddressOfPlane(pixelBuffer, 0),
      let uvDest = CVPixelBufferGetBaseAddressOfPlane(pixelBuffer, 1)
    else {
      throw VisionOcrPigeonError(
        code: "pixel-buffer-error",
        message: "Failed to access NV12 CVPixelBuffer plane addresses.",
        details: nil
      )
    }

    let yDestStride = CVPixelBufferGetBytesPerRowOfPlane(pixelBuffer, 0)
    let uvDestStride = CVPixelBufferGetBytesPerRowOfPlane(pixelBuffer, 1)

    bytes.withUnsafeBytes { rawBuffer in
      guard let srcBase = rawBuffer.baseAddress else { return }
      copyRows(
        from: srcBase,
        srcBytesPerRow: bytesPerRow,
        to: yDest,
        destBytesPerRow: yDestStride,
        activeRowBytes: width,
        rowCount: height
      )
      copyRows(
        from: srcBase.advanced(by: yPlaneSize),
        srcBytesPerRow: uvSrcStride,
        to: uvDest,
        destBytesPerRow: uvDestStride,
        activeRowBytes: uvActiveBytes,
        rowCount: uvRowCount
      )
    }

    return pixelBuffer
  }

  private static func createYuv420PixelBuffer(
    from bytes: [UInt8],
    width: Int,
    height: Int,
    bytesPerRow: Int
  ) throws -> CVPixelBuffer {
    guard bytesPerRow >= width else {
      throw VisionOcrPigeonError(
        code: "invalid-argument",
        message: "bytesPerRow (\(bytesPerRow)) is smaller than width (\(width)) for yuv420.",
        details: nil
      )
    }

    let yPlaneSize = bytesPerRow * height
    let uvRowCount = (height + 1) / 2
    let uvActiveBytes = (width + 1) / 2
    let halfStride = bytesPerRow / 2
    let remaining = bytes.count - yPlaneSize

    let uvSrcStride: Int
    if halfStride >= uvActiveBytes && remaining >= halfStride * uvRowCount * 2 {
      uvSrcStride = halfStride
    } else if remaining >= uvActiveBytes * uvRowCount * 2 {
      uvSrcStride = uvActiveBytes
    } else {
      throw VisionOcrPigeonError(
        code: "invalid-argument",
        message: "YUV420 buffer too small (\(bytes.count) bytes for \(width)x\(height) with bytesPerRow \(bytesPerRow)).",
        details: nil
      )
    }

    let uvPlaneSize = uvSrcStride * uvRowCount
    let pixelBuffer = try allocatePixelBuffer(
      width: width,
      height: height,
      pixelFormatType: kCVPixelFormatType_420YpCbCr8Planar
    )

    CVPixelBufferLockBaseAddress(pixelBuffer, [])
    defer { CVPixelBufferUnlockBaseAddress(pixelBuffer, []) }

    guard
      let yDest = CVPixelBufferGetBaseAddressOfPlane(pixelBuffer, 0),
      let uDest = CVPixelBufferGetBaseAddressOfPlane(pixelBuffer, 1),
      let vDest = CVPixelBufferGetBaseAddressOfPlane(pixelBuffer, 2)
    else {
      throw VisionOcrPigeonError(
        code: "pixel-buffer-error",
        message: "Failed to access YUV420 CVPixelBuffer plane addresses.",
        details: nil
      )
    }

    let yDestStride = CVPixelBufferGetBytesPerRowOfPlane(pixelBuffer, 0)
    let uDestStride = CVPixelBufferGetBytesPerRowOfPlane(pixelBuffer, 1)
    let vDestStride = CVPixelBufferGetBytesPerRowOfPlane(pixelBuffer, 2)

    bytes.withUnsafeBytes { rawBuffer in
      guard let srcBase = rawBuffer.baseAddress else { return }
      copyRows(
        from: srcBase,
        srcBytesPerRow: bytesPerRow,
        to: yDest,
        destBytesPerRow: yDestStride,
        activeRowBytes: width,
        rowCount: height
      )
      copyRows(
        from: srcBase.advanced(by: yPlaneSize),
        srcBytesPerRow: uvSrcStride,
        to: uDest,
        destBytesPerRow: uDestStride,
        activeRowBytes: uvActiveBytes,
        rowCount: uvRowCount
      )
      copyRows(
        from: srcBase.advanced(by: yPlaneSize + uvPlaneSize),
        srcBytesPerRow: uvSrcStride,
        to: vDest,
        destBytesPerRow: vDestStride,
        activeRowBytes: uvActiveBytes,
        rowCount: uvRowCount
      )
    }

    return pixelBuffer
  }

  private static func allocatePixelBuffer(
    width: Int,
    height: Int,
    pixelFormatType: OSType
  ) throws -> CVPixelBuffer {
    let attributes: [CFString: Any] = [
      kCVPixelBufferCGImageCompatibilityKey: true,
      kCVPixelBufferCGBitmapContextCompatibilityKey: true,
      kCVPixelBufferIOSurfacePropertiesKey: [:] as CFDictionary,
    ]

    var pixelBuffer: CVPixelBuffer?
    let status = CVPixelBufferCreate(
      kCFAllocatorDefault,
      width,
      height,
      pixelFormatType,
      attributes as CFDictionary,
      &pixelBuffer
    )

    guard status == kCVReturnSuccess, let buffer = pixelBuffer else {
      throw VisionOcrPigeonError(
        code: "pixel-buffer-error",
        message: "Failed to create CVPixelBuffer (CVReturn \(status)).",
        details: nil
      )
    }

    return buffer
  }

  private static func copyRows(
    from srcBase: UnsafeRawPointer,
    srcBytesPerRow: Int,
    to destBase: UnsafeMutableRawPointer,
    destBytesPerRow: Int,
    activeRowBytes: Int,
    rowCount: Int
  ) {
    let bytesToCopy = min(activeRowBytes, min(srcBytesPerRow, destBytesPerRow))
    for row in 0..<rowCount {
      let srcRow = srcBase.advanced(by: row * srcBytesPerRow)
      let destRow = destBase.advanced(by: row * destBytesPerRow)
      destRow.copyMemory(from: srcRow, byteCount: bytesToCopy)
    }
  }

  private static func resolveOrientation(_ rawValue: Int64) throws -> CGImagePropertyOrientation {
    if rawValue == 0 {
      return .up
    }
    guard
      rawValue >= 1,
      rawValue <= 8,
      let orientation = CGImagePropertyOrientation(rawValue: UInt32(rawValue))
    else {
      throw VisionOcrPigeonError(
        code: "invalid-argument",
        message: "Invalid cgImageOrientation: \(rawValue). Expected 1..8.",
        details: nil
      )
    }
    return orientation
  }

  private static func validateRenderScale(_ renderScale: Double) throws {
    guard renderScale.isFinite, renderScale > 0 else {
      throw VisionOcrPigeonError(
        code: "invalid-argument",
        message: "renderScale must be finite and greater than 0.",
        details: nil
      )
    }
  }

  private static func clampUnit(_ value: Double) -> Double {
    return min(1.0, max(0.0, value))
  }
}
