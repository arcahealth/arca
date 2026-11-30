import 'dart:io';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mlkit_text_recognition/mlkit_text_recognition.dart';

import 'ocr_overlay_painter.dart';
import 'sample_inputs.dart';

void main() {
  runApp(const MlkitTextRecognitionExampleApp());
}

const String _defaultSampleText =
    'ARCA DIAGNOSTICS LAB REPORT\n'
    'Patient: Jane Doe   DOB: 1988-04-12\n'
    'Hemoglobin A1c: 6.4% (Ref: < 5.7%)\n'
    'Fasting Glucose: 98 mg/dL\n'
    'Dr. Marcus Lee  •  2026-11-30';

const List<List<String>> _defaultPdfPages = [
  [
    'ARCA CLINICAL SUMMARY - PAGE 1',
    'Patient: Jane Doe',
    'Medication: Lisinopril 10 mg once daily',
    'Prescriber: Dr. Marcus Lee, MD',
  ],
  [
    'ARCA LABORATORY RESULTS - PAGE 2',
    'Hemoglobin A1c: 6.4 percent',
    'Total Cholesterol: 178 mg/dL',
    'Follow-up appointment: 2027-01-14',
  ],
];

const List<int> _rotationOptions = [0, 90, 180, 270];

typedef SampleImageRenderer = Future<RenderedSampleImage> Function(String text);

sealed class _OcrDisplayResult {
  const _OcrDisplayResult({
    required this.sourceLabel,
    required this.elapsed,
  });

  final String sourceLabel;
  final Duration elapsed;
}

final class _ImageOcrDisplay extends _OcrDisplayResult {
  const _ImageOcrDisplay({
    required super.sourceLabel,
    required super.elapsed,
    required this.previewBytes,
    required this.imageWidth,
    required this.imageHeight,
    required this.result,
  });

  final Uint8List previewBytes;
  final int imageWidth;
  final int imageHeight;
  final MlkitOcrResult result;
}

final class _PdfOcrDisplay extends _OcrDisplayResult {
  const _PdfOcrDisplay({
    required super.sourceLabel,
    required super.elapsed,
    required this.pages,
  });

  final List<MlkitPageOcrResult> pages;
}

class const MlkitTextRecognitionExampleApp({
  super.key,
  final MlkitTextRecognizer? recognizer,
  final SampleImageRenderer? sampleImageRenderer,
  final bool autoRunSampleOnStart = true,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ML Kit Text Recognition',
    theme: ThemeData(colorSchemeSeed: const Color(0xFF0A66C2), useMaterial3: true),
    home: TextRecognitionExamplePage(
      recognizer: recognizer,
      sampleImageRenderer: sampleImageRenderer,
      autoRunSampleOnStart: autoRunSampleOnStart,
    ),
  );
}

class const TextRecognitionExamplePage({
  super.key,
  final MlkitTextRecognizer? recognizer,
  final SampleImageRenderer? sampleImageRenderer,
  final bool autoRunSampleOnStart = true,
}) extends StatefulWidget {
  @override
  State<TextRecognitionExamplePage> createState() => _TextRecognitionExamplePageState();
}

class _TextRecognitionExamplePageState extends State<TextRecognitionExamplePage> {
  late final MlkitTextRecognizer _recognizer = widget.recognizer ?? MlkitTextRecognizer();
  late final TextEditingController _sampleTextController = TextEditingController(text: _defaultSampleText);
  final ImagePicker _imagePicker = ImagePicker();

  double _renderScale = 2.0;
  MlkitImageFormat _cameraFormat = .nv21;
  int _rotationDegrees = 0;
  bool _showBlockBoxes = true;
  bool _showLineBoxes = true;

