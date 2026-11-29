import 'package:flutter_test/flutter_test.dart';
import 'package:mlkit_text_recognition_example/main.dart';

void main() {
  testWidgets('renders offline recognizer ready banner', (WidgetTester tester) async {
    await tester.pumpWidget(const MlkitTextRecognitionExampleApp());

    expect(find.text('ML Kit Text Recognition'), findsOneWidget);
    expect(find.textContaining('Offline recognizer ready'), findsOneWidget);
  });
}
