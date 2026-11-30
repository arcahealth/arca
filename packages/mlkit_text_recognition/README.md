# mlkit_text_recognition

Android-only Flutter plugin for offline Google ML Kit Text Recognition using Pigeon Native Interop (JNI).

## Features

- `recognizeFromFile`: OCR from local image file paths.
- `recognizeFromBytes`: OCR from encoded image bytes (PNG, JPEG, WebP).
- `recognizeFromPdfFile` / `recognizeFromPdfBytes`: Per-page PDF rasterization via `android.graphics.pdf.PdfRenderer` and offline OCR via ML Kit.
- `recognizeFromCameraFrame`: OCR from raw `nv21`, `yv12`, and `yuv420888` camera frames (`yuv420888` planar buffers are converted to `nv21` on the Android side).

## Setup

- **Android `minSdk`:** `24` or higher (`compileSdk` 36).
- **Release builds (R8):** Consumer ProGuard rules are bundled automatically via `android/consumer-rules.pro` to preserve Firebase/ML Kit `ComponentRegistrar` constructors under R8 full mode.
- Uses the bundled Latin script model (`com.google.mlkit:text-recognition:16.0.1`), so no network model download is required.

## Usage

```dart
final recognizer = MlkitTextRecognizer();
final result = await recognizer.recognizeFromBytes(pngBytes);
```

## Example App

Run `cd example && flutter run` (debug or `--release`) on an Android device to test Photo Library, Camera, PDF/Image file picking, built-in PNG/PDF/camera-frame generators, and scaled block/line bounding-box overlays.

## Verification

```bash
dart format --output=none --set-exit-if-changed lib test example/lib example/test example/integration_test
flutter analyze --fatal-infos --fatal-warnings
flutter test
cd example && flutter build apk --release
```
