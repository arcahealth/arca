import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mlkit_text_recognition/mlkit_text_recognition.dart';
import 'package:mlkit_text_recognition/src/text_recognition_api.g.dart';

final class _FakeHostApi implements MlkitTextRecognitionHostApi {
  String? lastFilePath;
  Uint8List? lastImageBytes;
  String? lastPdfPath;
  Uint8List? lastPdfBytes;
  double? lastRenderScale;
  Uint8List? lastFrameBytes;
  int? lastFrameWidth;
  int? lastFrameHeight;
  int? lastFrameRotation;
  int? lastFrameFormat;

  WireMlkitOcrResult ocrResultToReturn = _sampleWireOcrResult();
  List<WireMlkitPageOcrResult> pdfPagesToReturn = [
    WireMlkitPageOcrResult(
      pageIndex: 0,
      fullText: 'Page 0',
      blocks: [_sampleWireBlock()],
    ),
    WireMlkitPageOcrResult(
      pageIndex: 1,
      fullText: 'Page 1',
      blocks: [],
    ),
  ];

  @override
  Future<WireMlkitOcrResult> recognizeFromFile(String filePath) async {
    lastFilePath = filePath;
    return ocrResultToReturn;
  }

  @override
  Future<WireMlkitOcrResult> recognizeFromBytes(Uint8List imageBytes) async {
    lastImageBytes = imageBytes;
    return ocrResultToReturn;
  }

  @override
  Future<List<WireMlkitPageOcrResult>> recognizeFromPdfFile(String pdfPath, double renderScale) async {
    lastPdfPath = pdfPath;
    lastRenderScale = renderScale;
    return pdfPagesToReturn;
  }

  @override
  Future<List<WireMlkitPageOcrResult>> recognizeFromPdfBytes(Uint8List pdfBytes, double renderScale) async {
    lastPdfBytes = pdfBytes;
    lastRenderScale = renderScale;
    return pdfPagesToReturn;
  }

