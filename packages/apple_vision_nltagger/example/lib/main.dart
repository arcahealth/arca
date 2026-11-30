import 'package:apple_vision_nltagger/apple_vision_nltagger.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const ExampleApp());
}

const List<({String label, String text})> _samplePresets = [
  (
    label: 'Clinical (EN)',
    text: 'Dr. Jane Doe prescribed Lisinopril 10 mg daily at Massachusetts General Hospital in Boston.',
  ),
  (
    label: 'Spanish (ES)',
    text: 'La Dra. María García visitó Madrid el lunes para revisar sus análisis clínicos.',
  ),
  (
    label: 'Entities (EN)',
    text: 'Tim Cook met researchers from Stanford University in Cupertino, California.',
  ),
];

class const ExampleApp({
  super.key,
  final AppleVisionNlTagger? tagger,
  final bool autoAnalyzeOnStart = true,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Apple Vision NLTagger',
    theme: ThemeData(colorSchemeSeed: const Color(0xFF0A66C2), useMaterial3: true),
    home: NlTaggerExamplePage(
      tagger: tagger,
      autoAnalyzeOnStart: autoAnalyzeOnStart,
    ),
  );
}

class const NlTaggerExamplePage({
  super.key,
  final AppleVisionNlTagger? tagger,
  final bool autoAnalyzeOnStart = true,
}) extends StatefulWidget {
  @override
  State<NlTaggerExamplePage> createState() => _NlTaggerExamplePageState();
}

class _NlTaggerExamplePageState extends State<NlTaggerExamplePage> {
  late final AppleVisionNlTagger _tagger = widget.tagger ?? AppleVisionNlTagger();
  late final TextEditingController _controller = TextEditingController(text: _samplePresets.first.text);

  final Set<NlTagScheme> _selectedSchemes = {.nameTypeOrLexicalClass, .lemma};
  bool _omitWhitespace = true;
  bool _omitPunctuation = true;
  bool _joinNames = true;

  bool _isRunning = false;
  String? _dominantLanguage;
  List<NlTagResult> _tags = const [];
  NlTagScheme? _resultSchemeFilter;
  Duration? _elapsed;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.autoAnalyzeOnStart) {
      _analyze();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _analyze() async {
    final text = _controller.text;
    final schemes = NlTagScheme.values.where(_selectedSchemes.contains).toList(growable: false);
    setState(() {
      _isRunning = true;
      _error = null;
    });

    final stopwatch = Stopwatch()..start();
    try {
      final language = _tagger.dominantLanguage(text);
      final tags = await _tagger.tagText(
        text,
        schemes: schemes,
        omitWhitespace: _omitWhitespace,
        omitPunctuation: _omitPunctuation,
        joinNames: _joinNames,
      );
      stopwatch.stop();
      if (!mounted) return;
      setState(() {
        _dominantLanguage = language;
        _tags = tags;
        _elapsed = stopwatch.elapsed;
        if (_resultSchemeFilter != null && !schemes.contains(_resultSchemeFilter)) {
          _resultSchemeFilter = null;
        }
        _isRunning = false;
      });
    } on Object catch (error) {
      stopwatch.stop();
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _isRunning = false;
      });
    }
  }

  void _applyPreset(String text) {
    _controller.text = text;
    _analyze();
  }

  @override
  Widget build(BuildContext context) {
    final visibleTags = switch (_resultSchemeFilter) {
      final scheme? => _tags.where((tag) => tag.scheme == scheme).toList(growable: false),
      null => _tags,
    };
    final schemesInResults = NlTagScheme.values.where((s) => _tags.any((t) => t.scheme == s)).toList(growable: false);

    return Scaffold(
      appBar: AppBar(title: const Text('Apple Vision NLTagger')),
      body: SafeArea(
        child: ListView(
          padding: const .all(16),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final preset in _samplePresets)
                  ActionChip(
                    label: Text(preset.label),
                    onPressed: _isRunning ? null : () => _applyPreset(preset.text),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              maxLines: 4,
              minLines: 2,
              decoration: InputDecoration(
                labelText: 'Input text',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: 'Clear text',
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _controller.clear();
                    setState(() {
                      _tags = const [];
                      _dominantLanguage = null;
                      _elapsed = null;
                      _error = null;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Schemes', style: TextStyle(fontWeight: .w600)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final scheme in NlTagScheme.values)
                  FilterChip(
                    label: Text(scheme.name),
                    selected: _selectedSchemes.contains(scheme),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedSchemes.add(scheme);
                        } else {
                          _selectedSchemes.remove(scheme);
                        }
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 12),
            const Text('Options', style: TextStyle(fontWeight: .w600)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                FilterChip(
                  label: const Text('Omit whitespace'),
                  selected: _omitWhitespace,
                  onSelected: (value) => setState(() => _omitWhitespace = value),
                ),
                FilterChip(
                  label: const Text('Omit punctuation'),
                  selected: _omitPunctuation,
                  onSelected: (value) => setState(() => _omitPunctuation = value),
                ),
                FilterChip(
                  label: const Text('Join names'),
                  selected: _joinNames,
                  onSelected: (value) => setState(() => _joinNames = value),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _isRunning ? null : _analyze,
              icon: _isRunning
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.play_arrow),
              label: Text(_isRunning ? 'Analyzing...' : 'Analyze Text'),
            ),
            const SizedBox(height: 16),
            if (_error case final error?)
              Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const .all(12),
                  child: Text(
                    error,
                    style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer),
                  ),
                ),
              ),
            Card(
              child: Padding(
                padding: const .all(12),
                child: Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  crossAxisAlignment: .center,
                  children: [
                    Text(
                      'Language: ${_dominantLanguage ?? 'undetermined'}',
                      style: const TextStyle(fontWeight: .w600),
                    ),
                    Text('Tags: ${_tags.length}'),
                    if (_elapsed case final elapsed?) Text('Time: ${elapsed.inMilliseconds} ms'),
                  ],
                ),
              ),
            ),
            if (schemesInResults.length > 1) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  ChoiceChip(
                    label: Text('All (${_tags.length})'),
                    selected: _resultSchemeFilter == null,
                    onSelected: (_) => setState(() => _resultSchemeFilter = null),
                  ),
                  for (final scheme in schemesInResults)
                    ChoiceChip(
                      label: Text('${scheme.name} (${_tags.where((t) => t.scheme == scheme).length})'),
                      selected: _resultSchemeFilter == scheme,
                      onSelected: (_) => setState(() => _resultSchemeFilter = scheme),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            if (visibleTags.isEmpty && _error == null)
              const Padding(
                padding: .symmetric(vertical: 24),
                child: Center(child: Text('No tags returned yet. Tap Analyze Text to run.')),
              )
            else
              for (final tag in visibleTags)
                Card(
                  margin: const .only(bottom: 8),
                  child: ListTile(
                    title: Text(tag.text, style: const TextStyle(fontWeight: .w600)),
                    subtitle: Text(
                      '${tag.scheme.name} • UTF-16 [${tag.startOffset}..${tag.endOffset}]',
                    ),
                    trailing: Chip(label: Text(tag.tag)),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
