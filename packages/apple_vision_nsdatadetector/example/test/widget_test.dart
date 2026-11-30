import 'package:apple_vision_nsdatadetector/apple_vision_nsdatadetector.dart';
import 'package:apple_vision_nsdatadetector/src/nsdatadetector_api.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:apple_vision_nsdatadetector_example/main.dart';

final class _FakeNativeInteropApi
    implements AppleVisionNsDataDetectorHostApiForNativeInterop {
  List<String>? lastCheckingTypes;

  @override
  Future<List<NsDataDetectorMatch>> detectMatches(
    String text,
    List<String> checkingTypes,
  ) async {
    lastCheckingTypes = checkingTypes;
    return [
      NsDataDetectorMatch(
        text: '+1-408-555-0199',
        type: 'phoneNumber',
        startOffset: 97,
        endOffset: 112,
        phoneNumber: '+1-408-555-0199',
      ),
      NsDataDetectorMatch(
        text: 'https://example.com/portal',
        type: 'link',
        startOffset: 120,
        endOffset: 146,
        url: 'https://example.com/portal',
      ),
    ];
  }
}

void main() {
  testWidgets('detects matches and renders match cards and metadata', (
    tester,
  ) async {
    final fakeApi = _FakeNativeInteropApi();
    final detector = AppleVisionNsDataDetector(
      api: AppleVisionNsDataDetectorHostApi(nativeInteropApi: fakeApi),
    );

    await tester.pumpWidget(ExampleApp(detector: detector));
    await tester.pumpAndSettle();

    expect(find.text('Matches: 2'), findsOneWidget);
    expect(fakeApi.lastCheckingTypes, [
      'date',
      'address',
      'link',
      'phoneNumber',
      'transitInformation',
    ]);

    final listScrollable = find.byType(Scrollable).first;

    await tester.scrollUntilVisible(
      find.text('+1-408-555-0199'),
      200,
      scrollable: listScrollable,
    );
    expect(find.text('+1-408-555-0199'), findsOneWidget);
    expect(find.textContaining('Phone: +1-408-555-0199'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('https://example.com/portal'),
      200,
      scrollable: listScrollable,
    );
    expect(find.text('https://example.com/portal'), findsOneWidget);
    expect(
      find.textContaining('URL: https://example.com/portal'),
      findsOneWidget,
    );
  });
}
