import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:mlkit_text_recognition/mlkit_text_recognition.dart';

/// Rendered sample image bytes in both PNG and raw RGBA formats.
final class const RenderedSampleImage({
  required final Uint8List pngBytes,
  required final Uint8List rgbaBytes,
  required final int width,
  required final int height,
});

/// Renders [text] onto an opaque white document card image suitable for ML Kit OCR.
Future<RenderedSampleImage> renderSampleImage(
  String text, {
  int width = 960,
  int height = 560,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()));

  canvas.drawRect(
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..color = const Color(0xFFFFFFFF),
  );

  canvas.drawRect(
    Rect.fromLTWH(24, 24, width - 48.0, height - 48.0),
    Paint()
      ..color = const Color(0xFFD0D7DE)
      ..style = .stroke
      ..strokeWidth = 2,
  );

  final painter = TextPainter(
    text: TextSpan(
      text: text.isEmpty ? 'Sample OCR Document' : text,
      style: const TextStyle(
        color: Color(0xFF111827),
        fontSize: 30,
        height: 1.45,
        fontWeight: .w500,
      ),
    ),
    textDirection: .ltr,
  )..layout(maxWidth: width - 96.0);

  painter.paint(canvas, const Offset(48, 48));

  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  try {
    final pngData = await image.toByteData(format: .png);
    final rgbaData = await image.toByteData(format: .rawStraightRgba);
    if (pngData == null || rgbaData == null) {
      throw StateError('Failed to encode sample OCR image.');
    }
    return RenderedSampleImage(
      pngBytes: pngData.buffer.asUint8List(),
      rgbaBytes: rgbaData.buffer.asUint8List(),
      width: width,
      height: height,
    );
  } finally {
    image.dispose();
  }
}

/// Converts an RGBA8888 buffer into an [MlkitCameraFrame] in the requested [format].
MlkitCameraFrame rgbaToMlkitCameraFrame(
  Uint8List rgba,
  int width,
  int height,
  MlkitImageFormat format, {
  int rotationDegrees = 0,
}) => switch (format) {
  .nv21 => _toNv21Frame(rgba, width, height, rotationDegrees),
  .yv12 => _toYv12Frame(rgba, width, height, rotationDegrees),
  .yuv420888 => _toYuv420888Frame(rgba, width, height, rotationDegrees),
};

MlkitCameraFrame _toNv21Frame(Uint8List rgba, int width, int height, int rotationDegrees) {
  final ySize = width * height;
  final uvWidth = (width + 1) ~/ 2;
  final uvHeight = (height + 1) ~/ 2;
  final uvStride = uvWidth * 2;
  final bytes = Uint8List(ySize + uvStride * uvHeight);

  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final idx = (y * width + x) * 4;
      final r = rgba[idx];
      final g = rgba[idx + 1];
      final b = rgba[idx + 2];
      bytes[y * width + x] = (((66 * r + 129 * g + 25 * b + 128) >> 8) + 16).clamp(0, 255);

      if (y.isEven && x.isEven) {
        final uvIdx = ySize + (y ~/ 2) * uvStride + (x ~/ 2) * 2;
        // NV21 interleaves V before U.
        bytes[uvIdx] = (((112 * r - 94 * g - 18 * b + 128) >> 8) + 128).clamp(0, 255);
        bytes[uvIdx + 1] = (((-38 * r - 74 * g + 112 * b + 128) >> 8) + 128).clamp(0, 255);
      }
    }
  }

  return MlkitCameraFrame(
    bytes: bytes,
    width: width,
    height: height,
    rotationDegrees: rotationDegrees,
    format: .nv21,
  );
}

MlkitCameraFrame _toYv12Frame(Uint8List rgba, int width, int height, int rotationDegrees) {
  // Android YV12 aligns Y and chroma strides to 16-byte boundaries.
  final yStride = _align16(width);
  final cStride = _align16(yStride ~/ 2);
  final ySize = yStride * height;
  final cHeight = (height + 1) ~/ 2;
  final cSize = cStride * cHeight;
  final bytes = Uint8List(ySize + cSize * 2);

  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final idx = (y * width + x) * 4;
      final r = rgba[idx];
      final g = rgba[idx + 1];
      final b = rgba[idx + 2];
      bytes[y * yStride + x] = (((66 * r + 129 * g + 25 * b + 128) >> 8) + 16).clamp(0, 255);

      if (y.isEven && x.isEven) {
        final cPos = (y ~/ 2) * cStride + (x ~/ 2);
        // YV12 stores Y, then V plane, then U plane.
        bytes[ySize + cPos] = (((112 * r - 94 * g - 18 * b + 128) >> 8) + 128).clamp(0, 255);
        bytes[ySize + cSize + cPos] = (((-38 * r - 74 * g + 112 * b + 128) >> 8) + 128).clamp(0, 255);
      }
    }
  }

  return MlkitCameraFrame(
    bytes: bytes,
    width: width,
    height: height,
    rotationDegrees: rotationDegrees,
    format: .yv12,
  );
}

