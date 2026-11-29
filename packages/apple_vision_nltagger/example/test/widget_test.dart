import 'package:apple_vision_nltagger_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders initial status', (tester) async {
    await tester.pumpWidget(const ExampleApp());
    expect(find.text('Ready'), findsOneWidget);
  });
}
