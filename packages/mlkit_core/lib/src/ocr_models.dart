import 'dart:typed_data';

import 'equality.dart';

/// Integer bounding rectangle in ML Kit image pixel coordinates.
final class const MlkitRect({
  required final int left,
  required final int top,
  required final int right,
  required final int bottom,
}) {
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MlkitRect && left == other.left && top == other.top && right == other.right && bottom == other.bottom;

  @override
  int get hashCode => Object.hash(left, top, right, bottom);

  @override
  String toString() => 'MlkitRect(left: $left, top: $top, right: $right, bottom: $bottom)';
}

/// Image pixel formats supported by ML Kit camera frame input.
enum MlkitImageFormat {
  nv21,
  yv12,
  yuv420888,
}

/// Raw camera frame buffer passed to ML Kit text recognition.
final class const MlkitCameraFrame({
  required final Uint8List bytes,
  required final int width,
  required final int height,
  required final int rotationDegrees,
  required final MlkitImageFormat format,
}) {
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MlkitCameraFrame &&
          width == other.width &&
          height == other.height &&
          rotationDegrees == other.rotationDegrees &&
          format == other.format &&
          listEquals(bytes, other.bytes);

  @override
  int get hashCode => Object.hash(Object.hashAll(bytes), width, height, rotationDegrees, format);

  @override
  String toString() =>
      'MlkitCameraFrame(bytes: ${bytes.length}B, width: $width, height: $height, '
      'rotationDegrees: $rotationDegrees, format: ${format.name})';
}

/// A single recognized text element (typically a word) within an [MlkitTextLine].
final class const MlkitTextElement({
  required final String text,
  required final MlkitRect boundingBox,
  final double? confidence,
  final String? recognizedLanguage,
}) {
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MlkitTextElement &&
          text == other.text &&
          boundingBox == other.boundingBox &&
          confidence == other.confidence &&
          recognizedLanguage == other.recognizedLanguage;

  @override
  int get hashCode => Object.hash(text, boundingBox, confidence, recognizedLanguage);

  @override
  String toString() =>
      'MlkitTextElement(text: $text, boundingBox: $boundingBox, '
      'confidence: $confidence, recognizedLanguage: $recognizedLanguage)';
}

/// A recognized line of text containing individual [MlkitTextElement]s.
final class const MlkitTextLine({
  required final String text,
  required final MlkitRect boundingBox,
  final double? confidence,
  final String? recognizedLanguage,
  required final List<MlkitTextElement> elements,
}) {
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MlkitTextLine &&
          text == other.text &&
          boundingBox == other.boundingBox &&
          confidence == other.confidence &&
          recognizedLanguage == other.recognizedLanguage &&
          listEquals(elements, other.elements);

  @override
  int get hashCode => Object.hash(text, boundingBox, confidence, recognizedLanguage, Object.hashAll(elements));

  @override
  String toString() =>
      'MlkitTextLine(text: $text, boundingBox: $boundingBox, confidence: $confidence, '
      'recognizedLanguage: $recognizedLanguage, elements: $elements)';
}

/// A recognized paragraph or block of text containing [MlkitTextLine]s.
final class const MlkitTextBlock({
  required final String text,
  required final MlkitRect boundingBox,
  final String? recognizedLanguage,
  required final List<MlkitTextLine> lines,
}) {
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MlkitTextBlock &&
          text == other.text &&
          boundingBox == other.boundingBox &&
          recognizedLanguage == other.recognizedLanguage &&
          listEquals(lines, other.lines);

  @override
  int get hashCode => Object.hash(text, boundingBox, recognizedLanguage, Object.hashAll(lines));

  @override
  String toString() =>
      'MlkitTextBlock(text: $text, boundingBox: $boundingBox, '
      'recognizedLanguage: $recognizedLanguage, lines: $lines)';
}

/// Aggregated ML Kit OCR result for a single image or frame.
final class const MlkitOcrResult({
  required final String fullText,
  required final List<MlkitTextBlock> blocks,
}) {
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MlkitOcrResult && fullText == other.fullText && listEquals(blocks, other.blocks);

  @override
  int get hashCode => Object.hash(fullText, Object.hashAll(blocks));

  @override
  String toString() => 'MlkitOcrResult(fullText: $fullText, blocks: $blocks)';
}

/// ML Kit OCR result for an individual document page.
final class const MlkitPageOcrResult({
  required final int pageIndex,
  required final String fullText,
  required final List<MlkitTextBlock> blocks,
}) {
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MlkitPageOcrResult &&
          pageIndex == other.pageIndex &&
          fullText == other.fullText &&
          listEquals(blocks, other.blocks);

  @override
  int get hashCode => Object.hash(pageIndex, fullText, Object.hashAll(blocks));

  @override
  String toString() => 'MlkitPageOcrResult(pageIndex: $pageIndex, fullText: $fullText, blocks: $blocks)';
}
