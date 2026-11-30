import 'package:flutter_test/flutter_test.dart';
import 'package:mlkit_entity_extraction/mlkit_entity_extraction.dart';
import 'package:mlkit_entity_extraction/src/entity_extraction_api.g.dart';

final class _FakeNativeInteropApi implements MlkitEntityExtractionHostApiForNativeInterop {
  final Set<String> downloadedLanguages = {};
  final List<({String languageTag, bool requireWifi})> downloadCalls = [];
  final List<String> deleteCalls = [];
  final List<({String text, String languageTag})> extractCalls = [];
  List<ExtractedEntity> stubbedEntities = const [];

  @override
  Future<bool> isModelDownloaded(String languageTag) async => downloadedLanguages.contains(languageTag);

  @override
  Future<void> downloadModel(String languageTag, bool requireWifi) async {
    downloadCalls.add((languageTag: languageTag, requireWifi: requireWifi));
    downloadedLanguages.add(languageTag);
  }

  @override
  Future<void> deleteModel(String languageTag) async {
    deleteCalls.add(languageTag);
    downloadedLanguages.remove(languageTag);
  }

  @override
  Future<List<ExtractedEntity>> extractEntities(String text, String languageTag) async {
    extractCalls.add((text: text, languageTag: languageTag));
    return stubbedEntities;
  }
}

void main() {
  late _FakeNativeInteropApi fakeNative;
  late MlkitEntityExtractor extractor;

  setUp(() {
    fakeNative = _FakeNativeInteropApi();
    extractor = MlkitEntityExtractor(
      languageTag: 'en',
      hostApi: MlkitEntityExtractionHostApi(nativeInteropApi: fakeNative),
    );
  });

  group('MlkitEntityExtractor', () {
    test('constructs lazily without triggering native interop lookup', () {
      expect(() => MlkitEntityExtractor(languageTag: 'de'), returnsNormally);
    });

    test('manages model lifecycle with default and overridden language tags', () async {
      expect(await extractor.isModelDownloaded(), isFalse);

      await extractor.downloadModel(requireWifi: false);
      expect(fakeNative.downloadCalls, [(languageTag: 'en', requireWifi: false)]);
      expect(await extractor.isModelDownloaded(), isTrue);

      await extractor.downloadModel(languageTag: 'de');
      expect(fakeNative.downloadCalls.last, (languageTag: 'de', requireWifi: true));
      expect(await extractor.isModelDownloaded(languageTag: 'de'), isTrue);

      await extractor.deleteModel(languageTag: 'de');
      expect(fakeNative.deleteCalls, ['de']);
      expect(await extractor.isModelDownloaded(languageTag: 'de'), isFalse);
      expect(await extractor.isModelDownloaded(), isTrue);
    });

    test('returns empty list immediately for empty text without calling native API', () async {
      fakeNative.stubbedEntities = [
        ExtractedEntity(
          text: 'ignored',
          type: .email,
          startOffset: 0,
          endOffset: 7,
        ),
      ];

      final result = await extractor.extractEntities('');
      expect(result, isEmpty);
      expect(fakeNative.extractCalls, isEmpty);
    });

    test('maps every ExtractedEntityType and optional fields to MlkitEntityMatch', () async {
      fakeNative.stubbedEntities = [
        ExtractedEntity(text: '1600 Amphitheatre Pkwy', type: .address, startOffset: 0, endOffset: 22),
        ExtractedEntity(
          text: 'tomorrow at 9am',
          type: .dateTime,
          startOffset: 23,
          endOffset: 38,
          timestampMillis: 1_700_000_000_000,
        ),
        ExtractedEntity(text: 'a@b.com', type: .email, startOffset: 39, endOffset: 46),
        ExtractedEntity(
          text: 'UA 123',
          type: .flightNumber,
          startOffset: 47,
          endOffset: 53,
          rawValue: 'UA123',
        ),
        ExtractedEntity(
          text: 'DE89 3704 0044 0532 0130 00',
          type: .iban,
          startOffset: 54,
          endOffset: 81,
          rawValue: 'DE89370400440532013000',
        ),
        ExtractedEntity(
          text: '978-3-16-148410-0',
          type: .isbn,
          startOffset: 82,
          endOffset: 99,
          rawValue: '9783161484100',
        ),
        ExtractedEntity(
          text: r'$42.50',
          type: .money,
          startOffset: 100,
          endOffset: 106,
          rawValue: 'USD 42.50',
        ),
        ExtractedEntity(
          text: '4111-1111-1111-1111',
          type: .paymentCard,
          startOffset: 107,
          endOffset: 126,
          rawValue: '4111111111111111',
        ),
        ExtractedEntity(text: '+1-555-0100', type: .phone, startOffset: 127, endOffset: 138),
        ExtractedEntity(
          text: '1Z999AA10123456784',
          type: .trackingNumber,
          startOffset: 139,
          endOffset: 157,
          rawValue: '1Z999AA10123456784',
        ),
        ExtractedEntity(text: 'https://arca.health', type: .url, startOffset: 158, endOffset: 177),
        ExtractedEntity(text: 'misc', type: .unknown, startOffset: 178, endOffset: 182),
      ];

      final matches = await extractor.extractEntities('sample text', languageTag: 'en-US');

      expect(fakeNative.extractCalls, [(text: 'sample text', languageTag: 'en-US')]);
      expect(matches, const <MlkitEntityMatch>[
        MlkitEntityMatch(text: '1600 Amphitheatre Pkwy', type: .address, startOffset: 0, endOffset: 22),
        MlkitEntityMatch(
          text: 'tomorrow at 9am',
          type: .dateTime,
          startOffset: 23,
          endOffset: 38,
          timestampMillis: 1_700_000_000_000,
        ),
        MlkitEntityMatch(text: 'a@b.com', type: .email, startOffset: 39, endOffset: 46),
        MlkitEntityMatch(text: 'UA 123', type: .flightNumber, startOffset: 47, endOffset: 53, rawValue: 'UA123'),
        MlkitEntityMatch(
          text: 'DE89 3704 0044 0532 0130 00',
          type: .iban,
          startOffset: 54,
          endOffset: 81,
          rawValue: 'DE89370400440532013000',
        ),
        MlkitEntityMatch(
          text: '978-3-16-148410-0',
          type: .isbn,
          startOffset: 82,
          endOffset: 99,
          rawValue: '9783161484100',
        ),
        MlkitEntityMatch(text: r'$42.50', type: .money, startOffset: 100, endOffset: 106, rawValue: 'USD 42.50'),
        MlkitEntityMatch(
          text: '4111-1111-1111-1111',
          type: .paymentCard,
          startOffset: 107,
          endOffset: 126,
          rawValue: '4111111111111111',
        ),
        MlkitEntityMatch(text: '+1-555-0100', type: .phone, startOffset: 127, endOffset: 138),
        MlkitEntityMatch(
          text: '1Z999AA10123456784',
          type: .trackingNumber,
          startOffset: 139,
          endOffset: 157,
          rawValue: '1Z999AA10123456784',
        ),
        MlkitEntityMatch(text: 'https://arca.health', type: .url, startOffset: 158, endOffset: 177),
        MlkitEntityMatch(text: 'misc', type: .unknown, startOffset: 178, endOffset: 182),
      ]);
    });
  });
}
