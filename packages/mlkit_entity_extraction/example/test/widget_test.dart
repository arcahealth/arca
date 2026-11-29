import 'package:flutter_test/flutter_test.dart';
import 'package:mlkit_entity_extraction_example/main.dart';

void main() {
  testWidgets('renders entity extraction example screen', (tester) async {
    await tester.pumpWidget(const EntityExtractionExampleApp());
    expect(find.text('ML Kit Entity Extraction'), findsOneWidget);
    expect(find.text('Extract Entities'), findsOneWidget);
  });
}
