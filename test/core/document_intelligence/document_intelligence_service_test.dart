import 'package:apple_vision_nltagger/apple_vision_nltagger.dart';
import 'package:apple_vision_nltagger/src/nltagger_api.g.dart';
import 'package:apple_vision_nsdatadetector/apple_vision_nsdatadetector.dart';
import 'package:apple_vision_nsdatadetector/src/nsdatadetector_api.g.dart';
import 'package:apple_vision_text_recognition/apple_vision_text_recognition.dart';
import 'package:apple_vision_text_recognition/src/text_recognition_api.g.dart';
import 'package:arca/core/document_intelligence/document_intelligence.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mlkit_entity_extraction/mlkit_entity_extraction.dart';
import 'package:mlkit_entity_extraction/src/entity_extraction_api.g.dart';
import 'package:mlkit_text_recognition/mlkit_text_recognition.dart';
import 'package:mlkit_text_recognition/src/text_recognition_api.g.dart';

final class _FakeVisionOcrApi implements AppleVisionTextRecognitionHostApiForNativeInterop {
  _FakeVisionOcrApi(this.text);

  final String text;

  OcrResult _result() => OcrResult(fullText: text, blocks: const []);

  @override
  Future<OcrResult> recognizeFromFile(
    String filePath,
    List<String> languages,
    bool accurate,
    bool usesLanguageCorrection,
  ) async => _result();

  @override
  Future<OcrResult> recognizeFromBytes(
    Uint8List bytes,
    List<String> languages,
    bool accurate,
    bool usesLanguageCorrection,
  ) async => _result();

  @override
  Future<OcrResult> recognizeFromCameraFrame(
    Uint8List bytes,
    int width,
    int height,
    int bytesPerRow,
    int pixelFormat,
    int orientation,
    List<String> languages,
    bool accurate,
    bool usesLanguageCorrection,
  ) async => _result();
}

final class _FakeNlTaggerApi implements AppleVisionNlTaggerHostApiForNativeInterop {
  _FakeNlTaggerApi(this.tags);

  final List<NlTagDto> tags;

  @override
  Future<List<NlTagDto>> tagText(
    String text,
    List<String> schemes,
    bool omitWhitespace,
    bool omitPunctuation,
    bool joinNames,
  ) async => tags;

  @override
  String? dominantLanguage(String text) => 'en';
}

final class _FakeDataDetectorApi implements AppleVisionNsDataDetectorHostApiForNativeInterop {
  _FakeDataDetectorApi(this.matches);

  final List<NsDataDetectorMatch> matches;

  @override
  Future<List<NsDataDetectorMatch>> detectMatches(String text, List<String> checkingTypes) async => matches;
}

final class _FakeMlkitOcrApi implements MlkitTextRecognitionHostApiForNativeInterop {
  _FakeMlkitOcrApi(this.text);

  final String text;

  WireMlkitOcrResult _result() => WireMlkitOcrResult(fullText: text, blocks: const []);

  @override
  Future<WireMlkitOcrResult> recognizeFromFile(String filePath) async => _result();

  @override
  Future<WireMlkitOcrResult> recognizeFromBytes(Uint8List imageBytes) async => _result();

  @override
  Future<WireMlkitOcrResult> recognizeFromCameraFrame(
    Uint8List bytes,
    int width,
    int height,
    int rotationDegrees,
    int imageFormatCode,
  ) async => _result();
}

final class _FakeMlkitEntityApi implements MlkitEntityExtractionHostApiForNativeInterop {
  _FakeMlkitEntityApi({required this.downloaded, this.entities = const []});

  final bool downloaded;
  final List<ExtractedEntity> entities;
  int extractCalls = 0;

  @override
  Future<bool> isModelDownloaded(String languageTag) async => downloaded;

  @override
  Future<void> downloadModel(String languageTag, bool requireWifi) async {}

  @override
  Future<void> deleteModel(String languageTag) async {}

  @override
  Future<List<ExtractedEntity>> extractEntities(String text, String languageTag) async {
    extractCalls += 1;
    return entities;
  }
}

