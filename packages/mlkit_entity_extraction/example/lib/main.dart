import 'package:material_ui/material_ui.dart';
import 'package:mlkit_entity_extraction/mlkit_entity_extraction.dart';

void main() {
  runApp(const EntityExtractionExampleApp());
}

const List<String> _languageOptions = ['en', 'de', 'es', 'fr', 'it', 'pt', 'ja'];

const List<({String label, String text})> _samplePresets = [
  (
    label: 'Clinic & Contact',
    text:
        'Appointment at 1600 Amphitheatre Pkwy, Mountain View tomorrow at 10:00 AM. '
        'Call +1-555-0100, email clinic@example.org, or visit https://arca.health.',
  ),
  (
    label: 'Travel & Orders',
    text: 'Flight UA 452 arrives at 6:30 PM. Tracking 1Z999AA10123456784, cost \$149.95, ISBN 978-3-16-148410-0.',
  ),
  (
    label: 'Banking (IBAN)',
    text: 'Wire EUR 250.00 to IBAN DE89 3704 0044 0532 0130 00 before December 15, 2026.',
  ),
];

class const EntityExtractionExampleApp({
  super.key,
  final MlkitEntityExtractor? extractor,
  final bool autoCheckModelOnStart = true,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ML Kit Entity Extraction',
    theme: ThemeData(colorSchemeSeed: const Color(0xFF0A66C2), useMaterial3: true),
    home: EntityExtractionHomePage(
      extractor: extractor,
      autoCheckModelOnStart: autoCheckModelOnStart,
    ),
  );
}

class const EntityExtractionHomePage({
  super.key,
  final MlkitEntityExtractor? extractor,
  final bool autoCheckModelOnStart = true,
}) extends StatefulWidget {
  @override
  State<EntityExtractionHomePage> createState() => _EntityExtractionHomePageState();
}

class _EntityExtractionHomePageState extends State<EntityExtractionHomePage> {
  late final MlkitEntityExtractor _extractor = widget.extractor ?? MlkitEntityExtractor();
  late final TextEditingController _controller = TextEditingController(text: _samplePresets.first.text);

  String _languageTag = 'en';
  bool _requireWifi = false;
  bool? _isModelDownloaded;
  bool _isBusy = false;
  String? _statusMessage;
  String? _error;
  String _analyzedText = '';
  List<MlkitEntityMatch> _matches = const [];
  Duration? _elapsed;

  @override
  void initState() {
    super.initState();
    if (widget.autoCheckModelOnStart) {
      _checkModelStatus();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _checkModelStatus() async {
    setState(() {
      _isBusy = true;
      _error = null;
      _statusMessage = 'Checking "$_languageTag" model status...';
    });
    try {
      final downloaded = await _extractor.isModelDownloaded(languageTag: _languageTag);
      if (!mounted) return;
      setState(() {
        _isModelDownloaded = downloaded;
        _statusMessage = downloaded
            ? 'Model "$_languageTag" is downloaded.'
            : 'Model "$_languageTag" is not downloaded yet.';
        _isBusy = false;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _statusMessage = null;
        _isBusy = false;
      });
    }
  }

  Future<void> _downloadModel() async {
    setState(() {
      _isBusy = true;
      _error = null;
      _statusMessage = 'Downloading "$_languageTag" model...';
    });
    try {
      await _extractor.downloadModel(
        languageTag: _languageTag,
        requireWifi: _requireWifi,
      );
      final downloaded = await _extractor.isModelDownloaded(languageTag: _languageTag);
      if (!mounted) return;
      setState(() {
        _isModelDownloaded = downloaded;
        _statusMessage = downloaded ? 'Model "$_languageTag" downloaded.' : 'Download requested for "$_languageTag".';
        _isBusy = false;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _statusMessage = null;
        _isBusy = false;
      });
    }
  }

  Future<void> _deleteModel() async {
    setState(() {
      _isBusy = true;
      _error = null;
      _statusMessage = 'Deleting "$_languageTag" model...';
    });
    try {
      await _extractor.deleteModel(languageTag: _languageTag);
      final downloaded = await _extractor.isModelDownloaded(languageTag: _languageTag);
      if (!mounted) return;
      setState(() {
        _isModelDownloaded = downloaded;
        _statusMessage = 'Model "$_languageTag" deleted.';
        _isBusy = false;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _statusMessage = null;
        _isBusy = false;
      });
    }
  }

  Future<void> _extract() async {
    final text = _controller.text;
    setState(() {
      _isBusy = true;
      _error = null;
      _statusMessage = 'Checking "$_languageTag" model...';
    });

    final stopwatch = Stopwatch()..start();
    try {
      var downloaded = await _extractor.isModelDownloaded(languageTag: _languageTag);
      if (!downloaded) {
        if (!mounted) return;
        setState(() => _statusMessage = 'Downloading "$_languageTag" model...');
        await _extractor.downloadModel(
          languageTag: _languageTag,
          requireWifi: _requireWifi,
        );
        downloaded = await _extractor.isModelDownloaded(languageTag: _languageTag);
      }
      if (!mounted) return;
      setState(() {
        _isModelDownloaded = downloaded;
        _statusMessage = 'Extracting entities...';
      });

      final matches = await _extractor.extractEntities(text, languageTag: _languageTag);
      stopwatch.stop();
      if (!mounted) return;
      setState(() {
        _analyzedText = text;
        _matches = matches;
        _elapsed = stopwatch.elapsed;
        _statusMessage = 'Found ${matches.length} entities.';
        _isBusy = false;
      });
    } on Object catch (error) {
      stopwatch.stop();
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _statusMessage = null;
        _isBusy = false;
      });
    }
  }

