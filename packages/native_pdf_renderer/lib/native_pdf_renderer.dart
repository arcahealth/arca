import 'dart:typed_data';

import 'package:meta/meta.dart';

import 'src/pdf_renderer_api.g.dart';

/// A rasterized PDF page returned by [NativePdfDocument.renderPage].
final class const PdfRenderedPage({
  required final int pageIndex,
  required final int width,
  required final int height,
  required final Uint8List bytes,
}) {
  /// Pixel aspect ratio (`width / height`) of the rendered page image.
  double get aspectRatio => width / height;
}

/// An open native PDF document handle backed by `PDFKit` on iOS and
/// `android.graphics.pdf.PdfRenderer` on Android.
///
/// Call [close] when finished to release native file descriptors and memory.
final class NativePdfDocument {
  NativePdfDocument._({
    required this.documentId,
    required this.pageCount,
    required this._api,
  });

  /// Opaque native document handle identifier.
  final int documentId;

  /// Total number of pages in this PDF document.
  final int pageCount;

  final NativePdfRendererHostApi _api;
  bool _isClosed = false;

  /// Whether [close] has already been called on this document handle.
  bool get isClosed => _isClosed;

  /// Rasterizes the zero-based [pageIndex] into PNG bytes at [renderScale].
  ///
  /// Throws [StateError] if [close] has already been called, [RangeError] if
  /// [pageIndex] is outside `0 ..< pageCount`, and [ArgumentError] if
  /// [renderScale] is not finite and positive.
  Future<PdfRenderedPage> renderPage(
    int pageIndex, {
    double renderScale = 2.0,
  }) async {
    if (_isClosed) {
      throw StateError('Cannot render page $pageIndex after NativePdfDocument($documentId) was closed.');
    }
    if (pageIndex < 0 || pageIndex >= pageCount) {
      throw RangeError.range(pageIndex, 0, pageCount - 1, 'pageIndex');
    }
    if (!renderScale.isFinite || renderScale <= 0) {
      throw ArgumentError.value(renderScale, 'renderScale', 'Must be a finite positive number.');
    }

    final wire = await _api.renderPage(documentId, pageIndex, renderScale);
    return PdfRenderedPage(
      pageIndex: wire.pageIndex,
      width: wire.width,
      height: wire.height,
      bytes: wire.pngBytes,
    );
  }

  /// Releases the underlying native PDF document resources.
  ///
  /// Calling [close] more than once is a no-op.
  Future<void> close() async {
    if (_isClosed) {
      return;
    }
    _isClosed = true;
    await _api.closeDocument(documentId);
  }
}

/// Offline-first native OS PDF page renderer using Pigeon Native Interop
/// (Swift FFI + `PDFKit` on iOS, Kotlin JNI + `PdfRenderer` on Android).
final class NativePdfRenderer {
  /// Creates a [NativePdfRenderer] backed by Pigeon Native Interop.
  NativePdfRenderer({
    @visibleForTesting NativePdfRendererHostApi? hostApi,
    this.messageChannelSuffix = '',
  }) : _injectedHostApi = hostApi;

  /// Optional channel suffix used to resolve a named native host instance.
  final String messageChannelSuffix;
  final NativePdfRendererHostApi? _injectedHostApi;
  NativePdfRendererHostApi? _cachedHostApi;

  NativePdfRendererHostApi get _api => _cachedHostApi ??=
      _injectedHostApi ??
      NativePdfRendererHostApi.createWithNativeInteropApi(
        messageChannelSuffix: messageChannelSuffix,
      );

  /// Opens a PDF document from a local filesystem [pdfPath].
  ///
  /// Always call [NativePdfDocument.close] when finished.
  Future<NativePdfDocument> openFile(String pdfPath) async {
    final trimmed = pdfPath.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(pdfPath, 'pdfPath', 'Must not be empty.');
    }
    final documentId = await _api.openFile(trimmed);
    final pageCount = await _api.getPageCount(documentId);
    return NativePdfDocument._(
      documentId: documentId,
      pageCount: pageCount,
      api: _api,
    );
  }

  /// Opens a PDF document from in-memory [pdfBytes].
  ///
  /// Always call [NativePdfDocument.close] when finished.
  Future<NativePdfDocument> openBytes(Uint8List pdfBytes) async {
    if (pdfBytes.isEmpty) {
      throw ArgumentError.value(pdfBytes.length, 'pdfBytes', 'Must not be empty.');
    }
    final documentId = await _api.openBytes(pdfBytes);
    final pageCount = await _api.getPageCount(documentId);
    return NativePdfDocument._(
      documentId: documentId,
      pageCount: pageCount,
      api: _api,
    );
  }
}
