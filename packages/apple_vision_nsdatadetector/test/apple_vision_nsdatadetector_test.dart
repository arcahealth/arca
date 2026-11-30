import 'package:apple_vision_nsdatadetector/apple_vision_nsdatadetector.dart';
import 'package:apple_vision_nsdatadetector/src/nsdatadetector_api.g.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakeNativeInteropApi implements AppleVisionNsDataDetectorHostApiForNativeInterop {
  _FakeNativeInteropApi({this.matchesToReturn = const []});

  final List<NsDataDetectorMatch> matchesToReturn;
  final List<(String text, List<String> checkingTypes)> recordedCalls = [];

  @override
  Future<List<NsDataDetectorMatch>> detectMatches(
    String text,
    List<String> checkingTypes,
  ) async {
    recordedCalls.add((text, checkingTypes));
    return matchesToReturn;
  }
}

void main() {
  group('AppleVisionNsDataDetector', () {
    test('passes all checking types by default and maps every match type', () async {
      final fakeNativeApi = _FakeNativeInteropApi(
        matchesToReturn: [
          NsDataDetectorMatch(
            text: '2026-12-01',
            type: 'date',
            startOffset: 0,
            endOffset: 10,
            isoDate: '2026-12-01T12:00:00Z',
          ),
          NsDataDetectorMatch(
            text: '1 Infinite Loop, Cupertino, CA',
            type: 'address',
            startOffset: 12,
            endOffset: 42,
          ),
          NsDataDetectorMatch(
            text: 'https://example.com',
            type: 'link',
            startOffset: 44,
            endOffset: 63,
            url: 'https://example.com',
          ),
          NsDataDetectorMatch(
            text: '+1-555-0100',
            type: 'phoneNumber',
            startOffset: 65,
            endOffset: 76,
            phoneNumber: '+1-555-0100',
          ),
          NsDataDetectorMatch(
            text: 'UA 123',
            type: 'transitInformation',
            startOffset: 78,
            endOffset: 84,
          ),
        ],
      );
      final detector = AppleVisionNsDataDetector(
        api: AppleVisionNsDataDetectorHostApi(nativeInteropApi: fakeNativeApi),
      );

      final matches = await detector.detectMatches('sample text');

      expect(fakeNativeApi.recordedCalls, hasLength(1));
      expect(fakeNativeApi.recordedCalls.single.$1, 'sample text');
      expect(fakeNativeApi.recordedCalls.single.$2, [
        'date',
        'address',
        'link',
        'phoneNumber',
        'transitInformation',
      ]);

      expect(matches, const [
        DataDetectorMatch(
          text: '2026-12-01',
          type: .date,
          startOffset: 0,
          endOffset: 10,
          isoDate: '2026-12-01T12:00:00Z',
        ),
        DataDetectorMatch(
          text: '1 Infinite Loop, Cupertino, CA',
          type: .address,
          startOffset: 12,
          endOffset: 42,
        ),
        DataDetectorMatch(
          text: 'https://example.com',
          type: .link,
          startOffset: 44,
          endOffset: 63,
          url: 'https://example.com',
        ),
        DataDetectorMatch(
          text: '+1-555-0100',
          type: .phoneNumber,
          startOffset: 65,
          endOffset: 76,
          phoneNumber: '+1-555-0100',
        ),
        DataDetectorMatch(
          text: 'UA 123',
          type: .transitInformation,
          startOffset: 78,
          endOffset: 84,
        ),
      ]);
    });

    test('deduplicates and forwards requested checking types subset', () async {
      final fakeNativeApi = _FakeNativeInteropApi();
      final detector = AppleVisionNsDataDetector(
        api: AppleVisionNsDataDetectorHostApi(nativeInteropApi: fakeNativeApi),
      );

      final matches = await detector.detectMatches(
        'Visit https://arca.health',
        checkingTypes: const [.link, .phoneNumber, .link],
      );

      expect(matches, isEmpty);
      expect(fakeNativeApi.recordedCalls.single.$2, ['link', 'phoneNumber']);
    });

    test('short-circuits on empty text or empty checkingTypes', () async {
      final fakeNativeApi = _FakeNativeInteropApi();
      final detector = AppleVisionNsDataDetector(
        api: AppleVisionNsDataDetectorHostApi(nativeInteropApi: fakeNativeApi),
      );

      expect(await detector.detectMatches(''), isEmpty);
      expect(
        await detector.detectMatches('hello', checkingTypes: const []),
        isEmpty,
      );
      expect(fakeNativeApi.recordedCalls, isEmpty);
    });

    test('throws FormatException on unknown checking type from host', () async {
      final fakeNativeApi = _FakeNativeInteropApi(
        matchesToReturn: [
          NsDataDetectorMatch(
            text: 'foo',
            type: 'unknownType',
            startOffset: 0,
            endOffset: 3,
          ),
        ],
      );
      final detector = AppleVisionNsDataDetector(
        api: AppleVisionNsDataDetectorHostApi(nativeInteropApi: fakeNativeApi),
      );

      await expectLater(
        detector.detectMatches('foo'),
        throwsFormatException,
      );
    });
  });
}
