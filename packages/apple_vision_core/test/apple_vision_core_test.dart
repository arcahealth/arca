import 'dart:typed_data';

import 'package:apple_vision_core/apple_vision_core.dart';
import 'package:test/test.dart';

void main() {
  group('VisionNormalizedRect', () {
    test('supports const construction and value equality', () {
      const a = VisionNormalizedRect(left: 0.1, top: 0.2, width: 0.5, height: 0.3);
      const b = VisionNormalizedRect(left: 0.1, top: 0.2, width: 0.5, height: 0.3);
      const c = VisionNormalizedRect(left: 0.2, top: 0.2, width: 0.5, height: 0.3);

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
      expect(a.toString(), contains('VisionNormalizedRect'));
    });
  });

  group('Enums', () {
    test('VisionRecognitionLevel defines expected values', () {
      expect(VisionRecognitionLevel.values, equals([VisionRecognitionLevel.fast, VisionRecognitionLevel.accurate]));
    });

    test('VisionPixelFormat defines expected values', () {
      expect(
        VisionPixelFormat.values,
        equals([VisionPixelFormat.bgra8888, VisionPixelFormat.nv12, VisionPixelFormat.yuv420]),
      );
    });

    test('NlTagScheme defines expected values', () {
      expect(
        NlTagScheme.values,
        equals([
          NlTagScheme.nameType,
          NlTagScheme.lexicalClass,
          NlTagScheme.lemma,
          NlTagScheme.language,
          NlTagScheme.nameTypeOrLexicalClass,
        ]),
      );
    });

    test('DataDetectorCheckingType defines expected values', () {
      expect(
        DataDetectorCheckingType.values,
        equals([
          DataDetectorCheckingType.date,
          DataDetectorCheckingType.address,
          DataDetectorCheckingType.link,
          DataDetectorCheckingType.phoneNumber,
          DataDetectorCheckingType.transitInformation,
        ]),
      );
    });
  });

  group('VisionCameraFrame', () {
    test('stores frame metadata and compares bytes by value', () {
      final a = VisionCameraFrame(
        bytes: Uint8List.fromList([1, 2, 3, 4]),
        width: 1920,
        height: 1080,
        bytesPerRow: 7680,
        format: .bgra8888,
        cgImageOrientation: 1,
      );
      final b = VisionCameraFrame(
        bytes: Uint8List.fromList([1, 2, 3, 4]),
        width: 1920,
        height: 1080,
        bytesPerRow: 7680,
        format: .bgra8888,
        cgImageOrientation: 1,
      );
      final c = VisionCameraFrame(
        bytes: Uint8List.fromList([1, 2, 3, 5]),
        width: 1920,
        height: 1080,
        bytesPerRow: 7680,
        format: .nv12,
        cgImageOrientation: 6,
      );

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
      expect(a.format, equals(VisionPixelFormat.bgra8888));
      expect(a.cgImageOrientation, equals(1));
      expect(a.toString(), contains('4B'));
    });
  });

  group('Vision OCR models', () {
    test('VisionTextBlock, VisionOcrResult, and VisionPageOcrResult support const and equality', () {
      const rect = VisionNormalizedRect(left: 0.05, top: 0.1, width: 0.8, height: 0.12);
      const block = VisionTextBlock(text: 'Hemoglobin A1c', confidence: 0.98, boundingBox: rect);
      const ocrA = VisionOcrResult(fullText: 'Hemoglobin A1c', blocks: [block]);
      const ocrB = VisionOcrResult(fullText: 'Hemoglobin A1c', blocks: [block]);
      const pageA = VisionPageOcrResult(pageIndex: 0, fullText: 'Hemoglobin A1c', blocks: [block]);
      const pageB = VisionPageOcrResult(pageIndex: 0, fullText: 'Hemoglobin A1c', blocks: [block]);
      const pageOther = VisionPageOcrResult(pageIndex: 1, fullText: 'Hemoglobin A1c', blocks: [block]);

      expect(ocrA, equals(ocrB));
      expect(ocrA.hashCode, equals(ocrB.hashCode));
      expect(pageA, equals(pageB));
      expect(pageA.hashCode, equals(pageB.hashCode));
      expect(pageA, isNot(equals(pageOther)));
      expect(pageA.blocks.single.confidence, equals(0.98));
    });
  });

  group('NlTagResult', () {
    test('supports const construction and value equality', () {
      const a = NlTagResult(
        text: 'Dr. Jane Doe',
        tag: 'PersonalName',
        scheme: .nameType,
        startOffset: 0,
        endOffset: 12,
      );
      const b = NlTagResult(
        text: 'Dr. Jane Doe',
        tag: 'PersonalName',
        scheme: .nameType,
        startOffset: 0,
        endOffset: 12,
      );

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a.scheme, equals(NlTagScheme.nameType));
      expect(a.startOffset, equals(0));
      expect(a.endOffset, equals(12));
    });
  });

  group('DataDetectorMatch', () {
    test('supports optional fields and value equality', () {
      const dateMatch = DataDetectorMatch(
        text: '2026-11-29',
        type: .date,
        startOffset: 10,
        endOffset: 20,
        isoDate: '2026-11-29T00:00:00Z',
      );
      const phoneMatch = DataDetectorMatch(
        text: '+1-555-0100',
        type: .phoneNumber,
        startOffset: 30,
        endOffset: 41,
        phoneNumber: '+15550100',
      );
      const linkMatch = DataDetectorMatch(
        text: 'https://example.org',
        type: .link,
        startOffset: 50,
        endOffset: 69,
        url: 'https://example.org',
      );

      expect(dateMatch.isoDate, equals('2026-11-29T00:00:00Z'));
      expect(dateMatch.url, isNull);
      expect(dateMatch.phoneNumber, isNull);
      expect(phoneMatch.phoneNumber, equals('+15550100'));
      expect(linkMatch.url, equals('https://example.org'));
      expect(dateMatch, isNot(equals(phoneMatch)));
    });
  });
}
