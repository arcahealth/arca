/// Apple NaturalLanguage `NLTagger` and `NLLanguageRecognizer` iOS plugin.
library;

import 'package:apple_vision_core/apple_vision_core.dart';
import 'package:meta/meta.dart';

import 'src/nltagger_api.g.dart';

export 'package:apple_vision_core/apple_vision_core.dart' show NlTagResult, NlTagScheme;

/// On-device iOS natural-language tagger and language detector backed by
/// Apple `NaturalLanguage` (`NLTagger` and `NLLanguageRecognizer`) via Pigeon FFI.
final class AppleVisionNlTagger({
  @visibleForTesting final AppleVisionNlTaggerHostApiForNativeInterop? api,
  final String messageChannelSuffix = '',
}) {
  late final AppleVisionNlTaggerHostApiForNativeInterop _api = api ?? _resolveNativeInteropApi(messageChannelSuffix);

  /// Tags [text] across the requested [schemes] using Apple `NLTagger`.
  ///
  /// Offsets in returned [NlTagResult] instances are UTF-16 code unit indices
  /// matching Dart [String.substring]. Returns an empty list immediately when
  /// [text] or [schemes] is empty.
  Future<List<NlTagResult>> tagText(
    String text, {
    List<NlTagScheme> schemes = const [.nameTypeOrLexicalClass],
    bool omitWhitespace = true,
    bool omitPunctuation = true,
    bool joinNames = true,
  }) async {
    if (text.isEmpty || schemes.isEmpty) {
      return const [];
    }

    final rawTags = await _api.tagText(
      text,
      schemes.map((scheme) => scheme.name).toList(growable: false),
      omitWhitespace,
      omitPunctuation,
      joinNames,
    );

    return rawTags
        .map(
          (tag) => NlTagResult(
            text: tag.text,
            tag: tag.tag,
            scheme: _parseScheme(tag.scheme),
            startOffset: tag.startOffset,
            endOffset: tag.endOffset,
          ),
        )
        .toList(growable: false);
  }

  /// Synchronously identifies the dominant BCP-47 language code of [text] using
  /// Apple `NLLanguageRecognizer`, or returns `null` when undetermined or blank.
  String? dominantLanguage(String text) {
    if (text.trim().isEmpty) {
      return null;
    }
    return _api.dominantLanguage(text);
  }

  static AppleVisionNlTaggerHostApiForNativeInterop _resolveNativeInteropApi(String messageChannelSuffix) {
    final channelName = messageChannelSuffix.isEmpty ? defaultInstanceName : messageChannelSuffix;
    final nativeApi = AppleVisionNlTaggerHostApiForNativeInterop.getInstance(channelName: channelName);
    if (nativeApi == null) {
      throw StateError('No AppleVisionNlTaggerHostApi instance registered for "$channelName".');
    }
    return nativeApi;
  }

  static NlTagScheme _parseScheme(String raw) => switch (raw) {
    'nameType' => .nameType,
    'lexicalClass' => .lexicalClass,
    'lemma' => .lemma,
    'language' => .language,
    'nameTypeOrLexicalClass' => .nameTypeOrLexicalClass,
    _ => throw StateError('Unsupported NlTagScheme returned by native host: $raw'),
  };
}
