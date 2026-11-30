import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:native_pdf_renderer/native_pdf_renderer.dart';
import 'package:native_pdf_renderer_example/sample_pdf.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('renders sample PDF page via native OS interop', (tester) async {
    final renderer = NativePdfRenderer();
    final doc = await renderer.openBytes(
      buildSamplePdfBytes([
        ['Integration Test Page 1'],
      ]),
    );
    try {
      expect(doc.pageCount, 1);
      final page = await doc.renderPage(0, renderScale: 1.0);
      expect(page.width, greaterThan(0));
      expect(page.height, greaterThan(0));
      expect(page.bytes, isNotEmpty);
    } finally {
      await doc.close();
    }
  });
}
