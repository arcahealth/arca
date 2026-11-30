/// On-device iOS text recognition using Apple Vision via Pigeon Native Interop.
library;

import 'dart:typed_data';

import 'package:apple_vision_core/apple_vision_core.dart';
import 'package:meta/meta.dart';
import 'package:native_pdf_renderer/native_pdf_renderer.dart';

import 'src/text_recognition_api.g.dart';

export 'package:apple_vision_core/apple_vision_core.dart';

/// Recognizes text from images, PDFs, and raw camera frames on iOS using Apple Vision.
final class AppleVisionTextRecognition({
  @visibleForTesting AppleVisionTextRecognitionHostApi? api,
  @visibleForTesting NativePdfRenderer? pdfRenderer,
}) {
  final AppleVisionTextRecognitionHostApi? _apiOverride = api;
  final NativePdfRenderer? _pdfRendererOverride = pdfRenderer;

  late final AppleVisionTextRecognitionHostApi _api = _apiOverride ?? .createWithNativeInteropApi();
  late final NativePdfRenderer _pdfRenderer = _pdfRendererOverride ?? NativePdfRenderer();

  /// Recognizes text from an image file at [filePath].
  Future<VisionOcrResult> recognizeFromFile(
    String filePath, {
    List<String> languages = const [],
    VisionRecognitionLevel recognitionLevel = .accurate,
    bool usesLanguageCorrection = true,
  }) async {
    final result = await _api.recognizeFromFile(
      filePath,
      languages,
      recognitionLevel == .accurate,
      usesLanguageCorrection,
    );
    return _toVisionOcrResult(result);
  }

  /// Recognizes text from encoded image [bytes].
  Future<VisionOcrResult> recognizeFromBytes(
    Uint8List bytes, {
    List<String> languages = const [],
    VisionRecognitionLevel recognitionLevel = .accurate,
    bool usesLanguageCorrection = true,
  }) async {
    final result = await _api.recognizeFromBytes(
      bytes,
      languages,
      recognitionLevel == .accurate,
      usesLanguageCorrection,
    );
    return _toVisionOcrResult(result);
  }

  /// Recognizes text from each page of the PDF file at [pdfPath].
  Future<List<VisionPageOcrResult>> recognizeFromPdfFile(
    String pdfPath, {
    List<String> languages = const [],
    VisionRecognitionLevel recognitionLevel = .accurate,
    bool usesLanguageCorrection = true,
    double renderScale = 2.0,
  }) async {
    _validateRenderScale(renderScale);
    final document = await _pdfRenderer.openFile(pdfPath);
    return _recognizePdfDocument(
      document,
      languages: languages,
      recognitionLevel: recognitionLevel,
      usesLanguageCorrection: usesLanguageCorrection,
      renderScale: renderScale,
    );
  }

  /// Recognizes text from each page of the encoded PDF [pdfBytes].
  Future<List<VisionPageOcrResult>> recognizeFromPdfBytes(
    Uint8List pdfBytes, {
    List<String> languages = const [],
    VisionRecognitionLevel recognitionLevel = .accurate,
    bool usesLanguageCorrection = true,
    double renderScale = 2.0,
  }) async {
    _validateRenderScale(renderScale);
    final document = await _pdfRenderer.openBytes(pdfBytes);
    return _recognizePdfDocument(
      document,
      languages: languages,
      recognitionLevel: recognitionLevel,
      usesLanguageCorrection: usesLanguageCorrection,
      renderScale: renderScale,
    );
  }

  Future<List<VisionPageOcrResult>> _recognizePdfDocument(
    NativePdfDocument document, {
    required List<String> languages,
    required VisionRecognitionLevel recognitionLevel,
    required bool usesLanguageCorrection,
    required double renderScale,
  }) async {
    try {
      final results = <VisionPageOcrResult>[];
      for (var pageIndex = 0; pageIndex < document.pageCount; pageIndex++) {
        final renderedPage = await document.renderPage(pageIndex, renderScale: renderScale);
        final ocr = await recognizeFromBytes(
          renderedPage.bytes,
          languages: languages,
          recognitionLevel: recognitionLevel,
          usesLanguageCorrection: usesLanguageCorrection,
        );
        results.add(
          VisionPageOcrResult(
            pageIndex: pageIndex,
            fullText: ocr.fullText,
            blocks: ocr.blocks,
          ),
        );
      }
      return List.unmodifiable(results);
    } finally {
      await document.close();
    }
  }

  /// Recognizes text from a raw camera [frame].
  Future<VisionOcrResult> recognizeFromCameraFrame(
    VisionCameraFrame frame, {
    List<String> languages = const [],
    VisionRecognitionLevel recognitionLevel = .accurate,
    bool usesLanguageCorrection = true,
  }) async {
    if (frame.width <= 0 || frame.height <= 0 || frame.bytesPerRow <= 0) {
      throw ArgumentError('Camera frame width, height, and bytesPerRow must be positive.');
    }

    final result = await _api.recognizeFromCameraFrame(
      frame.bytes,
      frame.width,
      frame.height,
      frame.bytesPerRow,
      _pixelFormatCode(frame.format),
      frame.cgImageOrientation,
      languages,
      recognitionLevel == .accurate,
      usesLanguageCorrection,
    );
    return _toVisionOcrResult(result);
  }
}

void _validateRenderScale(double renderScale) {
  if (!renderScale.isFinite || renderScale <= 0) {
    throw ArgumentError.value(renderScale, 'renderScale', 'Must be finite and greater than 0.');
  }
}

int _pixelFormatCode(VisionPixelFormat format) => switch (format) {
  .bgra8888 => 0,
  .nv12 => 1,
  .yuv420 => 2,
};

VisionOcrResult _toVisionOcrResult(OcrResult result) => VisionOcrResult(
  fullText: result.fullText,
  blocks: result.blocks.map(_toVisionTextBlock).toList(growable: false),
);

VisionTextBlock _toVisionTextBlock(OcrTextBlock block) => VisionTextBlock(
  text: block.text,
  confidence: block.confidence,
  boundingBox: VisionNormalizedRect(
    left: block.boundingBox.left,
    top: block.boundingBox.top,
    width: block.boundingBox.width,
    height: block.boundingBox.height,
  ),
);
