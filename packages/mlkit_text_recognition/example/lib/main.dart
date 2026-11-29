import 'package:material_ui/material_ui.dart';
import 'package:mlkit_text_recognition/mlkit_text_recognition.dart';

void main() {
  runApp(const MlkitTextRecognitionExampleApp());
}

/// Minimal Android-only example app demonstrating [MlkitTextRecognizer].
class MlkitTextRecognitionExampleApp extends StatelessWidget {
  const MlkitTextRecognitionExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    final recognizer = MlkitTextRecognizer();
    return MaterialApp(
      title: 'ML Kit Text Recognition Example',
      home: Scaffold(
        appBar: AppBar(title: const Text('ML Kit Text Recognition')),
        body: Center(
          child: Text('Offline recognizer ready (suffix: "${recognizer.messageChannelSuffix}")'),
        ),
      ),
    );
  }
}
