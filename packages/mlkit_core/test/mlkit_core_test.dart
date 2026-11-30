import 'dart:typed_data';

import 'package:mlkit_core/mlkit_core.dart';
import 'package:test/test.dart';

void main() {
  group('MlkitRect', () {
    test('supports const construction and value equality', () {
      const a = MlkitRect(left: 10, top: 20, right: 210, bottom: 80);
      const b = MlkitRect(left: 10, top: 20, right: 210, bottom: 80);
      const c = MlkitRect(left: 0, top: 20, right: 210, bottom: 80);

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
      expect(a.toString(), contains('MlkitRect'));
    });
  });

  group('Enums', () {
    test('MlkitImageFormat defines expected values', () {
      expect(
        MlkitImageFormat.values,
        equals([MlkitImageFormat.nv21, MlkitImageFormat.yv12, MlkitImageFormat.yuv420888]),
      );
    });

    test('MlkitEntityType defines expected values', () {
      expect(
        MlkitEntityType.values,
        equals([
          MlkitEntityType.address,
          MlkitEntityType.dateTime,
          MlkitEntityType.email,
          MlkitEntityType.flightNumber,
          MlkitEntityType.iban,
          MlkitEntityType.isbn,
          MlkitEntityType.money,
          MlkitEntityType.paymentCard,
          MlkitEntityType.phone,
          MlkitEntityType.trackingNumber,
          MlkitEntityType.url,
          MlkitEntityType.unknown,
        ]),
      );
    });
  });

  group('MlkitCameraFrame', () {
    test('stores frame metadata and compares bytes by value', () {
      final a = MlkitCameraFrame(
        bytes: Uint8List.fromList([10, 20, 30]),
        width: 1280,
        height: 720,
        rotationDegrees: 90,
        format: .nv21,
      );
      final b = MlkitCameraFrame(
        bytes: Uint8List.fromList([10, 20, 30]),
        width: 1280,
        height: 720,
        rotationDegrees: 90,
        format: .nv21,
      );
      final c = MlkitCameraFrame(
        bytes: Uint8List.fromList([10, 20, 31]),
        width: 1280,
        height: 720,
        rotationDegrees: 180,
        format: .yuv420888,
      );

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
      expect(a.format, equals(MlkitImageFormat.nv21));
      expect(a.rotationDegrees, equals(90));
      expect(a.toString(), contains('3B'));
    });
  });

  group('ML Kit OCR hierarchy', () {
    test('constructs element, line, block, ocr result, and page result with equality', () {
      const rect = MlkitRect(left: 10, top: 10, right: 100, bottom: 40);
      const element = MlkitTextElement(
        text: 'Glucose',
        boundingBox: rect,
        confidence: 0.95,
        recognizedLanguage: 'en',
      );
      const line = MlkitTextLine(
        text: 'Glucose 95 mg/dL',
        boundingBox: rect,
        confidence: 0.94,
        recognizedLanguage: 'en',
        elements: [element],
      );
      const block = MlkitTextBlock(
        text: 'Glucose 95 mg/dL',
        boundingBox: rect,
        recognizedLanguage: 'en',
        lines: [line],
      );
      const resultA = MlkitOcrResult(fullText: 'Glucose 95 mg/dL', blocks: [block]);
      const resultB = MlkitOcrResult(fullText: 'Glucose 95 mg/dL', blocks: [block]);
      const pageA = MlkitPageOcrResult(pageIndex: 2, fullText: 'Glucose 95 mg/dL', blocks: [block]);
      const pageB = MlkitPageOcrResult(pageIndex: 2, fullText: 'Glucose 95 mg/dL', blocks: [block]);

      expect(resultA, equals(resultB));
      expect(resultA.hashCode, equals(resultB.hashCode));
      expect(pageA, equals(pageB));
      expect(pageA.hashCode, equals(pageB.hashCode));
      expect(pageA.pageIndex, equals(2));
      expect(pageA.blocks.single.lines.single.elements.single.confidence, equals(0.95));
    });

    test('supports null optional confidence and recognizedLanguage', () {
      const rect = MlkitRect(left: 0, top: 0, right: 50, bottom: 20);
      const element = MlkitTextElement(text: 'Lab', boundingBox: rect);
      const line = MlkitTextLine(text: 'Lab', boundingBox: rect, elements: [element]);
      const block = MlkitTextBlock(text: 'Lab', boundingBox: rect, lines: [line]);

      expect(element.confidence, isNull);
      expect(element.recognizedLanguage, isNull);
      expect(line.confidence, isNull);
      expect(line.recognizedLanguage, isNull);
      expect(block.recognizedLanguage, isNull);
    });
  });

  group('MlkitEntityMatch', () {
    test('supports optional rawValue and timestampMillis with value equality', () {
      const dateA = MlkitEntityMatch(
        text: 'Nov 29, 2026',
        type: .dateTime,
        startOffset: 0,
        endOffset: 12,
        rawValue: '2026-11-29',
        timestampMillis: 1795910400000,
      );
      const dateB = MlkitEntityMatch(
        text: 'Nov 29, 2026',
        type: .dateTime,
        startOffset: 0,
        endOffset: 12,
        rawValue: '2026-11-29',
        timestampMillis: 1795910400000,
      );
      const email = MlkitEntityMatch(
        text: 'care@arca.local',
        type: .email,
        startOffset: 15,
        endOffset: 30,
      );

      expect(dateA, equals(dateB));
      expect(dateA.hashCode, equals(dateB.hashCode));
      expect(dateA, isNot(equals(email)));
      expect(email.rawValue, isNull);
      expect(email.timestampMillis, isNull);
    });
  });
}
