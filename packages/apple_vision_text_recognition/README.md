# apple_vision_text_recognition

iOS-only Flutter plugin for on-device text recognition using Apple Vision (`VNRecognizeTextRequest`), `PDFKit`, and `CoreVideo`/`CoreGraphics` over Pigeon Native Interop (Swift FFI, SwiftPM, iOS 15.0+).

## Features

- `recognizeFromFile`: OCR from local image file paths.
- `recognizeFromBytes`: OCR from encoded image bytes.
- `recognizeFromPdfFile` / `recognizeFromPdfBytes`: Per-page PDF rendering via `PDFKit` and OCR via `Vision`.
- `recognizeFromCameraFrame`: OCR from raw `bgra8888`, `nv12`, and `yuv420` camera frames via `CVPixelBuffer`.

## Setup

- **iOS deployment target:** `15.0` or higher (Swift Package Manager).
- If your app captures photos or picks images from the photo library (as in `example/`), add `NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription` to `ios/Runner/Info.plist`.

## Usage

```dart
final ocr = AppleVisionTextRecognition();
final result = await ocr.recognizeFromBytes(
  pngBytes,
  recognitionLevel: .accurate,
  usesLanguageCorrection: true,
);
```

## Example App

Run `cd example && flutter run` on an iOS device or simulator to test Photo Library, Camera, PDF/Image file picking, built-in PNG/PDF/camera-frame generators, recognition options, and bounding-box overlays.

## Verification

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos --fatal-warnings
flutter test
cd example && flutter build ios --no-codesign
```
