# apple_vision_text_recognition

iOS-only Flutter plugin for on-device text recognition using Apple Vision (`VNRecognizeTextRequest`), `PDFKit`, and `CoreVideo`/`CoreGraphics` over Pigeon Native Interop (Swift FFI, SwiftPM, iOS 15.0+).

## Features

- `recognizeFromFile`: OCR from local image file paths.
- `recognizeFromBytes`: OCR from encoded image bytes.
- `recognizeFromPdfFile` / `recognizeFromPdfBytes`: Per-page PDF rendering via `PDFKit` and OCR via `Vision`.
- `recognizeFromCameraFrame`: OCR from raw `bgra8888`, `nv12`, and `yuv420` camera frames via `CVPixelBuffer`.

## Verification

```bash
cd example && flutter build ios --no-codesign
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos --fatal-warnings
flutter test
```
