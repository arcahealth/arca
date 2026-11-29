import 'dart:typed_data';

import 'package:apple_vision_text_recognition/apple_vision_text_recognition.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppleVisionTextRecognition _ocr = AppleVisionTextRecognition();
  String _status = 'Apple Vision OCR Plugin Example';

  Future<void> _probeEmptyBytes() async {
    try {
      await _ocr.recognizeFromBytes(Uint8List(0));
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _status = 'Handled error: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Apple Vision Text Recognition')),
        body: Center(
          child: Column(
            mainAxisSize: .min,
            children: [
              Text(_status),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _probeEmptyBytes,
                child: const Text('Probe Vision OCR'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
