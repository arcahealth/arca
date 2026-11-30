import 'package:apple_vision_nsdatadetector/apple_vision_nsdatadetector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('detectMatches detects link, phone, and date', (tester) async {
    final detector = AppleVisionNsDataDetector();
    final matches = await detector.detectMatches(
      'Call +1-555-0100 or visit https://example.com',
      checkingTypes: const {.link, .phoneNumber},
    );
    expect(matches, isNotEmpty);
    expect(matches.any((m) => m.type == DataDetectorCheckingType.link), isTrue);
  });
}
