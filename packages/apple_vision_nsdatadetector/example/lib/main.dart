import 'package:apple_vision_nsdatadetector/apple_vision_nsdatadetector.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const ExampleApp());
}

const List<({String label, String text})> _samplePresets = [
  (
    label: 'Clinic Visit',
    text:
        'Appointment with Dr. Lee on Dec 15, 2026 at 2:30 PM at 1 Infinite Loop, Cupertino, CA 95014. '
        'Call +1-408-555-0199, visit https://example.com/portal, or track flight UA 452.',
  ),
  (
    label: 'Dates & Follow-up',
    text: 'Follow-up lab draw tomorrow at 8:30 AM. Repeat A1c on January 14, 2027.',
  ),
  (
    label: 'Contact & Links',
    text: 'Email nurse@example.org, open https://arca.health/records, or dial (800) 555-0142.',
  ),
];

class const ExampleApp({
  super.key,
  final AppleVisionNsDataDetector? detector,
  final bool autoDetectOnStart = true,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Apple Vision NSDataDetector',
    theme: ThemeData(
      colorSchemeSeed: const Color(0xFF0A66C2),
      useMaterial3: true,
    ),
    home: NsDataDetectorExamplePage(
      detector: detector,
      autoDetectOnStart: autoDetectOnStart,
    ),
  );
}

class const NsDataDetectorExamplePage({
  super.key,
  final AppleVisionNsDataDetector? detector,
  final bool autoDetectOnStart = true,
}) extends StatefulWidget {
  @override
  State<NsDataDetectorExamplePage> createState() =>
      _NsDataDetectorExamplePageState();
}

class _NsDataDetectorExamplePageState extends State<NsDataDetectorExamplePage> {
  late final AppleVisionNsDataDetector _detector =
      widget.detector ?? AppleVisionNsDataDetector();
  late final TextEditingController _controller = TextEditingController(
    text: _samplePresets.first.text,
  );

  final Set<DataDetectorCheckingType> _selectedTypes = {
    ...DataDetectorCheckingType.values,
  };

  bool _isRunning = false;
  String _analyzedText = '';
  List<DataDetectorMatch> _matches = const [];
  Duration? _elapsed;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.autoDetectOnStart) {
      _detect();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _detect() async {
    final text = _controller.text;
    final types = DataDetectorCheckingType.values
        .where(_selectedTypes.contains)
        .toList(growable: false);
    setState(() {
      _isRunning = true;
      _error = null;
    });

    final stopwatch = Stopwatch()..start();
    try {
      final matches = await _detector.detectMatches(text, checkingTypes: types);
      stopwatch.stop();
      if (!mounted) return;
      setState(() {
        _analyzedText = text;
        _matches = matches;
        _elapsed = stopwatch.elapsed;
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
    _detect();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Apple Vision NSDataDetector')),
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
                    onPressed: _isRunning
                        ? null
                        : () => _applyPreset(preset.text),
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
            const Text('Checking types', style: TextStyle(fontWeight: .w600)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final type in DataDetectorCheckingType.values)
                  FilterChip(
                    label: Text(type.name),
                    selected: _selectedTypes.contains(type),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedTypes.add(type);
                        } else {
                          _selectedTypes.remove(type);
                        }
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _isRunning ? null : _detect,
              icon: _isRunning
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.search),
              label: Text(_isRunning ? 'Detecting...' : 'Detect Entities'),
            ),
            const SizedBox(height: 16),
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
                    if (_elapsed case final elapsed?)
                      Text('Time: ${elapsed.inMilliseconds} ms'),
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
                      const Text(
                        'Highlighted text',
                        style: TextStyle(fontWeight: .w600),
                      ),
                      const SizedBox(height: 8),
                      SelectableText.rich(
                        TextSpan(
                          children: _buildHighlightedSpans(
                            _analyzedText,
                            _matches,
                          ),
                        ),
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
                child: Center(child: Text('No matches detected.')),
              )
            else
              for (final match in _matches)
                Card(
                  margin: const .only(bottom: 8),
                  child: ListTile(
                    title: Text(
                      match.text,
                      style: const TextStyle(fontWeight: .w600),
                    ),
                    subtitle: Text(_buildMatchDetails(match)),
                    trailing: Chip(
                      backgroundColor: _badgeColor(match.type)
                          .withValues(alpha: 0.16),
                      label: Text(match.type.name),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  static String _buildMatchDetails(DataDetectorMatch match) {
    final details = <String>[
      'UTF-16 [${match.startOffset}..${match.endOffset}]',
    ];
    if (match.isoDate case final isoDate?) {
      details.add('ISO date: $isoDate');
    }
    if (match.url case final url?) {
      details.add('URL: $url');
    }
    if (match.phoneNumber case final phone?) {
      details.add('Phone: $phone');
    }
    return details.join(' • ');
  }

  static List<InlineSpan> _buildHighlightedSpans(
    String text,
    List<DataDetectorMatch> matches,
  ) {
    if (matches.isEmpty) {
      return [TextSpan(text: text)];
    }

    final sorted = [...matches]
      ..sort((a, b) => a.startOffset.compareTo(b.startOffset));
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

  static Color _badgeColor(DataDetectorCheckingType type) => switch (type) {
    .date => const Color(0xFF1E88E5),
    .address => const Color(0xFF43A047),
    .link => const Color(0xFF8E24AA),
    .phoneNumber => const Color(0xFFFB8C00),
    .transitInformation => const Color(0xFF00897B),
  };
}
