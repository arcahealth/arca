import 'package:apple_vision_nsdatadetector_example/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders match summary', (tester) async {
    await tester.pumpWidget(const ExampleApp());
    expect(find.byType(Text), findsOneWidget);
  });
}