  @override
  Future<WireMlkitOcrResult> recognizeFromCameraFrame(
    Uint8List bytes,
    int width,
    int height,
    int rotationDegrees,
    int imageFormat,
  ) async {
    lastFrameBytes = bytes;
    lastFrameWidth = width;
    lastFrameHeight = height;
    lastFrameRotation = rotationDegrees;
    lastFrameFormat = imageFormat;
    return ocrResultToReturn;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

WireMlkitTextBlock _sampleWireBlock() => WireMlkitTextBlock(
  text: 'Glucose 95 mg/dL',
  boundingBox: WireMlkitRect(left: 10, top: 20, right: 220, bottom: 60),
  recognizedLanguage: 'en',
  lines: [
    WireMlkitTextLine(
      text: 'Glucose 95 mg/dL',
      boundingBox: WireMlkitRect(left: 10, top: 20, right: 220, bottom: 60),
      confidence: 0.96,
      recognizedLanguage: 'en',
      elements: [
        WireMlkitTextElement(
          text: 'Glucose',
          boundingBox: WireMlkitRect(left: 10, top: 20, right: 90, bottom: 60),
          confidence: 0.98,
          recognizedLanguage: 'en',
        ),
        WireMlkitTextElement(
          text: '95',
          boundingBox: WireMlkitRect(left: 95, top: 20, right: 130, bottom: 60),
        ),
      ],
    ),
  ],
);

WireMlkitOcrResult _sampleWireOcrResult() => WireMlkitOcrResult(
  fullText: 'Glucose 95 mg/dL',
  blocks: [_sampleWireBlock()],
);

void main() {
  late _FakeHostApi fakeHostApi;
  late MlkitTextRecognizer recognizer;

  setUp(() {
    fakeHostApi = _FakeHostApi();
    recognizer = MlkitTextRecognizer(hostApi: fakeHostApi);
  });

  group('MlkitTextRecognizer', () {
    test('defers native interop lookup lazily until a method is invoked', () {
      // Constructing without a hostApi override must not touch DartJNI at construction time.
      final lazyRecognizer = MlkitTextRecognizer(messageChannelSuffix: 'custom');
      expect(lazyRecognizer.messageChannelSuffix, equals('custom'));
    });

    test('recognizeFromFile forwards path and maps nested OCR models', () async {
      final result = await recognizer.recognizeFromFile('/tmp/lab_report.png');

      expect(fakeHostApi.lastFilePath, equals('/tmp/lab_report.png'));
      expect(result.fullText, equals('Glucose 95 mg/dL'));
      expect(result.blocks, hasLength(1));

      final block = result.blocks.single;
      expect(block.text, equals('Glucose 95 mg/dL'));
      expect(block.boundingBox, equals(const MlkitRect(left: 10, top: 20, right: 220, bottom: 60)));
      expect(block.recognizedLanguage, equals('en'));

      final line = block.lines.single;
      expect(line.confidence, equals(0.96));
      expect(line.elements, hasLength(2));
      expect(line.elements[0].text, equals('Glucose'));
      expect(line.elements[0].confidence, equals(0.98));
      expect(line.elements[1].text, equals('95'));
      expect(line.elements[1].confidence, isNull);
      expect(line.elements[1].recognizedLanguage, isNull);
    });

    test('recognizeFromBytes forwards bytes and maps OCR result', () async {
      final bytes = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]);

      final result = await recognizer.recognizeFromBytes(bytes);

      expect(fakeHostApi.lastImageBytes, equals(bytes));
      expect(result.fullText, equals('Glucose 95 mg/dL'));
    });

    test('recognizeFromPdfFile forwards path and renderScale and maps pages', () async {
      final pages = await recognizer.recognizeFromPdfFile('/tmp/panel.pdf', renderScale: 1.5);

      expect(fakeHostApi.lastPdfPath, equals('/tmp/panel.pdf'));
      expect(fakeHostApi.lastRenderScale, equals(1.5));
      expect(pages, hasLength(2));
      expect(pages[0].pageIndex, equals(0));
      expect(pages[0].fullText, equals('Page 0'));
      expect(pages[0].blocks, hasLength(1));
      expect(pages[1].pageIndex, equals(1));
      expect(pages[1].blocks, isEmpty);
    });

    test('recognizeFromPdfBytes uses default renderScale 2.0 and maps pages', () async {
      final pdfBytes = Uint8List.fromList([0x25, 0x50, 0x44, 0x46]);

      final pages = await recognizer.recognizeFromPdfBytes(pdfBytes);

      expect(fakeHostApi.lastPdfBytes, equals(pdfBytes));
      expect(fakeHostApi.lastRenderScale, equals(2.0));
      expect(pages, hasLength(2));
    });

    test('recognizeFromCameraFrame maps all MlkitImageFormat values to Android codes', () async {
      final formats = <(MlkitImageFormat, int)>[
        (.nv21, 17),
        (.yv12, 842094169),
        (.yuv420888, 35),
      ];

      for (final (format, expectedCode) in formats) {
        final frame = MlkitCameraFrame(
          bytes: Uint8List.fromList([1, 2, 3, 4]),
          width: 640,
          height: 480,
          rotationDegrees: 90,
          format: format,
        );

        final result = await recognizer.recognizeFromCameraFrame(frame);

        expect(fakeHostApi.lastFrameBytes, equals(frame.bytes));
        expect(fakeHostApi.lastFrameWidth, equals(640));
        expect(fakeHostApi.lastFrameHeight, equals(480));
        expect(fakeHostApi.lastFrameRotation, equals(90));
        expect(fakeHostApi.lastFrameFormat, equals(expectedCode));
        expect(result.fullText, equals('Glucose 95 mg/dL'));
      }
    });

    test('rejects invalid inputs before invoking host API', () async {
      await expectLater(recognizer.recognizeFromFile(''), throwsArgumentError);
      await expectLater(recognizer.recognizeFromBytes(Uint8List(0)), throwsArgumentError);
      await expectLater(recognizer.recognizeFromPdfFile(''), throwsArgumentError);
      await expectLater(recognizer.recognizeFromPdfFile('/tmp/a.pdf', renderScale: 0), throwsArgumentError);
      await expectLater(recognizer.recognizeFromPdfBytes(Uint8List(0)), throwsArgumentError);
      await expectLater(
        recognizer.recognizeFromPdfBytes(Uint8List.fromList([1]), renderScale: double.infinity),
        throwsArgumentError,
      );
      await expectLater(
        recognizer.recognizeFromCameraFrame(
          MlkitCameraFrame(
            bytes: Uint8List(0),
            width: 640,
            height: 480,
            rotationDegrees: 0,
            format: .nv21,
          ),
        ),
        throwsArgumentError,
      );
      await expectLater(
        recognizer.recognizeFromCameraFrame(
          MlkitCameraFrame(
            bytes: Uint8List.fromList([1]),
            width: 0,
            height: 480,
            rotationDegrees: 0,
            format: .nv21,
          ),
        ),
        throwsArgumentError,
      );

      expect(fakeHostApi.lastFilePath, isNull);
      expect(fakeHostApi.lastImageBytes, isNull);
      expect(fakeHostApi.lastPdfPath, isNull);
      expect(fakeHostApi.lastPdfBytes, isNull);
      expect(fakeHostApi.lastFrameBytes, isNull);
    });
  });
}
