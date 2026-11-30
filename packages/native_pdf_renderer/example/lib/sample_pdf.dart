import 'dart:convert';
import 'dart:typed_data';

/// Builds a minimal valid multi-page PDF in memory for offline sample previews.
Uint8List buildSamplePdfBytes(List<List<String>> pages) {
  final objects = <String>[];

  // Object 1: Catalog, Object 2: Pages, Object 3: Helvetica Font.
  final pageObjectNumbers = <int>[];
  var nextObjectNumber = 4;
  for (var i = 0; i < pages.length; i++) {
    pageObjectNumbers.add(nextObjectNumber);
    nextObjectNumber += 2;
  }

  objects.add('1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n');
  final kids = pageObjectNumbers.map((n) => '$n 0 R').join(' ');
  objects.add(
    '2 0 obj\n<< /Type /Pages /Kids [$kids] /Count ${pages.length} >>\nendobj\n',
  );
  objects.add(
    '3 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>\nendobj\n',
  );

  for (var i = 0; i < pages.length; i++) {
    final pageObjNum = pageObjectNumbers[i];
    final contentObjNum = pageObjNum + 1;
    final lines = pages[i];
    final streamBuffer = StringBuffer('BT\n/F1 18 Tf\n72 720 Td\n');
    for (var lineIndex = 0; lineIndex < lines.length; lineIndex++) {
      final escaped = lines[lineIndex]
          .replaceAll(r'\', r'\\')
          .replaceAll('(', r'\(')
          .replaceAll(')', r'\)');
      if (lineIndex > 0) {
        streamBuffer.write('0 -28 Td\n');
      }
      streamBuffer.write('($escaped) Tj\n');
    }
    streamBuffer.write('ET\n');
    final stream = streamBuffer.toString();

    objects.add(
      '$pageObjNum 0 obj\n'
      '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] '
      '/Resources << /Font << /F1 3 0 R >> >> /Contents $contentObjNum 0 R >>\n'
      'endobj\n',
    );
    objects.add(
      '$contentObjNum 0 obj\n'
      '<< /Length ${latin1.encode(stream).length} >>\n'
      'stream\n$stream'
      'endstream\n'
      'endobj\n',
    );
  }

  final pdf = StringBuffer('%PDF-1.4\n');
  final offsets = <int>[0];
  for (final obj in objects) {
    offsets.add(pdf.length);
    pdf.write(obj);
  }

  final xrefOffset = pdf.length;
  pdf.writeln('xref');
  pdf.writeln('0 ${objects.length + 1}');
  pdf.writeln('0000000000 65535 f ');
  for (var i = 1; i < offsets.length; i++) {
    pdf.writeln('${offsets[i].toString().padLeft(10, '0')} 00000 n ');
  }
  pdf.writeln('trailer');
  pdf.writeln('<< /Size ${objects.length + 1} /Root 1 0 R >>');
  pdf.writeln('startxref');
  pdf.writeln('$xrefOffset');
  pdf.write('%%EOF');

  return Uint8List.fromList(latin1.encode(pdf.toString()));
}
