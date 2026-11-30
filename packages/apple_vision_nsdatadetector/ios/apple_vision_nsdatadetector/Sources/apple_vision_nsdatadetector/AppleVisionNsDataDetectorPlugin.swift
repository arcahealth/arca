import Flutter
import Foundation

public final class AppleVisionNsDataDetectorPlugin: NSObject, FlutterPlugin, AppleVisionNsDataDetectorHostApi {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let instance = AppleVisionNsDataDetectorPlugin()
    registrar.publish(instance)
    AppleVisionNsDataDetectorHostApiSetup.register(api: instance, registrar: registrar)
  }

  public func detachFromEngine(for registrar: FlutterPluginRegistrar) {
    AppleVisionNsDataDetectorHostApiSetup.unregister(api: self, registrar: registrar)
  }

  func detectMatches(text: String, checkingTypes: [String]) async throws -> [NsDataDetectorMatch] {
    try await Task.detached(priority: .userInitiated) {
      try Self.performDetection(text: text, checkingTypes: checkingTypes)
    }.value
  }

  private static func performDetection(
    text: String,
    checkingTypes: [String]
  ) throws -> [NsDataDetectorMatch] {
    if text.isEmpty || checkingTypes.isEmpty {
      return []
    }

    var combinedTypes: NSTextCheckingResult.CheckingType = []
    for rawType in checkingTypes {
      switch rawType {
      case "date":
        combinedTypes.insert(.date)
      case "address":
        combinedTypes.insert(.address)
      case "link":
        combinedTypes.insert(.link)
      case "phoneNumber":
        combinedTypes.insert(.phoneNumber)
      case "transitInformation":
        combinedTypes.insert(.transitInformation)
      default:
        throw NsDataDetectorPigeonError(
          code: "invalid-argument",
          message: "Unsupported NSDataDetector checking type: \(rawType)",
          details: nil
        )
      }
    }

    let detector: NSDataDetector
    do {
      detector = try NSDataDetector(types: combinedTypes.rawValue)
    } catch {
      throw NsDataDetectorPigeonError(
        code: "detector-init-failed",
        message: "Failed to initialize NSDataDetector: \(error.localizedDescription)",
        details: nil
      )
    }

    let nsText = text as NSString
    let fullRange = NSRange(location: 0, length: nsText.length)
    let results = detector.matches(in: text, options: [], range: fullRange)
    let isoFormatter = ISO8601DateFormatter()

    var matches: [NsDataDetectorMatch] = []
    matches.reserveCapacity(results.count)

    for result in results {
      let typeName: String
      var isoDate: String?
      var url: String?
      var phoneNumber: String?

      switch result.resultType {
      case .date:
        typeName = "date"
        if let date = result.date {
          isoDate = isoFormatter.string(from: date)
        }
      case .address:
        typeName = "address"
      case .link:
        typeName = "link"
        url = result.url?.absoluteString
      case .phoneNumber:
        typeName = "phoneNumber"
        phoneNumber = result.phoneNumber
      case .transitInformation:
        typeName = "transitInformation"
      default:
        continue
      }

      let matchedText = nsText.substring(with: result.range)
      let startOffset = Int64(result.range.location)
      let endOffset = Int64(result.range.location + result.range.length)

      matches.append(
        NsDataDetectorMatch(
          text: matchedText,
          type: typeName,
          startOffset: startOffset,
          endOffset: endOffset,
          isoDate: isoDate,
          url: url,
          phoneNumber: phoneNumber
        )
      )
    }

    return matches
  }
}
