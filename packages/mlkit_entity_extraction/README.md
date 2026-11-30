# mlkit_entity_extraction

Android-only Flutter plugin for Google ML Kit Entity Extraction using Pigeon Native Interop (JNI).

## Features

- `isModelDownloaded`: Checks whether the on-device entity extraction model for a BCP-47 language tag is downloaded.
- `downloadModel` / `deleteModel`: Manages on-device language models (with optional `requireWifi`).
- `extractEntities`: Extracts structured entities (`address`, `dateTime`, `email`, `flightNumber`, `iban`, `isbn`, `money`, `paymentCard`, `phone`, `trackingNumber`, `url`) with UTF-16 offsets, `rawValue`, and `timestampMillis`.

## Setup

- **Android `minSdk`:** `24` or higher (`compileSdk` 36).
- **Release builds (R8):** Consumer ProGuard rules are bundled automatically via `android/consumer-rules.pro` to preserve `ComponentRegistrar` constructors, `RoomDatabase` (`WorkDatabase_Impl`) constructors, and ML Kit's internal `Random` wrappers under R8 full mode.
- **Permissions:** Model downloads require network access (`INTERNET` is merged by ML Kit dependencies).

## Usage

```dart
final extractor = MlkitEntityExtractor(languageTag: 'en');
if (!await extractor.isModelDownloaded()) {
  await extractor.downloadModel(requireWifi: false);
}
final matches = await extractor.extractEntities(
  'Appointment tomorrow at 10:00 AM. Call +1-555-0100.',
);
```

## Example App

Run `cd example && flutter run` (debug or `--release`) on an Android device to manage language models, test preset or custom text, and inspect highlighted entities and metadata.

## Verification

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos --fatal-warnings
flutter test
cd example && flutter build apk --release
```
