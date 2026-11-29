import 'dart:typed_data';

import 'package:apple_vision_text_recognition/apple_vision_text_recognition.dart';
import 'package:apple_vision_text_recognition/src/text_recognition_api.g.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakeHostApi implements AppleVisionTextRecognitionHostApi {
  String? lastMethod;
  String? lastPath;
  Uint8List? lastBytes;
  List<String>? lastLanguages;
  bool? lastAccurate;
  bool? lastUsesLanguageCorrection;
  double? lastRenderScale;
  int? lastWidth;
  int? lastHeight;
  int? lastBytesPerRow;
  int? lastPixelFormat;
  int? lastCgImageOrientation;

  OcrResult ocrResultToReturn = OcrResult(
    fullText: 'Hemoglobin A1c\n6.4%',
    blocks: [
      OcrTextBlock(
        text: 'Hemoglobin A1c',
        confidence: 0.99,
        boundingBox: OcrNormalizedRect(left: 0.1, top: 0.2, width: 0.5, height: 0.08),
      ),
      OcrTextBlock(
        text: '6.4%',
        confidence: 0.95,
        boundingBox: OcrNormalizedRect(left: 0.1, top: 0.3, width: 0.2, height: 0.08),
      ),
    ],
  );

  List<PageOcrResult> pagesToReturn = [
    PageOcrResult(
      pageIndex: 0,
      fullText: 'Page 1',
      blocks: [
        OcrTextBlock(
          text: 'Page 1',
          confidence: 0.97,
          boundingBox: OcrNormalizedRect(left: 0.05, top: 0.05, width: 0.3, height: 0.05),
        ),
      ],
    ),
    PageOcrResult(
      pageIndex: 1,
      fullText: 'Page 2',
      blocks: const [],
    ),
  ];

  @override
  Future<OcrResult> recognizeFromFile(
    String filePath,
    List<String> languages,
    bool accurate,
    bool usesLanguageCorrection,
  ) async {
    lastMethod = 'recognizeFromFile';
    lastPath = filePath;
    lastLanguages = languages;
    lastAccurate = accurate;
    lastUsesLanguageCorrection = usesLanguageCorrection;
    return ocrResultToReturn;
  }

  @override
  Future<OcrResult> recognizeFromBytes(
    Uint8List bytes,
    List<String> languages,
    bool accurate,
    bool usesLanguageCorrection,
  ) async {
    lastMethod = 'recognizeFromBytes';
    lastBytes = bytes;
    lastLanguages = languages;
    lastAccurate = accurate;
    lastUsesLanguageCorrection = usesLanguageCorrection;
    return ocrResultToReturn;
  }

  @override
  Future<List<PageOcrResult>> recognizeFromPdfFile(
    String pdfPath,
    List<String> languages,
    bool accurate,
    bool usesLanguageCorrection,
    double renderScale,
  ) async {
    lastMethod = 'recognizeFromPdfFile';
    lastPath = pdfPath;
    lastLanguages = languages;
    lastAccurate = accurate;
    lastUsesLanguageCorrection = usesLanguageCorrection;
    lastRenderScale = renderScale;
    return pagesToReturn;
  }

  @override
  Future<List<PageOcrResult>> recognizeFromPdfBytes(
    Uint8List pdfBytes,
    List<String> languages,
    bool accurate,
    bool usesLanguageCorrection,
    double renderScale,
  ) async {
    lastMethod = 'recognizeFromPdfBytes';
    lastBytes = pdfBytes;
    lastLanguages = languages;
    lastAccurate = accurate;
    lastUsesLanguageCorrection = usesLanguageCorrection;
    lastRenderScale = renderScale;
    return pagesToReturn;
  }

  @override
  Future<OcrResult> recognizeFromCameraFrame(
    Uint8List bytes,
    int width,
    int height,
    int bytesPerRow,
    int pixelFormat,
    int cgImageOrientation,
    List<String> languages,
    bool accurate,
    bool usesLanguageCorrection,
  ) async {
    lastMethod = 'recognizeFromCameraFrame';
    lastBytes = bytes;
    lastWidth = width;
    lastHeight = height;
    lastBytesPerRow = bytesPerRow;
    lastPixelFormat = pixelFormat;
    lastCgImageOrientation = cgImageOrientation;
    lastLanguages = languages;
    lastAccurate = accurate;
    lastUsesLanguageCorrection = usesLanguageCorrection;
    return ocrResultToReturn;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _FakeHostApi fakeApi;
  late AppleVisionTextRecognition ocr;

  setUp(() {
    fakeApi = _FakeHostApi();
    ocr = AppleVisionTextRecognition(api: fakeApi);
  });

  group('AppleVisionTextRecognition', () {
    test('recognizeFromFile forwards options and maps OcrResult to VisionOcrResult', () async {
      final result = await ocr.recognizeFromFile(
        '/tmp/lab_report.png',
        languages: const ['en-US', 'fr-FR'],
        recognitionLevel: .fast,
        usesLanguageCorrection: false,
      );

      expect(fakeApi.lastMethod, 'recognizeFromFile');
      expect(fakeApi.lastPath, '/tmp/lab_report.png');
      expect(fakeApi.lastLanguages, ['en-US', 'fr-FR']);
      expect(fakeApi.lastAccurate, isFalse);
      expect(fakeApi.lastUsesLanguageCorrection, isFalse);

      expect(result.fullText, 'Hemoglobin A1c\n6.4%');
      expect(result.blocks, hasLength(2));
      expect(result.blocks.first.text, 'Hemoglobin A1c');
      expect(result.blocks.first.confidence, 0.99);
      expect(
        result.blocks.first.boundingBox,
        const VisionNormalizedRect(left: 0.1, top: 0.2, width: 0.5, height: 0.08),
      );
    });

    test('recognizeFromBytes forwards bytes and defaults to accurate with language correction', () async {
      final bytes = Uint8List.fromList([1, 2, 3, 4]);
      final result = await ocr.recognizeFromBytes(bytes);

      expect(fakeApi.lastMethod, 'recognizeFromBytes');
      expect(fakeApi.lastBytes, bytes);
      expect(fakeApi.lastLanguages, isEmpty);
      expect(fakeApi.lastAccurate, isTrue);
      expect(fakeApi.lastUsesLanguageCorrection, isTrue);
      expect(result.blocks, hasLength(2));
    });

    test('recognizeFromPdfFile forwards renderScale and maps page results', () async {
      final pages = await ocr.recognizeFromPdfFile(
        '/tmp/report.pdf',
        languages: const ['en-US'],
        renderScale: 3.0,
      );

      expect(fakeApi.lastMethod, 'recognizeFromPdfFile');
      expect(fakeApi.lastPath, '/tmp/report.pdf');
      expect(fakeApi.lastRenderScale, 3.0);
      expect(fakeApi.lastAccurate, isTrue);
      expect(pages, hasLength(2));
      expect(pages[0].pageIndex, 0);
      expect(pages[0].fullText, 'Page 1');
      expect(pages[0].blocks.single.text, 'Page 1');
      expect(pages[1].pageIndex, 1);
      expect(pages[1].blocks, isEmpty);
    });

    test('recognizeFromPdfBytes forwards bytes and default renderScale 2.0', () async {
      final pdfBytes = Uint8List.fromList([0x25, 0x50, 0x44, 0x46]);
      final pages = await ocr.recognizeFromPdfBytes(pdfBytes);

      expect(fakeApi.lastMethod, 'recognizeFromPdfBytes');
      expect(fakeApi.lastBytes, pdfBytes);
      expect(fakeApi.lastRenderScale, 2.0);
      expect(pages, hasLength(2));
    });

    test('recognizeFromPdfFile and recognizeFromPdfBytes reject non-positive or non-finite renderScale', () async {
      await expectLater(
        () => ocr.recognizeFromPdfFile('/tmp/report.pdf', renderScale: 0),
        throwsArgumentError,
      );
      await expectLater(
        () => ocr.recognizeFromPdfBytes(Uint8List(4), renderScale: -1.5),
        throwsArgumentError,
      );
      await expectLater(
        () => ocr.recognizeFromPdfBytes(Uint8List(4), renderScale: double.nan),
        throwsArgumentError,
      );
    });

    test('recognizeFromCameraFrame maps all VisionPixelFormat values correctly', () async {
      final formatCodes = <VisionPixelFormat, int>{
        .bgra8888: 0,
        .nv12: 1,
        .yuv420: 2,
      };

      for (final entry in formatCodes.entries) {
        final frameBytes = Uint8List.fromList([10, 20, 30, 40]);
        final frame = VisionCameraFrame(
          bytes: frameBytes,
          width: 640,
          height: 480,
          bytesPerRow: 2560,
          format: entry.key,
          cgImageOrientation: 6,
        );

        final result = await ocr.recognizeFromCameraFrame(
          frame,
          languages: const ['en-US'],
          recognitionLevel: .fast,
          usesLanguageCorrection: false,
        );

        expect(fakeApi.lastMethod, 'recognizeFromCameraFrame');
        expect(fakeApi.lastBytes, frameBytes);
        expect(fakeApi.lastWidth, 640);
        expect(fakeApi.lastHeight, 480);
        expect(fakeApi.lastBytesPerRow, 2560);
        expect(fakeApi.lastPixelFormat, entry.value);
        expect(fakeApi.lastCgImageOrientation, 6);
        expect(fakeApi.lastAccurate, isFalse);
        expect(fakeApi.lastUsesLanguageCorrection, isFalse);
        expect(result.fullText, 'Hemoglobin A1c\n6.4%');
      }
    });

    test('recognizeFromCameraFrame rejects non-positive frame dimensions', () async {
      final invalidFrame = VisionCameraFrame(
        bytes: Uint8List(4),
        width: 0,
        height: 480,
        bytesPerRow: 640,
        format: .bgra8888,
        cgImageOrientation: 1,
      );

      await expectLater(
        () => ocr.recognizeFromCameraFrame(invalidFrame),
        throwsArgumentError,
      );
    });
  });
}
