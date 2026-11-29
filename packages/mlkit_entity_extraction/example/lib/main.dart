import 'package:material_ui/material_ui.dart';
import 'package:mlkit_entity_extraction/mlkit_entity_extraction.dart';

void main() {
  runApp(const EntityExtractionExampleApp());
}

class EntityExtractionExampleApp extends StatelessWidget {
  const EntityExtractionExampleApp({super.key});

  @override
  Widget build(BuildContext context) => const MaterialApp(
    home: EntityExtractionHomePage(),
  );
}

class EntityExtractionHomePage extends StatefulWidget {
  const EntityExtractionHomePage({super.key});

  @override
  State<EntityExtractionHomePage> createState() => _EntityExtractionHomePageState();
}

class _EntityExtractionHomePageState extends State<EntityExtractionHomePage> {
  final MlkitEntityExtractor _extractor = MlkitEntityExtractor();
  final TextEditingController _controller = TextEditingController(
    text: 'Meet at 1600 Amphitheatre Pkwy tomorrow at 10am or call +1-555-0100.',
  );

  List<MlkitEntityMatch> _matches = const [];
  String? _status;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _extract() async {
    setState(() => _status = 'Checking model...');
    try {
      final downloaded = await _extractor.isModelDownloaded();
      if (!downloaded) {
        if (!mounted) return;
        setState(() => _status = 'Downloading model...');
        await _extractor.downloadModel(requireWifi: false);
      }
      final matches = await _extractor.extractEntities(_controller.text);
      if (!mounted) return;
      setState(() {
        _matches = matches;
        _status = 'Found ${matches.length} entities.';
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _status = 'Error: $error');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('ML Kit Entity Extraction')),
    body: Padding(
      padding: const .all(16),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          TextField(controller: _controller, maxLines: 3),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _extract,
            child: const Text('Extract Entities'),
          ),
          if (_status != null) ...[
            const SizedBox(height: 8),
            Text(_status!),
          ],
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: _matches.length,
              itemBuilder: (context, index) {
                final match = _matches[index];
                return ListTile(
                  title: Text(match.text),
                  subtitle: Text('${match.type.name} [${match.startOffset}..${match.endOffset}]'),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}
