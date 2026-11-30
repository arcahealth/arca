import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:native_pdf_renderer/native_pdf_renderer.dart';
import 'package:native_pdf_renderer/src/pdf_renderer_api.g.dart';

final class _FakeNativePdfRendererHostApi implements NativePdfRendererHostApi {
  String? lastOpenedPath;
  Uint8List? lastOpenedBytes;
  int nextDocumentId = 10;
  int pageCountToReturn = 3;
  int? lastRenderedDocumentId;
  int? lastRenderedPageIndex;
  double? lastRenderedScale;
  final List<int> closedDocumentIds = [];

  @override
  Future<int> openFile(String pdfPath) async {
    lastOpenedPath = pdfPath;
    return nextDocumentId++;
  }

  @override
  Future<int> openBytes(Uint8List pdfBytes) async {
    lastOpenedBytes = pdfBytes;
    return nextDocumentId++;
  }

  @override
  Future<int> getPageCount(int documentId) async => pageCountToReturn;

  @override
  Future<WirePdfRenderedPage> renderPage(int documentId, int pageIndex, double renderScale) async {
    lastRenderedDocumentId = documentId;
    lastRenderedPageIndex = pageIndex;
    lastRenderedScale = renderScale;
    return WirePdfRenderedPage(
      pageIndex: pageIndex,
      width: (612 * renderScale).round(),
      height: (792 * renderScale).round(),
      pngBytes: Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]),
    );
  }

  @override
  Future<void> closeDocument(int documentId) async {
    closedDocumentIds.add(documentId);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('NativePdfRenderer', () {
    test('openFile loads pageCount, renders pages, and closes idempotently', () async {
      final fakeApi = _FakeNativePdfRendererHostApi();
      final renderer = NativePdfRenderer(hostApi: fakeApi);

      final doc = await renderer.openFile(' /tmp/sample.pdf ');
      expect(fakeApi.lastOpenedPath, '/tmp/sample.pdf');
      expect(doc.documentId, 10);
      expect(doc.pageCount, 3);
      expect(doc.isClosed, isFalse);

      final page = await doc.renderPage(1, renderScale: 2.5);
      expect(fakeApi.lastRenderedDocumentId, 10);
      expect(fakeApi.lastRenderedPageIndex, 1);
      expect(fakeApi.lastRenderedScale, 2.5);
      expect(page.pageIndex, 1);
      expect(page.width, 1530);
      expect(page.height, 1980);
      expect(page.bytes, Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]));
      expect(page.aspectRatio, closeTo(1530 / 1980, 1e-9));

      await doc.close();
      await doc.close();
      expect(doc.isClosed, isTrue);
      expect(fakeApi.closedDocumentIds, [10]);

      await expectLater(doc.renderPage(0), throwsStateError);
    });

    test('openBytes opens in-memory bytes and validates inputs', () async {
      final fakeApi = _FakeNativePdfRendererHostApi()..pageCountToReturn = 2;
      final renderer = NativePdfRenderer(hostApi: fakeApi);

      final bytes = Uint8List.fromList([1, 2, 3, 4]);
      final doc = await renderer.openBytes(bytes);
      expect(fakeApi.lastOpenedBytes, bytes);
      expect(doc.pageCount, 2);

      await expectLater(doc.renderPage(-1), throwsRangeError);
      await expectLater(doc.renderPage(2), throwsRangeError);
      await expectLater(doc.renderPage(0, renderScale: 0), throwsArgumentError);
      await expectLater(doc.renderPage(0, renderScale: double.nan), throwsArgumentError);

      await expectLater(renderer.openFile('   '), throwsArgumentError);
      await expectLater(renderer.openBytes(Uint8List(0)), throwsArgumentError);
    });
  });
}
