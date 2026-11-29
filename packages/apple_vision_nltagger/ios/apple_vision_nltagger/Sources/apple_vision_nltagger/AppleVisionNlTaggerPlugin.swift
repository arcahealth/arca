import Flutter
import Foundation
import NaturalLanguage

/// iOS Flutter plugin wrapping Apple NaturalLanguage `NLTagger` and `NLLanguageRecognizer`
/// via Pigeon Native Interop (FFI).
public final class AppleVisionNlTaggerPlugin: NSObject, FlutterPlugin, AppleVisionNlTaggerHostApi {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let instance = AppleVisionNlTaggerPlugin()
    registrar.publish(instance)
    AppleVisionNlTaggerHostApiSetup.register(api: instance, registrar: registrar)
  }

  public func detachFromEngine(for registrar: FlutterPluginRegistrar) {
    AppleVisionNlTaggerHostApiSetup.unregister(api: self, registrar: registrar)
  }

  func tagText(
    text: String,
    schemes: [String],
    omitWhitespace: Bool,
    omitPunctuation: Bool,
    joinNames: Bool
  ) async throws -> [NlTagDto] {
    if text.isEmpty || schemes.isEmpty {
      return []
    }

    let resolvedSchemes = try schemes.map { rawScheme -> (String, NLTagScheme) in
      guard let nlScheme = Self.nlTagScheme(from: rawScheme) else {
        throw NlTaggerPigeonError(
          code: "invalid-scheme",
          message: "Unsupported NLTagScheme: \(rawScheme)",
          details: nil
        )
      }
      return (rawScheme, nlScheme)
    }

    return await Task.detached(priority: .userInitiated) {
      Self.enumerateTags(
        in: text,
        schemes: resolvedSchemes,
        omitWhitespace: omitWhitespace,
        omitPunctuation: omitPunctuation,
        joinNames: joinNames
      )
    }.value
  }

  func dominantLanguage(text: String) throws -> String? {
    if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
      return nil
    }
    let recognizer = NLLanguageRecognizer()
    recognizer.processString(text)
    guard let language = recognizer.dominantLanguage, language != .undetermined else {
      return nil
    }
    return language.rawValue
  }

  private static func nlTagScheme(from name: String) -> NLTagScheme? {
    switch name {
    case "nameType":
      return .nameType
    case "lexicalClass":
      return .lexicalClass
    case "lemma":
      return .lemma
    case "language":
      return .language
    case "nameTypeOrLexicalClass":
      return .nameTypeOrLexicalClass
    default:
      return nil
    }
  }

  private static func enumerateTags(
    in text: String,
    schemes: [(String, NLTagScheme)],
    omitWhitespace: Bool,
    omitPunctuation: Bool,
    joinNames: Bool
  ) -> [NlTagDto] {
    var options: NLTagger.Options = []
    if omitWhitespace {
      options.insert(.omitWhitespace)
    }
    if omitPunctuation {
      options.insert(.omitPunctuation)
    }
    if joinNames {
      options.insert(.joinNames)
    }

    let fullRange = text.startIndex..<text.endIndex
    var results: [NlTagDto] = []

    // Instantiate one NLTagger per scheme so options like `joinNames` for
    // `.nameType`/`.nameTypeOrLexicalClass` are not altered by `.lemma` in the same tagger.
    for (schemeName, nlScheme) in schemes {
      let tagger = NLTagger(tagSchemes: [nlScheme])
      tagger.string = text
      tagger.enumerateTags(
        in: fullRange,
        unit: .word,
        scheme: nlScheme,
        options: options
      ) { tag, tokenRange in
        guard let tag else {
          return true
        }
        let startOffset = Int64(tokenRange.lowerBound.utf16Offset(in: text))
        let endOffset = Int64(tokenRange.upperBound.utf16Offset(in: text))
        results.append(
          NlTagDto(
            text: String(text[tokenRange]),
            tag: tag.rawValue,
            scheme: schemeName,
            startOffset: startOffset,
            endOffset: endOffset
          )
        )
        return true
      }
    }

    return results
  }
}