  bool _isRunning = false;
  _OcrDisplayResult? _display;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.autoRunSampleOnStart) {
      _runSampleImage(fromFile: false);
    }
  }

  @override
  void dispose() {
    _sampleTextController.dispose();
    super.dispose();
  }

  Future<RenderedSampleImage> _renderSample(String text) => (widget.sampleImageRenderer ?? renderSampleImage)(text);

  Future<void> _runSampleImage({required bool fromFile}) async {
    await _runTask(
      sourceLabel: fromFile ? 'Sample Image (recognizeFromFile)' : 'Sample Image (recognizeFromBytes)',
      action: () async {
        final rendered = await _renderSample(_sampleTextController.text);
        final MlkitOcrResult result;
        if (fromFile) {
          final tempFile = File(
            '${Directory.systemTemp.path}/mlkit_ocr_sample_${DateTime.now().microsecondsSinceEpoch}.png',
          );
          await tempFile.writeAsBytes(rendered.pngBytes, flush: true);
          try {
            result = await _recognizer.recognizeFromFile(tempFile.path);
          } finally {
            if (await tempFile.exists()) {
              await tempFile.delete();
            }
          }
        } else {
          result = await _recognizer.recognizeFromBytes(rendered.pngBytes);
        }
        return (
          previewBytes: rendered.pngBytes,
          width: rendered.width,
          height: rendered.height,
          result: result,
        );
      },
      onSuccess: (payload, elapsed) => _ImageOcrDisplay(
        sourceLabel: fromFile ? 'Sample PNG File' : 'Sample PNG Bytes',
        elapsed: elapsed,
        previewBytes: payload.previewBytes,
        imageWidth: payload.width,
        imageHeight: payload.height,
        result: payload.result,
      ),
    );
  }

  Future<void> _runSampleCameraFrame() async {
    final format = _cameraFormat;
    final rotation = _rotationDegrees;
    await _runTask(
      sourceLabel: 'Camera Frame (${format.name}, $rotation°)',
      action: () async {
        final rendered = await _renderSample(_sampleTextController.text);
        final frame = rgbaToMlkitCameraFrame(
          rendered.rgbaBytes,
          rendered.width,
          rendered.height,
          format,
          rotationDegrees: rotation,
        );
        final result = await _recognizer.recognizeFromCameraFrame(frame);
        return (
          previewBytes: rendered.pngBytes,
          width: rendered.width,
          height: rendered.height,
          result: result,
        );
      },
      onSuccess: (payload, elapsed) => _ImageOcrDisplay(
        sourceLabel: 'Camera Frame (${format.name}, $rotation°)',
        elapsed: elapsed,
        previewBytes: payload.previewBytes,
        imageWidth: payload.width,
        imageHeight: payload.height,
        result: payload.result,
      ),
    );
  }

  Future<void> _runSamplePdf({required bool fromFile}) async {
    await _runTask(
      sourceLabel: fromFile ? 'Sample PDF File' : 'Sample PDF Bytes',
      action: () async {
        final pdfBytes = buildSamplePdfBytes(_defaultPdfPages);
        if (fromFile) {
          final tempFile = File(
            '${Directory.systemTemp.path}/mlkit_ocr_sample_${DateTime.now().microsecondsSinceEpoch}.pdf',
          );
          await tempFile.writeAsBytes(pdfBytes, flush: true);
          try {
            return await _recognizer.recognizeFromPdfFile(tempFile.path, renderScale: _renderScale);
          } finally {
            if (await tempFile.exists()) {
              await tempFile.delete();
            }
          }
        }
        return _recognizer.recognizeFromPdfBytes(pdfBytes, renderScale: _renderScale);
      },
      onSuccess: (pages, elapsed) => _PdfOcrDisplay(
        sourceLabel: fromFile ? 'Sample 2-Page PDF (File)' : 'Sample 2-Page PDF (Bytes)',
        elapsed: elapsed,
        pages: pages,
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? selected;
    try {
      selected = await _imagePicker.pickImage(source: source);
    } on Object catch (error, stackTrace) {
      debugPrint('Image picker failed: $error\n$stackTrace');
      if (!mounted) return;
      setState(() => _error = 'Image picker failed: $error');
      return;
    }
    if (selected == null) return;
    final picked = selected;

    await _runTask(
      sourceLabel: source == .camera ? 'Camera Photo' : 'Photo Library',
      action: () async {
        final bytes = await picked.readAsBytes();
        final size = await _decodeImageSize(bytes);
        final result = await _recognizer.recognizeFromFile(picked.path);
        return (
          previewBytes: bytes,
          width: size.$1,
          height: size.$2,
          result: result,
        );
      },
      onSuccess: (payload, elapsed) => _ImageOcrDisplay(
        sourceLabel: source == .camera ? 'Camera Photo' : 'Photo Library',
        elapsed: elapsed,
        previewBytes: payload.previewBytes,
        imageWidth: payload.width,
        imageHeight: payload.height,
        result: payload.result,
      ),
    );
  }

  Future<void> _pickFile() async {
    final PlatformFile? selected;
    try {
      selected = await FilePicker.pickFile(
        type: .custom,
        allowedExtensions: const ['pdf', 'png', 'jpg', 'jpeg', 'webp'],
      );
    } on Object catch (error, stackTrace) {
      debugPrint('File picker failed: $error\n$stackTrace');
      if (!mounted) return;
      setState(() => _error = 'File picker failed: $error');
      return;
    }
    if (selected == null) return;
    final picked = selected;

    final path = picked.path;
    final extension = (picked.extension ?? path?.split('.').last ?? '').toLowerCase();
    final isPdf = extension == 'pdf';

    if (isPdf) {
      await _runTask(
        sourceLabel: 'Picked PDF (${picked.name})',
        action: () async {
          if (path != null) {
            return _recognizer.recognizeFromPdfFile(path, renderScale: _renderScale);
          }
          final bytes = await picked.readAsBytes();
          return _recognizer.recognizeFromPdfBytes(bytes, renderScale: _renderScale);
        },
        onSuccess: (pages, elapsed) => _PdfOcrDisplay(
          sourceLabel: 'Picked PDF (${picked.name})',
          elapsed: elapsed,
          pages: pages,
        ),
      );
      return;
    }

    await _runTask(
      sourceLabel: 'Picked Image (${picked.name})',
      action: () async {
        final bytes = await picked.readAsBytes();
        final size = await _decodeImageSize(bytes);
        final result = path != null
            ? await _recognizer.recognizeFromFile(path)
            : await _recognizer.recognizeFromBytes(bytes);
        return (
          previewBytes: bytes,
          width: size.$1,
          height: size.$2,
          result: result,
        );
      },
      onSuccess: (payload, elapsed) => _ImageOcrDisplay(
        sourceLabel: 'Picked Image (${picked.name})',
        elapsed: elapsed,
        previewBytes: payload.previewBytes,
        imageWidth: payload.width,
        imageHeight: payload.height,
        result: payload.result,
      ),
    );
  }

  Future<void> _runTask<T>({
    required String sourceLabel,
    required Future<T> Function() action,
    required _OcrDisplayResult Function(T payload, Duration elapsed) onSuccess,
  }) async {
    setState(() {
      _isRunning = true;
      _error = null;
    });

    final stopwatch = Stopwatch()..start();
    try {
      final payload = await action();
      stopwatch.stop();
      if (!mounted) return;
      setState(() {
        _display = onSuccess(payload, stopwatch.elapsed);
        _isRunning = false;
      });
    } on PlatformException catch (error, stackTrace) {
      stopwatch.stop();
      final detail = error.stacktrace ?? stackTrace.toString();
      debugPrint('$sourceLabel failed: ${error.code}: ${error.message}\n$detail');
      if (!mounted) return;
      setState(() {
        _error = '$sourceLabel failed (${error.code}): ${error.message ?? error.toString()}\n$detail';
        _isRunning = false;
      });
    } on Object catch (error, stackTrace) {
      stopwatch.stop();
      debugPrint('$sourceLabel failed: $error\n$stackTrace');
      if (!mounted) return;
      setState(() {
        _error = '$sourceLabel failed: $error';
        _isRunning = false;
      });
    }
  }

  Future<(int, int)> _decodeImageSize(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    try {
      final frame = await codec.getNextFrame();
      try {
        return (frame.image.width, frame.image.height);
      } finally {
        frame.image.dispose();
      }
    } finally {
      codec.dispose();
    }
  }

  Future<void> _copyText(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Recognized text copied to clipboard')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('ML Kit Text Recognition')),
      body: SafeArea(
        child: ListView(
          padding: const .all(16),
          children: [
            const Text('Device inputs', style: TextStyle(fontWeight: .w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: _isRunning ? null : () => _pickImage(.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Photo Library'),
                ),
                FilledButton.tonalIcon(
                  onPressed: _isRunning ? null : () => _pickImage(.camera),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Camera'),
                ),
                FilledButton.tonalIcon(
                  onPressed: _isRunning ? null : _pickFile,
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: const Text('Pick PDF / Image'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Built-in test generators', style: TextStyle(fontWeight: .w600)),
            const SizedBox(height: 8),
            TextField(
              controller: _sampleTextController,
              maxLines: 4,
              minLines: 2,
              decoration: const InputDecoration(
                labelText: 'Sample image / frame text',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  onPressed: _isRunning ? null : () => _runSampleImage(fromFile: false),
                  child: const Text('Sample Image (Bytes)'),
                ),
                OutlinedButton(
                  onPressed: _isRunning ? null : () => _runSampleImage(fromFile: true),
                  child: const Text('Sample Image (File)'),
                ),
                OutlinedButton(
                  onPressed: _isRunning ? null : () => _runSamplePdf(fromFile: false),
                  child: const Text('Sample PDF (Bytes)'),
                ),
                OutlinedButton(
                  onPressed: _isRunning ? null : () => _runSamplePdf(fromFile: true),
                  child: const Text('Sample PDF (File)'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: .center,
              children: [
                FilledButton.tonal(
                  onPressed: _isRunning ? null : _runSampleCameraFrame,
                  child: Text('Run Camera Frame (${_cameraFormat.name})'),
                ),
                for (final format in MlkitImageFormat.values)
                  ChoiceChip(
                    label: Text(format.name),
                    selected: _cameraFormat == format,
                    onSelected: (_) => setState(() => _cameraFormat = format),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: .center,
              children: [
                const Text('Frame rotation:'),
                for (final deg in _rotationOptions)
                  ChoiceChip(
                    label: Text('$deg°'),
                    selected: _rotationDegrees == deg,
                    onSelected: (_) => setState(() => _rotationDegrees = deg),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text('PDF render scale: ${_renderScale.toStringAsFixed(1)}x'),
                Expanded(
                  child: Slider(
                    value: _renderScale,
                    min: 1.0,
                    max: 4.0,
                    divisions: 6,
                    label: '${_renderScale.toStringAsFixed(1)}x',
                    onChanged: (value) => setState(() => _renderScale = value),
                  ),
                ),
              ],
            ),
            if (_isRunning) ...[
              const SizedBox(height: 8),
              const LinearProgressIndicator(),
            ],
            if (_error case final error?) ...[
              const SizedBox(height: 12),
              Card(
                color: colorScheme.errorContainer,
                child: Padding(
                  padding: const .all(12),
                  child: SelectableText(
                    error,
                    style: TextStyle(color: colorScheme.onErrorContainer),
                  ),
                ),
              ),
            ],
            if (_display case final display?) ...[
              const SizedBox(height: 16),
              _buildResultSection(display),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResultSection(_OcrDisplayResult display) => switch (display) {
    _ImageOcrDisplay(
      :final sourceLabel,
      :final elapsed,
      :final previewBytes,
      :final imageWidth,
      :final imageHeight,
      :final result,
    ) =>
      Column(
        crossAxisAlignment: .stretch,
        children: [
          _SummaryCard(
            sourceLabel: sourceLabel,
            summaryText:
                '${result.blocks.length} blocks • '
                '${result.blocks.fold<int>(0, (sum, b) => sum + b.lines.length)} lines • '
                '${elapsed.inMilliseconds} ms',
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: .center,
            children: [
              const Text('Image & bounding boxes', style: TextStyle(fontWeight: .w600)),
              FilterChip(
                label: const Text('Blocks'),
                selected: _showBlockBoxes,
                onSelected: (value) => setState(() => _showBlockBoxes = value),
              ),
              FilterChip(
                label: const Text('Lines'),
                selected: _showLineBoxes,
                onSelected: (value) => setState(() => _showLineBoxes = value),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: .circular(8),
            child: AspectRatio(
              aspectRatio: imageWidth / imageHeight,
              child: Stack(
                fit: .expand,
                children: [
                  Image.memory(previewBytes, fit: .fill),
                  if (_showBlockBoxes || _showLineBoxes)
                    CustomPaint(
                      painter: MlkitOcrOverlayPainter(
                        blocks: _showBlockBoxes ? result.blocks : const [],
                        imageWidth: imageWidth,
                        imageHeight: imageHeight,
                        showLines: _showLineBoxes,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _FullTextCard(
            fullText: result.fullText,
            onCopy: result.fullText.isEmpty ? null : () => _copyText(result.fullText),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < result.blocks.length; i++) _BlockCard(index: i + 1, block: result.blocks[i]),
        ],
      ),
    _PdfOcrDisplay(:final sourceLabel, :final elapsed, :final pages) => Column(
      crossAxisAlignment: .stretch,
      children: [
        _SummaryCard(
          sourceLabel: sourceLabel,
          summaryText: '${pages.length} pages • ${elapsed.inMilliseconds} ms',
        ),
        const SizedBox(height: 8),
        _FullTextCard(
          fullText: pages.map((p) => '--- Page ${p.pageIndex + 1} ---\n${p.fullText}').join('\n\n'),
          onCopy: pages.isEmpty
              ? null
              : () => _copyText(
                  pages.map((p) => '--- Page ${p.pageIndex + 1} ---\n${p.fullText}').join('\n\n'),
                ),
        ),
        const SizedBox(height: 8),
        for (final page in pages)
          Card(
            margin: const .only(bottom: 10),
            child: Padding(
              padding: const .all(12),
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Text(
                    'Page ${page.pageIndex + 1} (${page.blocks.length} blocks)',
                    style: const TextStyle(fontWeight: .w600),
                  ),
                  const SizedBox(height: 6),
                  SelectableText(page.fullText.isEmpty ? '(No text recognized)' : page.fullText),
                ],
              ),
            ),
          ),
      ],
    ),
  };
}

class const _SummaryCard({
  required final String sourceLabel,
  required final String summaryText,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      title: Text(sourceLabel, style: const TextStyle(fontWeight: .w600)),
      subtitle: Text(summaryText),
    ),
  );
}

class const _FullTextCard({
  required final String fullText,
  required final VoidCallback? onCopy,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const .all(12),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              const Text('Recognized text', style: TextStyle(fontWeight: .w600)),
              if (onCopy != null)
                IconButton(
                  tooltip: 'Copy text',
                  icon: const Icon(Icons.copy_outlined),
                  onPressed: onCopy,
                ),
            ],
          ),
          const SizedBox(height: 4),
          SelectableText(fullText.isEmpty ? '(No text recognized)' : fullText),
        ],
      ),
    ),
  );
}

class const _BlockCard({
  required final int index,
  required final MlkitTextBlock block,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final rect = block.boundingBox;
    final elementCount = block.lines.fold<int>(0, (sum, line) => sum + line.elements.length);
    final lang = block.recognizedLanguage;
    return Card(
      margin: const .only(bottom: 8),
      child: Padding(
        padding: const .all(12),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Row(
              children: [
                CircleAvatar(radius: 14, child: Text('#$index')),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(block.text, style: const TextStyle(fontWeight: .w600)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Rect: (${rect.left}, ${rect.top}, ${rect.right}, ${rect.bottom}) • '
              '${block.lines.length} lines, $elementCount words'
              '${lang != null ? ' • Lang: $lang' : ''}',
            ),
            if (block.lines.isNotEmpty) ...[
              const SizedBox(height: 6),
              for (final line in block.lines)
                Padding(
                  padding: const .only(top: 2),
                  child: Text(
                    '• ${line.text}'
                    '${line.confidence != null ? ' (${(line.confidence! * 100).toStringAsFixed(0)}%)' : ''}',
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
