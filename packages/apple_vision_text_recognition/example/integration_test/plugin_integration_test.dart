import 'package:apple_vision_text_recognition/apple_vision_text_recognition.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Core models are exported', (WidgetTester tester) async {
    const level = VisionRecognitionLevel.accurate;
    expect(level, VisionRecognitionLevel.accurate);
  });
}