  void _selectLanguage(String language) {
    setState(() {
      _languageTag = language;
      _isModelDownloaded = null;
    });
    _checkModelStatus();
  }

  void _applyPreset(String text) {
    _controller.text = text;
    _extract();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final modelBadge = switch (_isModelDownloaded) {
      true => 'Model "$_languageTag": Downloaded',
      false => 'Model "$_languageTag": Not downloaded',
      null => 'Model "$_languageTag": Unknown',
    };

    return Scaffold(
      appBar: AppBar(title: const Text('ML Kit Entity Extraction')),
      body: SafeArea(
        child: ListView(
          padding: const .all(16),
          children: [
            const Text('Language model', style: TextStyle(fontWeight: .w600)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final lang in _languageOptions)
                  ChoiceChip(
                    label: Text(lang),
                    selected: _languageTag == lang,
                    onSelected: _isBusy ? null : (_) => _selectLanguage(lang),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const .all(12),
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(modelBadge, style: const TextStyle(fontWeight: .w600)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: .center,
                      children: [
                        OutlinedButton(
                          onPressed: _isBusy ? null : _checkModelStatus,
                          child: const Text('Check Status'),
                        ),
                        FilledButton.tonal(
                          onPressed: _isBusy ? null : _downloadModel,
                          child: const Text('Download Model'),
                        ),
                        OutlinedButton(
                          onPressed: _isBusy ? null : _deleteModel,
                          child: const Text('Delete Model'),
                        ),
                        FilterChip(
                          label: const Text('Require Wi-Fi'),
                          selected: _requireWifi,
                          onSelected: _isBusy ? null : (value) => setState(() => _requireWifi = value),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final preset in _samplePresets)
                  ActionChip(
                    label: Text(preset.label),
                    onPressed: _isBusy ? null : () => _applyPreset(preset.text),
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
                      _analyzedText = '';
                      _matches = const [];
                      _elapsed = null;
                      _error = null;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _isBusy ? null : _extract,
              icon: _isBusy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.search),
              label: Text(_isBusy ? 'Working...' : 'Extract Entities'),
            ),
            const SizedBox(height: 12),
            if (_error case final error?)
              Card(
                color: colorScheme.errorContainer,
                child: Padding(
                  padding: const .all(12),
                  child: Text(
                    error,
                    style: TextStyle(color: colorScheme.onErrorContainer),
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
                      'Matches: ${_matches.length}',
                      style: const TextStyle(fontWeight: .w600),
                    ),
                    if (_elapsed case final elapsed?) Text('Time: ${elapsed.inMilliseconds} ms'),
                    if (_statusMessage case final status?) Text(status),
                  ],
                ),
              ),
            ),
            if (_analyzedText.isNotEmpty) ...[
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const .all(12),
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      const Text('Highlighted text', style: TextStyle(fontWeight: .w600)),
                      const SizedBox(height: 8),
                      SelectableText.rich(
                        TextSpan(children: _buildHighlightedSpans(_analyzedText, _matches)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
            if (_matches.isEmpty && _error == null)
              const Padding(
                padding: .symmetric(vertical: 24),
                child: Center(child: Text('No entities extracted yet. Tap Extract Entities to run.')),
              )
            else
              for (final match in _matches)
                Card(
                  margin: const .only(bottom: 8),
                  child: ListTile(
                    title: Text(match.text, style: const TextStyle(fontWeight: .w600)),
                    subtitle: Text(_buildMatchDetails(match)),
                    trailing: Chip(
                      backgroundColor: _badgeColor(match.type).withValues(alpha: 0.16),
                      label: Text(match.type.name),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  static String _buildMatchDetails(MlkitEntityMatch match) {
    final details = <String>['UTF-16 [${match.startOffset}..${match.endOffset}]'];
    if (match.rawValue case final rawValue?) {
      details.add('Raw: $rawValue');
    }
    if (match.timestampMillis case final timestampMillis?) {
      final dateTime = DateTime.fromMillisecondsSinceEpoch(timestampMillis).toLocal();
      details.add('DateTime: $dateTime ($timestampMillis ms)');
    }
    return details.join(' • ');
  }

  static List<InlineSpan> _buildHighlightedSpans(String text, List<MlkitEntityMatch> matches) {
    if (matches.isEmpty) {
      return [TextSpan(text: text)];
    }

    final sorted = [...matches]..sort((a, b) => a.startOffset.compareTo(b.startOffset));
    final spans = <InlineSpan>[];
    var cursor = 0;

    for (final match in sorted) {
      final start = match.startOffset.clamp(0, text.length);
      final end = match.endOffset.clamp(start, text.length);
      if (start < cursor || start == end) {
        continue;
      }
      if (start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, start)));
      }
      spans.add(
        TextSpan(
          text: text.substring(start, end),
          style: TextStyle(
            backgroundColor: _badgeColor(match.type).withValues(alpha: 0.24),
            fontWeight: .w600,
          ),
        ),
      );
      cursor = end;
    }

    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor)));
    }
    return spans;
  }

  static Color _badgeColor(MlkitEntityType type) => switch (type) {
    .address => const Color(0xFF43A047),
    .dateTime => const Color(0xFF1E88E5),
    .email => const Color(0xFF8E24AA),
    .flightNumber => const Color(0xFF00897B),
    .iban || .paymentCard || .money => const Color(0xFFD81B60),
    .isbn || .trackingNumber => const Color(0xFF5E35B1),
    .phone => const Color(0xFFFB8C00),
    .url => const Color(0xFF039BE5),
    .unknown => const Color(0xFF546E7A),
  };
}
