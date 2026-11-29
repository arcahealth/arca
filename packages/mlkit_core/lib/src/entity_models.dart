/// Entity categories recognized by ML Kit Entity Extraction.
enum MlkitEntityType {
  address,
  dateTime,
  email,
  flightNumber,
  iban,
  isbn,
  money,
  paymentCard,
  phone,
  trackingNumber,
  url,
  unknown,
}

/// A structured entity extracted from text by ML Kit Entity Extraction.
final class const MlkitEntityMatch({
  required final String text,
  required final MlkitEntityType type,
  required final int startOffset,
  required final int endOffset,
  final String? rawValue,
  final int? timestampMillis,
}) {
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MlkitEntityMatch &&
          text == other.text &&
          type == other.type &&
          startOffset == other.startOffset &&
          endOffset == other.endOffset &&
          rawValue == other.rawValue &&
          timestampMillis == other.timestampMillis;

  @override
  int get hashCode => Object.hash(text, type, startOffset, endOffset, rawValue, timestampMillis);

  @override
  String toString() =>
      'MlkitEntityMatch(text: $text, type: ${type.name}, startOffset: $startOffset, endOffset: $endOffset, '
      'rawValue: $rawValue, timestampMillis: $timestampMillis)';
}
