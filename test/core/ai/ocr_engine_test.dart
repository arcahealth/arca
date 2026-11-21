import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arca/core/ai/ocr_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DefaultOcrEngine Tests', () {
    late DefaultOcrEngine engine;
    late Directory tempDir;

    setUp(() async {
      engine = DefaultOcrEngine();
      tempDir = await Directory.systemTemp.createTemp('arca_ocr_test_');
    });

    tearDown(() async {
      await engine.dispose();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('returns empty string when file path does not exist', () async {
      final text = await engine.recognizeText('/non/existent/doc.jpg');
      expect(text, isEmpty);
    });

    test('OcrEngine.isSupported correctly validates file extensions', () {
      expect(OcrEngine.isSupported('notes.txt'), isTrue);
      expect(OcrEngine.isSupported('records.JSON'), isTrue);
      expect(OcrEngine.isSupported('summary.md'), isTrue);
      expect(OcrEngine.isSupported('labs.csv'), isTrue);

      expect(OcrEngine.isSupported('scan.jpg'), isTrue);
      expect(OcrEngine.isSupported('scan.jpeg'), isTrue);
      expect(OcrEngine.isSupported('scan.png'), isTrue);
      expect(OcrEngine.isSupported('doc.pdf'), isTrue);
      expect(OcrEngine.isSupported('photo.heic'), isTrue);
      expect(OcrEngine.isSupported('image.webp'), isTrue);

      expect(OcrEngine.isSupported('video.mp4'), isFalse);
      expect(OcrEngine.isSupported('archive.zip'), isFalse);
      expect(OcrEngine.isSupported('file_without_ext'), isFalse);
    });

    test('returns empty string when file is an unsupported format', () async {
      final unsupportedFile = File('${tempDir.path}/report.zip');
      await unsupportedFile.writeAsString('fake archive bytes');

      final text = await engine.recognizeText(unsupportedFile.path);
      expect(text, isEmpty);
    });

    test('extracts text directly from textual files and fixtures', () async {
      final sampleFile = File('${tempDir.path}/clinical_note.txt');
      await sampleFile.writeAsString(
        'Patient Name: Alex Morgan\nDOB: 1988-04-12\nRx: Amoxicillin 500mg',
      );

      final text = await engine.recognizeText(sampleFile.path);
      expect(text, contains('Patient Name: Alex Morgan'));
      expect(text, contains('Rx: Amoxicillin 500mg'));
    });

    test('recognizeAll combines multiple document pages with page breaks', () async {
      final page1 = File('${tempDir.path}/page1.txt');
      await page1.writeAsString('Page 1 Header\nPatient: Jane Doe');

      final page2 = File('${tempDir.path}/page2.txt');
      await page2.writeAsString('Page 2 Details\nAllergies: Penicillin');

      final combined = await engine.recognizeAll([page1.path, page2.path]);
      expect(combined, contains('Page 1 Header'));
      expect(combined, contains('--- Page Break ---'));
      expect(combined, contains('Page 2 Details'));
    });

    test('recognizeAll returns empty string when list is empty', () async {
      final result = await engine.recognizeAll([]);
      expect(result, isEmpty);
    });

    test('extracts text from PDF file via PdfTextExtractor integration', () async {
      const content = '''
BT
(Patient Name: Alex Morgan) Tj
T*
(Rx: Amoxicillin 500mg) Tj
ET
''';
      final compressed = zlib.encode(utf8.encode(content));
      final pdfBytes = <int>[
        ...utf8.encode('%PDF-1.4\n1 0 obj\n<< /Filter /FlateDecode /Length ${compressed.length} >>\nstream\n'),
        ...compressed,
        ...utf8.encode('\nendstream\nendobj\n%%EOF'),
      ];

      final pdfFile = File('${tempDir.path}/report.pdf');
      await pdfFile.writeAsBytes(pdfBytes);

      final text = await engine.recognizeText(pdfFile.path);
      expect(text, contains('Patient Name: Alex Morgan'));
      expect(text, contains('Rx: Amoxicillin 500mg'));
    });

    test('invokes platform channel for native OCR when available', () async {
      final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        const MethodChannel('arca/ocr'),
        (call) async {
          if (call.method == 'recognizeText') {
            return 'Platform OCR: Patient Alex Morgan\nRx: Lisinopril 10mg';
          }
          return null;
        },
      );

      final imageFile = File('${tempDir.path}/photo.jpg');
      await imageFile.writeAsBytes([0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10]);

      final text = await engine.recognizeText(imageFile.path);
      expect(text, contains('Platform OCR: Patient Alex Morgan'));

      messenger.setMockMethodCallHandler(const MethodChannel('arca/ocr'), null);
    });
  });
}
