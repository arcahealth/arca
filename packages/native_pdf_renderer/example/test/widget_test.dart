import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:native_pdf_renderer/native_pdf_renderer.dart';
import 'package:native_pdf_renderer/src/pdf_renderer_api.g.dart';
import 'package:native_pdf_renderer_example/main.dart';

final class _FakeHostApi implements NativePdfRendererHostApi {
  // Valid 1x1 transparent PNG.
  static final Uint8List _oneByOnePng = Uint8List.fromList([
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, //
    0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
    0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
    0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
    0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
    0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
  ]);

  @override
  Future<int> openFile(String pdfPath) async => 1;

  @override
  Future<int> openBytes(Uint8List pdfBytes) async => 1;

  @override
  Future<int> getPageCount(int documentId) async => 2;

  @override
  Future<WirePdfRenderedPage> renderPage(
    int documentId,
    int pageIndex,
    double renderScale,
  ) async {
    return WirePdfRenderedPage(
      pageIndex: pageIndex,
      width: (612 * renderScale).round(),
      height: (792 * renderScale).round(),
      pngBytes: _oneByOnePng,
    );
  }

  @override
  Future<void> closeDocument(int documentId) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('loads sample PDF and navigates between pages', (tester) async {
    await tester.pumpWidget(
      NativePdfRendererExampleApp(
        renderer: NativePdfRenderer(hostApi: _FakeHostApi()),
      ),
    );

    expect(find.text('Load Sample PDF'), findsOneWidget);
    await tester.tap(find.text('Load Sample PDF'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Page 1 of 2'), findsOneWidget);
    expect(find.textContaining('1224×1584 px'), findsOneWidget);

    await tester.tap(find.byTooltip('Next page'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Page 2 of 2'), findsOneWidget);
  });
}
