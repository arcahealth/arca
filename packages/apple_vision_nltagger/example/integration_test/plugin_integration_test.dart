import 'package:apple_vision_nltagger/apple_vision_nltagger.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('dominantLanguage and tagText return results on iOS', (tester) async {
    final tagger = AppleVisionNlTagger();
    expect(tagger.dominantLanguage('Dr. Jane Doe visited Boston.'), 'en');
    final tags = await tagger.tagText('Dr. Jane Doe visited Boston.');
    expect(tags, isNotEmpty);
  });
}
