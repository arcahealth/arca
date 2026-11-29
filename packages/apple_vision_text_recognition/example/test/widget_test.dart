import 'package:apple_vision_text_recognition_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Renders example title', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Apple Vision OCR Plugin Example'), findsOneWidget);
  });
}
