/// Android-only offline text recognition plugin backed by Google ML Kit and Pigeon Native Interop.
library;

import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:mlkit_core/mlkit_core.dart';

import 'src/text_recognition_api.g.dart';
import 'src/wire_mappers.dart';

export 'package:mlkit_core/mlkit_core.dart'
    show
        MlkitCameraFrame,
        MlkitImageFormat,
        MlkitOcrResult,
        MlkitPageOcrResult,
        MlkitRect,
        MlkitTextBlock,
        MlkitTextElement,
        MlkitTextLine;

/// Offline Google ML Kit text recognizer for Android via Pigeon Native Interop (JNI).
///
/// Uses the bundled Latin script recognition model and runs recognition off the
/// platform main thread.
final class MlkitTextRecognizer({
  @visibleForTesting MlkitTextRecognitionHostApi? hostApi,
  final String messageChannelSuffix = '',
}) {
  final MlkitTextRecognitionHostApi? _hostApi = hostApi;

  late final MlkitTextRecognitionHostApi _api =
      _hostApi ?? MlkitTextRecognitionHostApi.createWithNativeInteropApi(messageChannelSuffix: messageChannelSuffix);

  /// Recognizes text from an image file on disk at [filePath].
  Future<MlkitOcrResult> recognizeFromFile(String filePath) async {
    if (filePath.isEmpty) {
      throw ArgumentError.value(filePath, 'filePath', 'Must not be empty.');
    }
    return mapOcrResultFromWire(await _api.recognizeFromFile(filePath));
  }

  /// Recognizes text from encoded [imageBytes] (such as PNG or JPEG).
  Future<MlkitOcrResult> recognizeFromBytes(Uint8List imageBytes) async {
    if (imageBytes.isEmpty) {
      throw ArgumentError.value(imageBytes, 'imageBytes', 'Must not be empty.');
    }
    return mapOcrResultFromWire(await _api.recognizeFromBytes(imageBytes));
  }

  /// Renders and recognizes text from every page of a PDF file at [pdfPath].
  ///
  /// [renderScale] scales each PDF page's point dimensions when rasterizing for OCR.
  Future<List<MlkitPageOcrResult>> recognizeFromPdfFile(
    String pdfPath, {
    double renderScale = 2.0,
  }) async {
    if (pdfPath.isEmpty) {
      throw ArgumentError.value(pdfPath, 'pdfPath', 'Must not be empty.');
    }
    _validateRenderScale(renderScale);
    final pages = await _api.recognizeFromPdfFile(pdfPath, renderScale);
    return List.unmodifiable(pages.map(mapPageOcrResultFromWire));
  }

  /// Renders and recognizes text from every page of an in-memory PDF document [pdfBytes].
  ///
  /// [renderScale] scales each PDF page's point dimensions when rasterizing for OCR.
  Future<List<MlkitPageOcrResult>> recognizeFromPdfBytes(
    Uint8List pdfBytes, {
    double renderScale = 2.0,
  }) async {
    if (pdfBytes.isEmpty) {
      throw ArgumentError.value(pdfBytes, 'pdfBytes', 'Must not be empty.');
    }
    _validateRenderScale(renderScale);
    final pages = await _api.recognizeFromPdfBytes(pdfBytes, renderScale);
    return List.unmodifiable(pages.map(mapPageOcrResultFromWire));
  }

  /// Recognizes text from a raw Android camera [frame].
  Future<MlkitOcrResult> recognizeFromCameraFrame(MlkitCameraFrame frame) async {
    if (frame.bytes.isEmpty) {
      throw ArgumentError.value(frame.bytes, 'frame.bytes', 'Must not be empty.');
    }
    if (frame.width <= 0 || frame.height <= 0) {
      throw ArgumentError('Camera frame dimensions must be positive (got ${frame.width}x${frame.height}).');
    }
    return mapOcrResultFromWire(
      await _api.recognizeFromCameraFrame(
        frame.bytes,
        frame.width,
        frame.height,
        frame.rotationDegrees,
        androidImageFormatCode(frame.format),
      ),
    );
  }

  static void _validateRenderScale(double renderScale) {
    if (!renderScale.isFinite || renderScale <= 0) {
      throw ArgumentError.value(renderScale, 'renderScale', 'Must be a finite positive number.');
    }
  }
}
