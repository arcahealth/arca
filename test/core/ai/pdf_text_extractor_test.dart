import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:arca/core/ai/pdf_text_extractor.dart';

void main() {
  group('PdfTextExtractor Tests', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('arca_pdf_test_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('returns empty string when input bytes are invalid or not a PDF', () {
      expect(PdfTextExtractor.extractTextFromBytes(Uint8List(0)), isEmpty);
      expect(PdfTextExtractor.extractTextFromBytes(Uint8List.fromList([1, 2, 3])), isEmpty);
      expect(
        PdfTextExtractor.extractTextFromBytes(Uint8List.fromList(utf8.encode('Not a pdf file'))),
        isEmpty,
      );
    });

    test('extracts text from FlateDecode compressed PDF streams', () async {
      const content = '''
BT
/F1 12 Tf
72 712 Td
(Patient Name: Alex Morgan) Tj
T*
(DOB: 1988-04-12) Tj
T*
[(Rx: ) -10 (Amoxicillin ) -10 (500mg)] TJ
T*
(Allergies: Penicillin) Tj
ET
''';
      final compressed = zlib.encode(utf8.encode(content));

      final pdfBytes = <int>[
        ...utf8.encode('%PDF-1.4\n1 0 obj\n<< /Filter /FlateDecode /Length ${compressed.length} >>\nstream\n'),
        ...compressed,
        ...utf8.encode('\nendstream\nendobj\ntrailer\n<< /Root 1 0 R >>\n%%EOF'),
      ];

      final file = File('${tempDir.path}/test_report.pdf');
      await file.writeAsBytes(pdfBytes);

      final extracted = await PdfTextExtractor.extractText(file);
      expect(extracted, contains('Patient Name: Alex Morgan'));
      expect(extracted, contains('DOB: 1988-04-12'));
      expect(extracted, contains('Rx: Amoxicillin 500mg'));
      expect(extracted, contains('Allergies: Penicillin'));
    });

    test('extracts hex encoded strings from PDF text streams', () {
      // Hex for 'Patient Name: Jane Doe'
      const rawText = 'Patient Name: Jane Doe';
      final hex = rawText.codeUnits.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

      final streamContent =
          '''
BT
<$hex> Tj
ET
''';
      final pdfBytes = utf8.encode(
        '%PDF-1.4\n1 0 obj\n<< /Length ${streamContent.length} >>\nstream\n$streamContent\nendstream\nendobj\n%%EOF',
      );

      final extracted = PdfTextExtractor.extractTextFromBytes(Uint8List.fromList(pdfBytes));
      expect(extracted, contains('Patient Name: Jane Doe'));
    });

    test('decodes octal escape sequences in PDF strings', () {
      // Octal \101 = 'A', \154 = 'l', \145 = 'e', \170 = 'x'
      const streamContent = r'''
BT
(\101\154\145\170 Morgan) Tj
ET
''';
      final pdfBytes = utf8.encode(
        '%PDF-1.4\n1 0 obj\n<< /Length ${streamContent.length} >>\nstream\n$streamContent\nendstream\nendobj\n%%EOF',
      );

      final extracted = PdfTextExtractor.extractTextFromBytes(Uint8List.fromList(pdfBytes));
      expect(extracted, contains('Alex Morgan'));
    });
  });
}
