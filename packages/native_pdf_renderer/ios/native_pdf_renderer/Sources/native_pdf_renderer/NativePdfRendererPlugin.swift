import Flutter
import Foundation
import PDFKit
import UIKit

public final class NativePdfRendererPlugin: NSObject, FlutterPlugin, NativePdfRendererHostApi {
  private final class DocumentSession {
    let document: PDFDocument
    let lock = NSLock()

    init(document: PDFDocument) {
      self.document = document
    }
  }

  private let lock = NSLock()
  private var nextDocumentId: Int64 = 1
  private var documents: [Int64: DocumentSession] = [:]
  private weak var registrar: FlutterPluginRegistrar?

  public static func register(with registrar: FlutterPluginRegistrar) {
    let instance = NativePdfRendererPlugin()
    instance.registrar = registrar
    NativePdfRendererHostApiSetup.register(api: instance, registrar: registrar)
  }

  public func detachFromEngine(for registrar: FlutterPluginRegistrar) {
    NativePdfRendererHostApiSetup.unregister(api: self, registrar: registrar)
    lock.lock()
    documents.removeAll()
    lock.unlock()
  }

  func openFile(pdfPath: String) async throws -> Int64 {
    let trimmedPath = pdfPath.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmedPath.isEmpty else {
      throw NativePdfRendererPigeonError(
        code: "invalid-argument",
        message: "pdfPath must not be empty.",
        details: nil
      )
    }

    return try await Task.detached(priority: .userInitiated) { [weak self] in
      guard let self else {
        throw NativePdfRendererPigeonError(
          code: "disposed",
          message: "NativePdfRendererPlugin has been detached.",
          details: nil
        )
      }
      let fileUrl = URL(fileURLWithPath: trimmedPath)
      guard FileManager.default.fileExists(atPath: fileUrl.path) else {
        throw NativePdfRendererPigeonError(
          code: "file-not-found",
          message: "PDF file does not exist at path: \(trimmedPath)",
          details: nil
        )
      }
      guard let document = PDFDocument(url: fileUrl) else {
        throw NativePdfRendererPigeonError(
          code: "pdf-open-failed",
          message: "Unable to open PDF document at path: \(trimmedPath)",
          details: nil
        )
      }
      return self.storeDocument(document)
    }.value
  }

  func openBytes(pdfBytes: [UInt8]) async throws -> Int64 {
    guard !pdfBytes.isEmpty else {
      throw NativePdfRendererPigeonError(
        code: "invalid-argument",
        message: "pdfBytes must not be empty.",
        details: nil
      )
    }

    return try await Task.detached(priority: .userInitiated) { [weak self] in
      guard let self else {
        throw NativePdfRendererPigeonError(
          code: "disposed",
          message: "NativePdfRendererPlugin has been detached.",
          details: nil
        )
      }
      let data = Data(pdfBytes)
      guard let document = PDFDocument(data: data) else {
        throw NativePdfRendererPigeonError(
          code: "pdf-open-failed",
          message: "Unable to open PDF document from provided bytes.",
          details: nil
        )
      }
      return self.storeDocument(document)
    }.value
  }

  func getPageCount(documentId: Int64) async throws -> Int64 {
    let session = try sessionFor(documentId: documentId)
    session.lock.lock()
    defer { session.lock.unlock() }
    return Int64(session.document.pageCount)
  }

  func renderPage(documentId: Int64, pageIndex: Int64, renderScale: Double) async throws -> WirePdfRenderedPage {
    guard renderScale.isFinite, renderScale > 0.0 else {
      throw NativePdfRendererPigeonError(
        code: "invalid-argument",
        message: "renderScale must be a finite positive number.",
        details: nil
      )
    }

    let session = try sessionFor(documentId: documentId)

    return try await Task.detached(priority: .userInitiated) {
      session.lock.lock()
      defer { session.lock.unlock() }

      let pageCount = session.document.pageCount
      guard pageIndex >= 0, pageIndex < Int64(pageCount) else {
        throw NativePdfRendererPigeonError(
          code: "invalid-page",
          message: "pageIndex \(pageIndex) is out of bounds for pageCount \(pageCount).",
          details: nil
        )
      }

      guard let page = session.document.page(at: Int(pageIndex)) else {
        throw NativePdfRendererPigeonError(
          code: "pdf-render-failed",
          message: "Unable to load PDF page at index \(pageIndex).",
          details: nil
        )
      }

      let cropBounds = page.bounds(for: .cropBox)
      let box: PDFDisplayBox = cropBounds.isEmpty ? .mediaBox : .cropBox
      let pageBounds = page.bounds(for: box)
      guard !pageBounds.isEmpty, pageBounds.width > 0, pageBounds.height > 0 else {
        throw NativePdfRendererPigeonError(
          code: "pdf-render-failed",
          message: "PDF page \(pageIndex) has empty bounds.",
          details: nil
        )
      }

      let normalizedRotation = ((page.rotation % 360) + 360) % 360
      let isSideways = normalizedRotation == 90 || normalizedRotation == 270
      let orientedSize = isSideways
        ? CGSize(width: pageBounds.height, height: pageBounds.width)
        : pageBounds.size

      let pixelWidth = max(1, Int((orientedSize.width * renderScale).rounded()))
      let pixelHeight = max(1, Int((orientedSize.height * renderScale).rounded()))

      let colorSpace = CGColorSpaceCreateDeviceRGB()
      let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue
      guard let context = CGContext(
        data: nil,
        width: pixelWidth,
        height: pixelHeight,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: colorSpace,
        bitmapInfo: bitmapInfo
      ) else {
        throw NativePdfRendererPigeonError(
          code: "pdf-render-failed",
          message: "Failed to allocate graphics context for PDF page \(pageIndex).",
          details: nil
        )
      }

      context.setFillColor(UIColor.white.cgColor)
      context.fill(CGRect(x: 0, y: 0, width: pixelWidth, height: pixelHeight))
      context.interpolationQuality = .high
      context.scaleBy(
        x: CGFloat(pixelWidth) / orientedSize.width,
        y: CGFloat(pixelHeight) / orientedSize.height
      )
      context.concatenate(page.transform(for: box))
      page.draw(with: box, to: context)

      guard let cgImage = context.makeImage(),
            let pngData = UIImage(cgImage: cgImage).pngData() else {
        throw NativePdfRendererPigeonError(
          code: "pdf-render-failed",
          message: "Failed to encode rendered PDF page \(pageIndex) as PNG.",
          details: nil
        )
      }

      return WirePdfRenderedPage(
        pageIndex: pageIndex,
        width: Int64(pixelWidth),
        height: Int64(pixelHeight),
        pngBytes: [UInt8](pngData)
      )
    }.value
  }

  func closeDocument(documentId: Int64) async throws {
    lock.lock()
    documents.removeValue(forKey: documentId)
    lock.unlock()
  }

  private func storeDocument(_ document: PDFDocument) -> Int64 {
    lock.lock()
    defer { lock.unlock() }
    let documentId = nextDocumentId
    nextDocumentId += 1
    documents[documentId] = DocumentSession(document: document)
    return documentId
  }

  private func sessionFor(documentId: Int64) throws -> DocumentSession {
    lock.lock()
    let session = documents[documentId]
    lock.unlock()
    guard let session else {
      throw NativePdfRendererPigeonError(
        code: "invalid-document",
        message: "No open PDF document for id \(documentId).",
        details: nil
      )
    }
    return session
  }
}
