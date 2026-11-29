import 'package:apple_vision_nltagger/apple_vision_nltagger.dart';
import 'package:apple_vision_nltagger/src/nltagger_api.g.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakeNlTaggerNativeApi implements AppleVisionNlTaggerHostApiForNativeInterop {
  List<NlTagDto> nextTags = const [];
  String? nextLanguage;
  int tagTextCalls = 0;
  int dominantLanguageCalls = 0;

  String? lastText;
  List<String>? lastSchemes;
  bool? lastOmitWhitespace;
  bool? lastOmitPunctuation;
  bool? lastJoinNames;

  @override
  Future<List<NlTagDto>> tagText(
    String text,
    List<String> schemes,
    bool omitWhitespace,
    bool omitPunctuation,
    bool joinNames,
  ) async {
    tagTextCalls += 1;
    lastText = text;
    lastSchemes = schemes;
    lastOmitWhitespace = omitWhitespace;
    lastOmitPunctuation = omitPunctuation;
    lastJoinNames = joinNames;
    return nextTags;
  }

  @override
  String? dominantLanguage(String text) {
    dominantLanguageCalls += 1;
    lastText = text;
    return nextLanguage;
  }
}

void main() {
  group('AppleVisionNlTagger', () {
    test('tagText forwards options and maps all NlTagScheme values to NlTagResult', () async {
      final fakeApi = _FakeNlTaggerNativeApi()
        ..nextTags = [
          NlTagDto(text: 'Jane Doe', tag: 'PersonalName', scheme: 'nameType', startOffset: 8, endOffset: 16),
          NlTagDto(text: 'prescribed', tag: 'Verb', scheme: 'lexicalClass', startOffset: 17, endOffset: 27),
          NlTagDto(text: 'prescribed', tag: 'prescribe', scheme: 'lemma', startOffset: 17, endOffset: 27),
          NlTagDto(text: 'Boston', tag: 'en', scheme: 'language', startOffset: 43, endOffset: 49),
          NlTagDto(
            text: 'Boston',
            tag: 'PlaceName',
            scheme: 'nameTypeOrLexicalClass',
            startOffset: 43,
            endOffset: 49,
          ),
        ];

      final tagger = AppleVisionNlTagger(api: fakeApi);
      final results = await tagger.tagText(
        '👩🏽‍⚕️ Jane Doe prescribed Lisinopril in Boston.',
        schemes: const [.nameType, .lexicalClass, .lemma, .language, .nameTypeOrLexicalClass],
        omitWhitespace: false,
        omitPunctuation: false,
        joinNames: true,
      );

      expect(fakeApi.tagTextCalls, 1);
      expect(fakeApi.lastSchemes, ['nameType', 'lexicalClass', 'lemma', 'language', 'nameTypeOrLexicalClass']);
      expect(fakeApi.lastOmitWhitespace, isFalse);
      expect(fakeApi.lastOmitPunctuation, isFalse);
      expect(fakeApi.lastJoinNames, isTrue);

      expect(results, [
        const NlTagResult(
          text: 'Jane Doe',
          tag: 'PersonalName',
          scheme: .nameType,
          startOffset: 8,
          endOffset: 16,
        ),
        const NlTagResult(
          text: 'prescribed',
          tag: 'Verb',
          scheme: .lexicalClass,
          startOffset: 17,
          endOffset: 27,
        ),
        const NlTagResult(
          text: 'prescribed',
          tag: 'prescribe',
          scheme: .lemma,
          startOffset: 17,
          endOffset: 27,
        ),
        const NlTagResult(
          text: 'Boston',
          tag: 'en',
          scheme: .language,
          startOffset: 43,
          endOffset: 49,
        ),
        const NlTagResult(
          text: 'Boston',
          tag: 'PlaceName',
          scheme: .nameTypeOrLexicalClass,
          startOffset: 43,
          endOffset: 49,
        ),
      ]);
    });

    test('tagText uses sensible default options', () async {
      final fakeApi = _FakeNlTaggerNativeApi();
      final tagger = AppleVisionNlTagger(api: fakeApi);

      final results = await tagger.tagText('Hemoglobin A1c');

      expect(results, isEmpty);
      expect(fakeApi.lastSchemes, ['nameTypeOrLexicalClass']);
      expect(fakeApi.lastOmitWhitespace, isTrue);
      expect(fakeApi.lastOmitPunctuation, isTrue);
      expect(fakeApi.lastJoinNames, isTrue);
    });

    test('tagText short-circuits without FFI call when text or schemes is empty', () async {
      final fakeApi = _FakeNlTaggerNativeApi();
      final tagger = AppleVisionNlTagger(api: fakeApi);

      expect(await tagger.tagText(''), isEmpty);
      expect(await tagger.tagText('Some text', schemes: const []), isEmpty);
      expect(fakeApi.tagTextCalls, 0);
    });

    test('tagText throws StateError if host returns unknown scheme', () async {
      final fakeApi = _FakeNlTaggerNativeApi()
        ..nextTags = [
          NlTagDto(text: 'foo', tag: 'Bar', scheme: 'unknownScheme', startOffset: 0, endOffset: 3),
        ];
      final tagger = AppleVisionNlTagger(api: fakeApi);

      expect(() => tagger.tagText('foo'), throwsStateError);
    });

    test('dominantLanguage calls synchronous host API and skips blank input', () {
      final fakeApi = _FakeNlTaggerNativeApi()..nextLanguage = 'en';
      final tagger = AppleVisionNlTagger(api: fakeApi);

      expect(tagger.dominantLanguage('   \n\t '), isNull);
      expect(fakeApi.dominantLanguageCalls, 0);

      expect(tagger.dominantLanguage('Patient reports mild headache.'), 'en');
      expect(fakeApi.dominantLanguageCalls, 1);
      expect(fakeApi.lastText, 'Patient reports mild headache.');
    });

    test('is lazy until first call and does not touch FFI on construction', () {
      final tagger = AppleVisionNlTagger();
      expect(tagger, isA<AppleVisionNlTagger>());
    });
  });
}
