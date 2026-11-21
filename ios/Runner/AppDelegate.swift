import Flutter
import UIKit
import Vision
import PDFKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var ocrChannel: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if let controller = window?.rootViewController as? FlutterViewController {
      setupOcrChannel(messenger: controller.binaryMessenger)
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    setupOcrChannel(messenger: engineBridge.applicationRegistrar.messenger())
  }

  private func setupOcrChannel(messenger: FlutterBinaryMessenger) {
    guard ocrChannel == nil else { return }
    let channel = FlutterMethodChannel(name: "arca/ocr", binaryMessenger: messenger)
    ocrChannel = channel

    channel.setMethodCallHandler { [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) in
      guard let self = self else { return }
      if call.method == "recognizeText" {
        guard let args = call.arguments as? [String: Any],
              let filePath = args["path"] as? String else {
          result(FlutterError(code: "INVALID_ARGS", message: "Path argument required", details: nil))
          return
        }

        DispatchQueue.global(qos: .userInitiated).async {
          let text = self.extractText(from: filePath)
          DispatchQueue.main.async {
            result(text)
          }
        }
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func extractText(from filePath: String) -> String {
    let url = URL(fileURLWithPath: filePath)
    let ext = url.pathExtension.lowercased()

    if ext == "pdf" {
      return extractPdfText(from: url)
    }

    guard let image = UIImage(contentsOfFile: filePath),
          let cgImage = image.cgImage else {
      return ""
    }

    return performVisionOcr(cgImage: cgImage)
  }

  private func extractPdfText(from url: URL) -> String {
    guard let pdfDoc = PDFDocument(url: url) else { return "" }
    var pagesText = [String]()

    for i in 0..<pdfDoc.pageCount {
      guard let page = pdfDoc.page(at: i) else { continue }
      if let pageString = page.string, !pageString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        pagesText.append(pageString.trimmingCharacters(in: .whitespacesAndNewlines))
      } else {
        // Scanned PDF page fallback: render page to image and perform Vision OCR
        let pageRect = page.bounds(for: .mediaBox)
        let renderer = UIGraphicsImageRenderer(size: pageRect.size)
        let img = renderer.image { ctx in
          UIColor.white.set()
          ctx.fill(pageRect)
          ctx.cgContext.translateBy(x: 0.0, y: pageRect.size.height)
          ctx.cgContext.scaleBy(x: 1.0, y: -1.0)
          page.draw(with: .mediaBox, to: ctx.cgContext)
        }
        if let cgImage = img.cgImage {
          let ocrText = performVisionOcr(cgImage: cgImage)
          if !ocrText.isEmpty {
            pagesText.append(ocrText)
          }
        }
      }
    }

    return pagesText.joined(separator: "\n--- Page Break ---\n")
  }

  private func performVisionOcr(cgImage: CGImage) -> String {
    let requestHandler = VNImageRequestHandler(cgImage: cgImage, options: [:])
    let request = VNRecognizeTextRequest()
    request.recognitionLevel = .accurate
    request.usesLanguageCorrection = true

    do {
      try requestHandler.perform([request])
      guard let observations = request.results else { return "" }
      let recognizedStrings = observations.compactMap { observation in
        observation.topCandidates(1).first?.string
      }
      return recognizedStrings.joined(separator: "\n")
    } catch {
      return ""
    }
  }
}
