# apple_vision_nltagger

iOS-only Flutter plugin wrapping Apple NaturalLanguage (`NLTagger` and `NLLanguageRecognizer`) via Pigeon Native Interop (Swift FFI) and Swift Package Manager (iOS 15.0+).

## Features

- `dominantLanguage`: Synchronously detects the dominant BCP-47 language code using `NLLanguageRecognizer`.
- `tagText`: Tags tokens and named entities across `nameType`, `lexicalClass`, `lemma`, `language`, and `nameTypeOrLexicalClass` with UTF-16 code unit offsets.

## Setup

- **iOS deployment target:** `15.0` or higher (Swift Package Manager).
- Add `apple_vision_nltagger` to `pubspec.yaml`; no extra `Info.plist` keys are required.

## Usage

```dart
final tagger = AppleVisionNlTagger();
final language = tagger.dominantLanguage('Dr. Jane Doe prescribed Lisinopril.');
final tags = await tagger.tagText(
  'Dr. Jane Doe prescribed Lisinopril.',
  schemes: const [.nameTypeOrLexicalClass, .lemma],
);
```

## Example App

Run `cd example && flutter run` on an iOS device or simulator to test presets, custom text, `NlTagScheme` filters, and tagger options (`omitWhitespace`, `omitPunctuation`, `joinNames`).

## Verification

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos --fatal-warnings
flutter test
cd example && flutter build ios --no-codesign
```
