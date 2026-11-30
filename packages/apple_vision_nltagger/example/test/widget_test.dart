import 'package:apple_vision_nltagger/apple_vision_nltagger.dart';
import 'package:apple_vision_nltagger/src/nltagger_api.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:apple_vision_nltagger_example/main.dart';

final class _FakeNlTaggerHostApi implements AppleVisionNlTaggerHostApiForNativeInterop {
  String? lastText;
  List<String>? lastSchemes;

  @override
  String? dominantLanguage(String text) => text.trim().isEmpty ? null : 'en';

  @override
  Future<List<NlTagDto>> tagText(
    String text,
    List<String> schemes,
    bool omitWhitespace,
    bool omitPunctuation,
    bool joinNames,
  ) async {
    lastText = text;
    lastSchemes = schemes;
    return [
      NlTagDto(
        text: 'Jane Doe',
        tag: 'PersonalName',
        scheme: 'nameTypeOrLexicalClass',
        startOffset: 4,
        endOffset: 12,
      ),
      NlTagDto(
        text: 'prescribed',
        tag: 'prescribe',
        scheme: 'lemma',
        startOffset: 13,
        endOffset: 23,
      ),
    ];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('analyzes text and displays language and tags', (tester) async {
    final fakeApi = _FakeNlTaggerHostApi();
    final tagger = AppleVisionNlTagger(api: fakeApi);

    await tester.pumpWidget(ExampleApp(tagger: tagger));
    await tester.pumpAndSettle();

    expect(find.text('Language: en'), findsOneWidget);
    expect(find.text('Tags: 2'), findsOneWidget);
    expect(fakeApi.lastSchemes, ['lemma', 'nameTypeOrLexicalClass']);

    final listScrollable = find.byType(Scrollable).first;

    await tester.scrollUntilVisible(find.text('Jane Doe'), 200, scrollable: listScrollable);
    expect(find.text('Jane Doe'), findsOneWidget);
    expect(find.text('PersonalName'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('prescribed'), 200, scrollable: listScrollable);
    expect(find.text('prescribed'), findsOneWidget);
    expect(find.text('prescribe'), findsOneWidget);
  });
}
