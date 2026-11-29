import 'package:apple_vision_nltagger/apple_vision_nltagger.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const ExampleApp());
}

class const ExampleApp({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const MaterialApp(
    home: NlTaggerExamplePage(),
  );
}

class NlTaggerExamplePage extends StatefulWidget {
  const NlTaggerExamplePage({super.key});

  @override
  State<NlTaggerExamplePage> createState() => _NlTaggerExamplePageState();
}

class _NlTaggerExamplePageState extends State<NlTaggerExamplePage> {
  final _nlTagger = AppleVisionNlTagger();
  String _summary = 'Ready';

  Future<void> _analyzeSample() async {
    const sample = 'Dr. Jane Doe prescribed Lisinopril 10 mg in Boston.';
    final language = _nlTagger.dominantLanguage(sample);
    final tags = await _nlTagger.tagText(
      sample,
      schemes: const [.nameTypeOrLexicalClass, .lemma],
    );
    if (!mounted) return;
    setState(() {
      _summary = 'Language: ${language ?? 'unknown'}, tags: ${tags.length}';
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Apple Vision NLTagger Example')),
    body: Center(
      child: Column(
        mainAxisSize: .min,
        children: [
          Text(_summary),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _analyzeSample,
            child: const Text('Analyze Sample'),
          ),
        ],
      ),
    ),
  );
}