final class _StubDocumentService implements DocumentIntelligenceService {
  _StubDocumentService(this.label);

  final String label;

  @override
  Future<ExtractedProfileData> extractFromFile(String filePath, {bool isPdf = false}) async =>
      ExtractedProfileData(name: label);

  @override
  Future<ExtractedProfileData> extractFromBytes(Uint8List bytes, {bool isPdf = false}) async =>
      ExtractedProfileData(name: label);

  @override
  Future<ExtractedProfileData> extractFromText(String rawText) async => ExtractedProfileData(name: label);
}

void main() {
  group('ClinicalProfileTextParser', () {
    test('parses labeled clinical fields', () {
      const sample = '''
Patient Name: Alex Morgan
Date of Birth: 1988-04-12
Medication: Amoxicillin 500mg
Known Allergy: Penicillin
''';

      final profile = ClinicalProfileTextParser.parse(sample);

      expect(profile.name, 'Alex Morgan');
      expect(profile.dob, '1988-04-12');
      expect(profile.medication, 'Amoxicillin 500mg');
      expect(profile.allergy, 'Penicillin');
      expect(profile.hasAnyField, isTrue);
    });

    test('falls back to regex date and provided fallbacks when labels are missing', () {
      final profile = ClinicalProfileTextParser.parse(
        'Visit on 1990-05-20',
        fallbackName: 'Jane Doe',
      );

      expect(profile.name, 'Jane Doe');
      expect(profile.dob, '1990-05-20');
    });

    test('parses multi-line label/value pairs and space-separated labels', () {
      const sample = '''
Patient Name
Alex Morgan
Date of Birth
04/12/1988
Medications
Lisinopril 10mg daily
Allergies
Penicillin
''';

      final profile = ClinicalProfileTextParser.parse(sample);

      expect(profile.name, 'Alex Morgan');
      expect(profile.dob, '04/12/1988');
      expect(profile.medication, 'Lisinopril 10mg daily');
      expect(profile.allergy, 'Penicillin');
    });

    test('parses free-form allergy phrases and month-name dates', () {
      final allergic = ClinicalProfileTextParser.parse(
        'Patient is allergic to Sulfa drugs. Born April 12, 1988.',
      );
      expect(allergic.allergy, 'Sulfa drugs');
      expect(allergic.dob, 'April 12, 1988');

      final nkda = ClinicalProfileTextParser.parse('Assessment: NKDA.');
      expect(nkda.allergy, 'No known allergies');
    });
  });

  group('AppleVisionDocumentIntelligenceService', () {
    test('extracts OCR text from image and uses NLTagger + NSDataDetector fallbacks', () async {
      final service = AppleVisionDocumentIntelligenceService(
        textRecognition: AppleVisionTextRecognition(
          api: AppleVisionTextRecognitionHostApi(
            nativeInteropApi: _FakeVisionOcrApi(
              'Jane Doe was seen on May 14, 1991\nMedication: Lisinopril 10mg\nAllergy: Sulfa',
            ),
          ),
        ),
        nlTagger: AppleVisionNlTagger(
          api: _FakeNlTaggerApi([
            NlTagDto(
              text: 'Jane Doe',
              tag: 'PersonalName',
              scheme: 'nameType',
              startOffset: 0,
              endOffset: 8,
            ),
          ]),
        ),
        dataDetector: AppleVisionNsDataDetector(
          api: AppleVisionNsDataDetectorHostApi(
            nativeInteropApi: _FakeDataDetectorApi([
              NsDataDetectorMatch(
                text: 'May 14, 1991',
                type: 'date',
                startOffset: 21,
                endOffset: 33,
                isoDate: '1991-05-14T00:00:00Z',
              ),
            ]),
          ),
        ),
      );

      final profile = await service.extractFromFile('/tmp/record.png');

      expect(profile.name, 'Jane Doe');
      expect(profile.dob, '1991-05-14');
      expect(profile.medication, 'Lisinopril 10mg');
      expect(profile.allergy, 'Sulfa');
    });

    test('supports encoded image bytes extraction', () async {
      final service = AppleVisionDocumentIntelligenceService(
        textRecognition: AppleVisionTextRecognition(
          api: AppleVisionTextRecognitionHostApi(
            nativeInteropApi: _FakeVisionOcrApi('Name: Sam Rivera\nDOB: 1985-01-09'),
          ),
        ),
        nlTagger: AppleVisionNlTagger(api: _FakeNlTaggerApi(const [])),
        dataDetector: AppleVisionNsDataDetector(
          api: AppleVisionNsDataDetectorHostApi(nativeInteropApi: _FakeDataDetectorApi(const [])),
        ),
      );

      final profile = await service.extractFromBytes(Uint8List.fromList([1, 2, 3]));

      expect(profile.name, 'Sam Rivera');
      expect(profile.dob, '1985-01-09');
    });
  });

  group('MlkitDocumentIntelligenceService', () {
    test('uses ML Kit Entity Extraction when local model is downloaded', () async {
      final entityApi = _FakeMlkitEntityApi(
        downloaded: true,
        entities: [
          ExtractedEntity(
            text: '1992-07-04',
            type: .dateTime,
            startOffset: 10,
            endOffset: 20,
            timestampMillis: DateTime.utc(1992, 7, 4).millisecondsSinceEpoch,
          ),
        ],
      );

      final service = MlkitDocumentIntelligenceService(
        textRecognizer: MlkitTextRecognizer(
          hostApi: MlkitTextRecognitionHostApi(
            nativeInteropApi: _FakeMlkitOcrApi('Patient: Jordan Lee\nRx: Metformin 500mg'),
          ),
        ),
        entityExtractor: MlkitEntityExtractor(
          hostApi: MlkitEntityExtractionHostApi(nativeInteropApi: entityApi),
        ),
      );

      final profile = await service.extractFromFile('/tmp/rx.jpg');

      expect(entityApi.extractCalls, 1);
      expect(profile.name, 'Jordan Lee');
      expect(profile.dob, '1992-07-04');
      expect(profile.medication, 'Metformin 500mg');
    });

    test('skips entity extraction model call when model is not downloaded offline', () async {
      final entityApi = _FakeMlkitEntityApi(downloaded: false);

      final service = MlkitDocumentIntelligenceService(
        textRecognizer: MlkitTextRecognizer(
          hostApi: MlkitTextRecognitionHostApi(
            nativeInteropApi: _FakeMlkitOcrApi('Name: Taylor Kim\nDOB: 1980-11-30'),
          ),
        ),
        entityExtractor: MlkitEntityExtractor(
          hostApi: MlkitEntityExtractionHostApi(nativeInteropApi: entityApi),
        ),
      );

      final profile = await service.extractFromBytes(Uint8List.fromList([4, 5, 6]));

      expect(entityApi.extractCalls, 0);
      expect(profile.name, 'Taylor Kim');
      expect(profile.dob, '1980-11-30');
    });
  });

  group('PlatformDocumentIntelligenceService', () {
    test('dispatches to iOS and Android delegates by TargetPlatform', () async {
      final ios = PlatformDocumentIntelligenceService(
        targetPlatform: TargetPlatform.iOS,
        iosService: _StubDocumentService('ios'),
        androidService: _StubDocumentService('android'),
      );
      final android = PlatformDocumentIntelligenceService(
        targetPlatform: TargetPlatform.android,
        iosService: _StubDocumentService('ios'),
        androidService: _StubDocumentService('android'),
      );

      expect((await ios.extractFromText('x')).name, 'ios');
      expect((await android.extractFromText('x')).name, 'android');
    });

    test('unsupported platform parses raw text and rejects binary OCR', () async {
      final desktop = PlatformDocumentIntelligenceService(
        targetPlatform: TargetPlatform.macOS,
      );

      final parsed = await desktop.extractFromText('Name: Alex Morgan');
      expect(parsed.name, 'Alex Morgan');
      expect(
        () => desktop.extractFromFile('/tmp/doc.png'),
        throwsUnsupportedError,
      );
    });
  });
}
