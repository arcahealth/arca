# apple_vision_nsdatadetector

iOS-only Flutter plugin wrapping Apple Foundation `NSDataDetector` via Pigeon Native Interop (Swift FFI) and Swift Package Manager.

## Features

Detects structured entities in text completely on-device using `Foundation.NSDataDetector`:
- Dates (`date`, formatted as ISO 8601)
- Street addresses (`address`)
- Links / URLs (`link`)
- Phone numbers (`phoneNumber`)
- Transit information (`transitInformation`)

## Usage

```dart
final detector = AppleVisionNsDataDetector();
final matches = await detector.detectMatches(
  'Call +1-555-0100 on 2026-12-01 or visit https://example.com',
);
```

## Verification

```bash
dart run pigeon --input pigeons/nsdatadetector_api.dart
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos --fatal-warnings
flutter test
cd example && flutter build ios --no-codesign
```
