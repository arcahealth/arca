# native_pdf_renderer

Offline-first Flutter plugin for rendering PDF pages using **native OS APIs** via **Pigeon Native Interop** (`Swift FFI` + SwiftPM on iOS, `Kotlin JNI` on Android).

- **iOS:** Apple `PDFKit` (`PDFDocument` / `PDFPage` -> PNG)
- **Android:** `android.graphics.pdf.PdfRenderer` (`Bitmap` -> PNG)
- **Zero `MethodChannel`**, **zero pure-Dart PDF parser**, **zero bundled C++ PDF library**.

## Usage

```dart
final renderer = NativePdfRenderer();
final document = await renderer.openFile(pdfPath); // or renderer.openBytes(bytes)
try {
  for (var i = 0; i < document.pageCount; i++) {
    final page = await document.renderPage(i, renderScale: 2.0);
    // Display with Image.memory(page.bytes) or pass to OCR / overlay sizing
    // using page.width and page.height.
  }
} finally {
  await document.close();
}
```
