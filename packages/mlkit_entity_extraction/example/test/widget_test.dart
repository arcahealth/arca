import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mlkit_entity_extraction/mlkit_entity_extraction.dart';
import 'package:mlkit_entity_extraction/src/entity_extraction_api.g.dart';

import 'package:mlkit_entity_extraction_example/main.dart';

final class _FakeEntityExtractionApi implements MlkitEntityExtractionHostApiForNativeInterop {
  final Set<String> downloadedModels = {};
  bool? lastRequireWifi;
  String? lastExtractLanguage;

  @override
  Future<bool> isModelDownloaded(String languageTag) async => downloadedModels.contains(languageTag);

  @override
  Future<void> downloadModel(String languageTag, bool requireWifi) async {
    lastRequireWifi = requireWifi;
    downloadedModels.add(languageTag);
  }

  @override
  Future<void> deleteModel(String languageTag) async {
    downloadedModels.remove(languageTag);
  }

  @override
  Future<List<ExtractedEntity>> extractEntities(String text, String languageTag) async {
    lastExtractLanguage = languageTag;
    return [
      ExtractedEntity(
        text: '+1-555-0100',
        type: .phone,
        startOffset: 79,
        endOffset: 90,
      ),
      ExtractedEntity(
        text: 'tomorrow at 10:00 AM',
        type: .dateTime,
        startOffset: 52,
        endOffset: 72,
        timestampMillis: 1_700_000_000_000,
      ),
    ];
  }
}

void main() {
  testWidgets('checks model, downloads if needed, and displays extracted entities', (tester) async {
    final fakeApi = _FakeEntityExtractionApi();
    final extractor = MlkitEntityExtractor(
      hostApi: MlkitEntityExtractionHostApi(nativeInteropApi: fakeApi),
    );

    await tester.pumpWidget(EntityExtractionExampleApp(extractor: extractor));
    await tester.pumpAndSettle();

    expect(find.text('Model "en": Not downloaded'), findsOneWidget);

    await tester.tap(find.text('Extract Entities'));
    await tester.pumpAndSettle();

    expect(fakeApi.lastRequireWifi, isFalse);
    expect(fakeApi.lastExtractLanguage, 'en');
    expect(find.text('Model "en": Downloaded'), findsOneWidget);
    expect(find.text('Matches: 2'), findsOneWidget);

    final listScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('+1-555-0100'), 200, scrollable: listScrollable);
    expect(find.text('+1-555-0100'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('tomorrow at 10:00 AM'), 200, scrollable: listScrollable);
    expect(find.text('tomorrow at 10:00 AM'), findsOneWidget);
    expect(find.textContaining('1700000000000 ms'), findsOneWidget);
  });
}