MlkitCameraFrame _toYuv420888Frame(Uint8List rgba, int width, int height, int rotationDegrees) {
  final ySize = width * height;
  final uvWidth = (width + 1) ~/ 2;
  final uvHeight = (height + 1) ~/ 2;
  final uvSize = uvWidth * uvHeight;
  final bytes = Uint8List(ySize + uvSize * 2);

  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final idx = (y * width + x) * 4;
      final r = rgba[idx];
      final g = rgba[idx + 1];
      final b = rgba[idx + 2];
      bytes[y * width + x] = (((66 * r + 129 * g + 25 * b + 128) >> 8) + 16).clamp(0, 255);

      if (y.isEven && x.isEven) {
        final uvPos = (y ~/ 2) * uvWidth + (x ~/ 2);
        bytes[ySize + uvPos] = (((-38 * r - 74 * g + 112 * b + 128) >> 8) + 128).clamp(0, 255);
        bytes[ySize + uvSize + uvPos] = (((112 * r - 94 * g - 18 * b + 128) >> 8) + 128).clamp(0, 255);
      }
    }
  }

  return MlkitCameraFrame(
    bytes: bytes,
    width: width,
    height: height,
    rotationDegrees: rotationDegrees,
    format: .yuv420888,
  );
}

int _align16(int value) => ((value + 15) ~/ 16) * 16;

/// Builds a valid multi-page PDF 1.4 document with Helvetica text lines per page.
Uint8List buildSamplePdfBytes(List<List<String>> pages) {
  final buffer = BytesBuilder(copy: false);
  final offsets = <int>[0];

  void writeAscii(String value) {
    buffer.add(latin1.encode(value));
  }

  void beginObject(int id) {
    offsets.add(buffer.length);
    writeAscii('$id 0 obj\n');
  }

  void endObject() {
    writeAscii('\nendobj\n');
  }

  writeAscii('%PDF-1.4\n');

  final pageCount = pages.length;
  final pageObjectIds = [for (var i = 0; i < pageCount; i++) 4 + i * 2];

  beginObject(1);
  writeAscii('<< /Type /Catalog /Pages 2 0 R >>');
  endObject();

  beginObject(2);
  writeAscii('<< /Type /Pages /Kids [${pageObjectIds.map((id) => '$id 0 R').join(' ')}] /Count $pageCount >>');
  endObject();

  beginObject(3);
  writeAscii('<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>');
  endObject();

  for (var i = 0; i < pageCount; i++) {
    final pageId = 4 + i * 2;
    final contentId = pageId + 1;
    final lines = pages[i];

    final streamBuffer = StringBuffer()
      ..writeln('BT')
      ..writeln('/F1 18 Tf')
      ..writeln('54 720 Td')
      ..writeln('26 TL');

    for (var lineIndex = 0; lineIndex < lines.length; lineIndex++) {
      final escaped = _escapePdfString(lines[lineIndex]);
      if (lineIndex == 0) {
        streamBuffer.writeln('($escaped) Tj');
      } else {
        streamBuffer.writeln('T* ($escaped) Tj');
      }
    }
    streamBuffer.write('ET');
    final streamBytes = latin1.encode(streamBuffer.toString());

    beginObject(pageId);
    writeAscii(
      '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] '
      '/Resources << /Font << /F1 3 0 R >> >> /Contents $contentId 0 R >>',
    );
    endObject();

    beginObject(contentId);
    writeAscii('<< /Length ${streamBytes.length} >>\nstream\n');
    buffer.add(streamBytes);
    writeAscii('\nendstream');
    endObject();
  }

  final xrefOffset = buffer.length;
  writeAscii('xref\n0 ${offsets.length}\n');
  writeAscii('0000000000 65535 f \n');
  for (var i = 1; i < offsets.length; i++) {
    final formatted = offsets[i].toString().padLeft(10, '0');
    writeAscii('$formatted 00000 n \n');
  }
  writeAscii('trailer\n<< /Size ${offsets.length} /Root 1 0 R >>\nstartxref\n$xrefOffset\n%%EOF\n');

  return buffer.toBytes();
}

String _escapePdfString(String input) {
  final sanitized = input.replaceAll(RegExp(r'[^\x20-\x7E]'), ' ');
  return sanitized.replaceAll(r'\', r'\\').replaceAll('(', r'\(').replaceAll(')', r'\)');
}
