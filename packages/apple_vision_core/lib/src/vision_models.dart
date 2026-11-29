import 'dart:typed_data';

import 'equality.dart';

/// Normalized bounding rectangle in Apple Vision coordinates (`0.0` to `1.0`).
final class const VisionNormalizedRect({
  required final double left,
  required final double top,
  required final double width,
  required final double height,
}) {
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VisionNormalizedRect &&
          left == other.left &&
          top == other.top &&
          width == other.width &&
          height == other.height;

  @override
  int get hashCode => Object.hash(left, top, width, height);

  @override
  String toString() => 'VisionNormalizedRect(left: $left, top: $top, width: $width, height: $height)';
}

/// Text recognition accuracy level for Apple Vision OCR requests.
enum VisionRecognitionLevel {
  fast,
  accurate,
}

/// Pixel buffer formats supported by Apple Vision camera frame input.
enum VisionPixelFormat {
  bgra8888,
  nv12,
  yuv420,
}

/// Raw camera frame buffer passed to Apple Vision text recognition.
final class const VisionCameraFrame({
  required final Uint8List bytes,
  required final int width,
  required final int height,
  required final int bytesPerRow,
  required final VisionPixelFormat format,
  required final int cgImageOrientation,
}) {
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VisionCameraFrame &&
          width == other.width &&
          height == other.height &&
          bytesPerRow == other.bytesPerRow &&
          format == other.format &&
          cgImageOrientation == other.cgImageOrientation &&
          listEquals(bytes, other.bytes);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(bytes),
    width,
    height,
    bytesPerRow,
    format,
    cgImageOrientation,
  );

  @override
  String toString() =>
      'VisionCameraFrame(bytes: ${bytes.length}B, width: $width, height: $height, '
      'bytesPerRow: $bytesPerRow, format: ${format.name}, cgImageOrientation: $cgImageOrientation)';
}

/// A recognized block of text with confidence and normalized bounding box.
final class const VisionTextBlock({
  required final String text,
  required final double confidence,
  required final VisionNormalizedRect boundingBox,
}) {
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VisionTextBlock &&
          text == other.text &&
          confidence == other.confidence &&
          boundingBox == other.boundingBox;

  @override
  int get hashCode => Object.hash(text, confidence, boundingBox);

  @override
  String toString() => 'VisionTextBlock(text: $text, confidence: $confidence, boundingBox: $boundingBox)';
}

/// Aggregated Apple Vision OCR result for a single image or frame.
final class const VisionOcrResult({
  required final String fullText,
  required final List<VisionTextBlock> blocks,
}) {
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VisionOcrResult && fullText == other.fullText && listEquals(blocks, other.blocks);

  @override
  int get hashCode => Object.hash(fullText, Object.hashAll(blocks));

  @override
  String toString() => 'VisionOcrResult(fullText: $fullText, blocks: $blocks)';
}

/// Apple Vision OCR result for an individual document page.
final class const VisionPageOcrResult({
  required final int pageIndex,
  required final String fullText,
  required final List<VisionTextBlock> blocks,
}) {
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VisionPageOcrResult &&
          pageIndex == other.pageIndex &&
          fullText == other.fullText &&
          listEquals(blocks, other.blocks);

  @override
  int get hashCode => Object.hash(pageIndex, fullText, Object.hashAll(blocks));

  @override
  String toString() => 'VisionPageOcrResult(pageIndex: $pageIndex, fullText: $fullText, blocks: $blocks)';
}
