import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mlkit_text_recognition/mlkit_text_recognition.dart';
import 'package:mlkit_text_recognition/src/text_recognition_api.g.dart';
import 'package:native_pdf_renderer/native_pdf_renderer.dart';
import 'package:native_pdf_renderer/src/pdf_renderer_api.g.dart';

import 'package:mlkit_text_recognition_example/main.dart';
import 'package:mlkit_text_recognition_example/sample_inputs.dart';

final class _FakePdfHostApi implements NativePdfRendererHostApi {
  double? lastRenderScale;
  bool openedBytes = false;

  @override
  Future<int> openBytes(Uint8List pdfBytes) async {
    openedBytes = true;
    return 1;
  }

  @override
  Future<int> getPageCount(int documentId) async => 2;

  @override
  Future<WirePdfRenderedPage> renderPage(int documentId, int pageIndex, double renderScale) async {
    lastRenderScale = renderScale;
    return WirePdfRenderedPage(
      pageIndex: pageIndex,
      width: 612,
      height: 792,
      pngBytes: Uint8List.fromList([0x89, 0x50, pageIndex]),
    );
  }

  @override
  Future<void> closeDocument(int documentId) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _FakeMlkitHostApi implements MlkitTextRecognitionHostApi {
  String? lastMethod;
  int? lastFrameFormat;
  List<WireMlkitOcrResult>? queuedResults;

  WireMlkitOcrResult _sampleResult(String text) => WireMlkitOcrResult(
    fullText: text,
    blocks: [
      WireMlkitTextBlock(
        text: text,
        boundingBox: WireMlkitRect(left: 10, top: 20, right: 200, bottom: 60),
        recognizedLanguage: 'en',
        lines: [
          WireMlkitTextLine(
            text: text,
            boundingBox: WireMlkitRect(left: 10, top: 20, right: 200, bottom: 60),
            confidence: 0.97,
            recognizedLanguage: 'en',
            elements: [
              WireMlkitTextElement(
                text: text,
                boundingBox: WireMlkitRect(left: 10, top: 20, right: 200, bottom: 60),
                confidence: 0.97,
                recognizedLanguage: 'en',
              ),
            ],
          ),
        ],
      ),
    ],
  );

  @override
  Future<WireMlkitOcrResult> recognizeFromBytes(Uint8List imageBytes) async {
    lastMethod = 'recognizeFromBytes';
    if (queuedResults != null && queuedResults!.isNotEmpty) {
      return queuedResults!.removeAt(0);
    }
    return _sampleResult('Hemoglobin A1c: 6.4%');
  }

  @override
  Future<WireMlkitOcrResult> recognizeFromCameraFrame(
    Uint8List bytes,
    int width,
    int height,
    int rotationDegrees,
    int imageFormat,
  ) async {
    lastMethod = 'recognizeFromCameraFrame';
    lastFrameFormat = imageFormat;
    return _sampleResult('Camera Frame OK');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('buildSamplePdfBytes produces valid multi-page PDF structure', () {
    final bytes = buildSamplePdfBytes(const [
      ['Page 1 line'],
      ['Page 2 line'],
    ]);
    final ascii = latin1.decode(bytes);
    expect(ascii, startsWith('%PDF-1.4\n'));
    expect(ascii, contains('/Count 2'));
    expect(ascii, contains('(Page 1 line) Tj'));
    expect(ascii, contains('(Page 2 line) Tj'));
    expect(ascii, contains('xref\n0 8\n'));
    expect(ascii, endsWith('%%EOF\n'));
  });

  test('rgbaToMlkitCameraFrame produces expected buffer sizes for all pixel formats', () {
    const width = 32;
    const height = 16;
    final rgba = Uint8List(width * height * 4);

    final nv21 = rgbaToMlkitCameraFrame(rgba, width, height, .nv21);
    expect(nv21.bytes.length, width * height + width * (height ~/ 2));

    final yv12 = rgbaToMlkitCameraFrame(rgba, width, height, .yv12);
    expect(yv12.bytes.length, width * height + 2 * (width ~/ 2) * (height ~/ 2));

    final yuv420888 = rgbaToMlkitCameraFrame(rgba, width, height, .yuv420888);
    expect(yuv420888.bytes.length, width * height + 2 * (width ~/ 2) * (height ~/ 2));
  });

  testWidgets('runs sample OCR actions and renders recognized blocks and PDF pages', (tester) async {
    final fakeApi = _FakeMlkitHostApi();
    final fakePdfApi = _FakePdfHostApi();
    final recognizer = MlkitTextRecognizer(
      hostApi: fakeApi,
      pdfRenderer: NativePdfRenderer(hostApi: fakePdfApi),
    );
    final tinyPng = Uint8List.fromList(const [
      0x89,
      0x50,
      0x4E,
      0x47,
      0x0D,
      0x0A,
      0x1A,
      0x0A,
      0x00,
      0x00,
      0x00,
      0x0D,
      0x49,
      0x48,
      0x44,
      0x52,
      0x00,
      0x00,
      0x00,
      0x01,
      0x00,
      0x00,
      0x00,
      0x01,
      0x08,
      0x06,
      0x00,
      0x00,
      0x00,
      0x1F,
      0x15,
      0xC4,
      0x89,
      0x00,
      0x00,
      0x00,
      0x0A,
      0x49,
      0x44,
      0x41,
      0x54,
      0x78,
      0x9C,
      0x63,
      0x00,
      0x01,
      0x00,
      0x00,
      0x05,
      0x00,
      0x01,
      0x0D,
      0x0A,
      0x2D,
      0xB4,
      0x00,
      0x00,
      0x00,
      0x00,
      0x49,
      0x45,
      0x4E,
      0x44,
      0xAE,
      0x42,
      0x60,
      0x82,
    ]);

    await tester.pumpWidget(
      MlkitTextRecognitionExampleApp(
        recognizer: recognizer,
        autoRunSampleOnStart: false,
        sampleImageRenderer: (_) async => RenderedSampleImage(
          pngBytes: tinyPng,
          rgbaBytes: Uint8List(4),
          width: 1,
          height: 1,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sample Image (Bytes)'));
    await tester.pumpAndSettle();

    expect(fakeApi.lastMethod, 'recognizeFromBytes');
    final listScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('Sample PNG Bytes'), 200, scrollable: listScrollable);
    expect(find.text('Sample PNG Bytes'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Rect: (10, 20, 200, 60) • 1 lines, 1 words • Lang: en'),
      200,
      scrollable: listScrollable,
    );
    expect(find.text('Rect: (10, 20, 200, 60) • 1 lines, 1 words • Lang: en'), findsOneWidget);

    fakeApi.queuedResults = [
      fakeApi._sampleResult('ARCA CLINICAL SUMMARY - PAGE 1'),
      WireMlkitOcrResult(
        fullText: 'ARCA LABORATORY RESULTS - PAGE 2',
        blocks: const [],
      ),
    ];
    await tester.scrollUntilVisible(find.text('Sample PDF (Bytes)'), -200, scrollable: listScrollable);
    await tester.drag(listScrollable, const Offset(0, 150));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sample PDF (Bytes)'));
    await tester.pumpAndSettle();

    expect(fakePdfApi.openedBytes, isTrue);
    expect(fakePdfApi.lastRenderScale, 2.0);
    await tester.scrollUntilVisible(find.text('Page 2 (0 blocks)'), 200, scrollable: listScrollable);
    expect(find.text('Page 1 (1 blocks)'), findsOneWidget);
    expect(find.text('Page 2 (0 blocks)'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Run Camera Frame (nv21)'), -200, scrollable: listScrollable);
    await tester.drag(listScrollable, const Offset(0, 150));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Run Camera Frame (nv21)'));
    await tester.pumpAndSettle();

    expect(fakeApi.lastMethod, 'recognizeFromCameraFrame');
    expect(fakeApi.lastFrameFormat, 17);
  });
}
