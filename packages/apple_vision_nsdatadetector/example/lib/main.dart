import 'package:apple_vision_nsdatadetector/apple_vision_nsdatadetector.dart';
import 'package:flutter/widgets.dart';

void main() {
  runApp(const ExampleApp());
}

class const ExampleApp({super.key}) extends StatefulWidget {
  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  final _detector = AppleVisionNsDataDetector();
  List<DataDetectorMatch> _matches = const [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _runSample();
  }

  Future<void> _runSample() async {
    try {
      final matches = await _detector.detectMatches(
        'Call +1-555-0100 on 2026-12-01 or visit https://example.com',
      );
      if (!mounted) return;
      setState(() => _matches = matches);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final summary = _error ?? 'Detected ${_matches.length} matches';
    return WidgetsApp(
      color: const Color(0xFFFFFFFF),
      builder: (context, _) => Directionality(
        textDirection: .ltr,
        child: Center(child: Text(summary)),
      ),
    );
  }
}
