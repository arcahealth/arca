/// Apple NaturalLanguage `NLTagScheme` variants supported across the interop boundary.
enum NlTagScheme {
  nameType,
  lexicalClass,
  lemma,
  language,
  nameTypeOrLexicalClass,
}

/// A single token or entity tag emitted by Apple NaturalLanguage `NLTagger`.
final class const NlTagResult({
  required final String text,
  required final String tag,
  required final NlTagScheme scheme,
  required final int startOffset,
  required final int endOffset,
}) {
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NlTagResult &&
          text == other.text &&
          tag == other.tag &&
          scheme == other.scheme &&
          startOffset == other.startOffset &&
          endOffset == other.endOffset;

  @override
  int get hashCode => Object.hash(text, tag, scheme, startOffset, endOffset);

  @override
  String toString() =>
      'NlTagResult(text: $text, tag: $tag, scheme: ${scheme.name}, startOffset: $startOffset, endOffset: $endOffset)';
}
