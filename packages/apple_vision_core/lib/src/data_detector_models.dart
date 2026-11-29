/// Checking types supported by Apple `NSDataDetector`.
enum DataDetectorCheckingType {
  date,
  address,
  link,
  phoneNumber,
  transitInformation,
}

/// A structured match detected by Apple `NSDataDetector`.
final class const DataDetectorMatch({
  required final String text,
  required final DataDetectorCheckingType type,
  required final int startOffset,
  required final int endOffset,
  final String? isoDate,
  final String? url,
  final String? phoneNumber,
}) {
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DataDetectorMatch &&
          text == other.text &&
          type == other.type &&
          startOffset == other.startOffset &&
          endOffset == other.endOffset &&
          isoDate == other.isoDate &&
          url == other.url &&
          phoneNumber == other.phoneNumber;

  @override
  int get hashCode => Object.hash(text, type, startOffset, endOffset, isoDate, url, phoneNumber);

  @override
  String toString() =>
      'DataDetectorMatch(text: $text, type: ${type.name}, startOffset: $startOffset, endOffset: $endOffset, '
      'isoDate: $isoDate, url: $url, phoneNumber: $phoneNumber)';
}
