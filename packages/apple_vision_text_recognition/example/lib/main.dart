import 'dart:io';
import 'dart:ui' as ui;

import 'package:apple_vision_text_recognition/apple_vision_text_recognition.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'ocr_overlay_painter.dart';
import 'sample_inputs.dart';

void main() {
  runApp(const MyApp());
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

sealed class _OcrDisplayResult {
  const _OcrDisplayResult({required this.sourceLabel, required this.elapsed});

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
  final VisionOcrResult result;
}

final class _PdfOcrDisplay extends _OcrDisplayResult {
  const _PdfOcrDisplay({
    required super.sourceLabel,
    required super.elapsed,
    required this.pages,
  });

  final List<VisionPageOcrResult> pages;
}

typedef SampleImageRenderer = Future<RenderedSampleImage> Function(String text);

class const MyApp({
  super.key,
  final AppleVisionTextRecognition? ocr,
  final SampleImageRenderer? sampleImageRenderer,
  final bool autoRunSampleOnStart = true,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Apple Vision Text Recognition',
    theme: ThemeData(
      colorSchemeSeed: const Color(0xFF0A66C2),
      useMaterial3: true,
    ),
    home: TextRecognitionExamplePage(
      ocr: ocr,
      sampleImageRenderer: sampleImageRenderer,
      autoRunSampleOnStart: autoRunSampleOnStart,
    ),
  );
}

class const TextRecognitionExamplePage({
  super.key,
  final AppleVisionTextRecognition? ocr,
  final SampleImageRenderer? sampleImageRenderer,
  final bool autoRunSampleOnStart = true,
}) extends StatefulWidget {
  @override
  State<TextRecognitionExamplePage> createState() =>
      _TextRecognitionExamplePageState();
}

class _TextRecognitionExamplePageState
    extends State<TextRecognitionExamplePage> {
  late final AppleVisionTextRecognition _ocr =
      widget.ocr ?? AppleVisionTextRecognition();
  late final TextEditingController _sampleTextController =
      TextEditingController(text: _defaultSampleText);
  final TextEditingController _languagesController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  VisionRecognitionLevel _recognitionLevel = .accurate;
  bool _usesLanguageCorrection = true;
  double _renderScale = 2.0;
  VisionPixelFormat _cameraPixelFormat = .bgra8888;
  bool _showBoundingBoxes = true;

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
    _languagesController.dispose();
    super.dispose();
  }

  List<String> get _parsedLanguages => _languagesController.text
      .split(',')
      .map((entry) => entry.trim())
      .where((entry) => entry.isNotEmpty)
      .toList(growable: false);

  Future<RenderedSampleImage> _renderSample(String text) =>
      (widget.sampleImageRenderer ?? renderSampleImage)(text);

  Future<void> _runSampleImage({required bool fromFile}) async {
    await _runTask(
      sourceLabel: fromFile
          ? 'Sample Image (recognizeFromFile)'
          : 'Sample Image (recognizeFromBytes)',
      action: () async {
        final rendered = await _renderSample(_sampleTextController.text);
        final VisionOcrResult result;
        if (fromFile) {
          final tempFile = File(
            '${Directory.systemTemp.path}/apple_vision_sample_${DateTime.now().microsecondsSinceEpoch}.png',
          );
          await tempFile.writeAsBytes(rendered.pngBytes, flush: true);
          try {
            result = await _ocr.recognizeFromFile(
              tempFile.path,
              languages: _parsedLanguages,
              recognitionLevel: _recognitionLevel,
              usesLanguageCorrection: _usesLanguageCorrection,
            );
          } finally {
            if (await tempFile.exists()) {
              await tempFile.delete();
            }
          }
        } else {
          result = await _ocr.recognizeFromBytes(
            rendered.pngBytes,
            languages: _parsedLanguages,
            recognitionLevel: _recognitionLevel,
            usesLanguageCorrection: _usesLanguageCorrection,
          );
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
    final format = _cameraPixelFormat;
    await _runTask(
      sourceLabel: 'Camera Frame (${format.name})',
      action: () async {
        final rendered = await _renderSample(_sampleTextController.text);
        final frame = rgbaToCameraFrame(
          rendered.rgbaBytes,
          rendered.width,
          rendered.height,
          format,
        );
        final result = await _ocr.recognizeFromCameraFrame(
          frame,
          languages: _parsedLanguages,
          recognitionLevel: _recognitionLevel,
          usesLanguageCorrection: _usesLanguageCorrection,
        );
        return (
          previewBytes: rendered.pngBytes,
          width: rendered.width,
          height: rendered.height,
          result: result,
        );
      },
      onSuccess: (payload, elapsed) => _ImageOcrDisplay(
        sourceLabel: 'Camera Frame (${format.name})',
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
            '${Directory.systemTemp.path}/apple_vision_sample_${DateTime.now().microsecondsSinceEpoch}.pdf',
          );
          await tempFile.writeAsBytes(pdfBytes, flush: true);
          try {
            return await _ocr.recognizeFromPdfFile(
              tempFile.path,
              languages: _parsedLanguages,
              recognitionLevel: _recognitionLevel,
              usesLanguageCorrection: _usesLanguageCorrection,
              renderScale: _renderScale,
            );
          } finally {
            if (await tempFile.exists()) {
              await tempFile.delete();
            }
          }
        }
        return _ocr.recognizeFromPdfBytes(
          pdfBytes,
          languages: _parsedLanguages,
          recognitionLevel: _recognitionLevel,
          usesLanguageCorrection: _usesLanguageCorrection,
          renderScale: _renderScale,
        );
      },
      onSuccess: (pages, elapsed) => _PdfOcrDisplay(
        sourceLabel: fromFile
            ? 'Sample 2-Page PDF (File)'
            : 'Sample 2-Page PDF (Bytes)',
        elapsed: elapsed,
        pages: pages,
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _imagePicker.pickImage(source: source);
    if (picked == null) return;

    await _runTask(
      sourceLabel: source == .camera ? 'Camera Photo' : 'Photo Library',
      action: () async {
        final bytes = await picked.readAsBytes();
        final size = await _decodeImageSize(bytes);
        final result = await _ocr.recognizeFromFile(
          picked.path,
          languages: _parsedLanguages,
          recognitionLevel: _recognitionLevel,
          usesLanguageCorrection: _usesLanguageCorrection,
        );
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
    final picked = await FilePicker.pickFile(
      type: .custom,
      allowedExtensions: const ['pdf', 'png', 'jpg', 'jpeg', 'heic'],
    );
    if (picked == null) return;

    final path = picked.path;
    final extension = (picked.extension ?? path?.split('.').last ?? '')
        .toLowerCase();
    final isPdf = extension == 'pdf';

    if (isPdf) {
      await _runTask(
        sourceLabel: 'Picked PDF (${picked.name})',
        action: () async {
          if (path != null) {
            return _ocr.recognizeFromPdfFile(
              path,
              languages: _parsedLanguages,
              recognitionLevel: _recognitionLevel,
              usesLanguageCorrection: _usesLanguageCorrection,
              renderScale: _renderScale,
            );
          }
          final bytes = await picked.readAsBytes();
          return _ocr.recognizeFromPdfBytes(
            bytes,
            languages: _parsedLanguages,
            recognitionLevel: _recognitionLevel,
            usesLanguageCorrection: _usesLanguageCorrection,
            renderScale: _renderScale,
          );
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
            ? await _ocr.recognizeFromFile(
                path,
                languages: _parsedLanguages,
                recognitionLevel: _recognitionLevel,
                usesLanguageCorrection: _usesLanguageCorrection,
              )
            : await _ocr.recognizeFromBytes(
                bytes,
                languages: _parsedLanguages,
                recognitionLevel: _recognitionLevel,
                usesLanguageCorrection: _usesLanguageCorrection,
              );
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
    } on Object catch (error) {
      stopwatch.stop();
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
      appBar: AppBar(title: const Text('Apple Vision Text Recognition')),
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
            const Text(
              'Built-in test generators',
              style: TextStyle(fontWeight: .w600),
            ),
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
                  onPressed: _isRunning
                      ? null
                      : () => _runSampleImage(fromFile: false),
                  child: const Text('Sample Image (Bytes)'),
                ),
                OutlinedButton(
                  onPressed: _isRunning
                      ? null
                      : () => _runSampleImage(fromFile: true),
                  child: const Text('Sample Image (File)'),
                ),
                OutlinedButton(
                  onPressed: _isRunning
                      ? null
                      : () => _runSamplePdf(fromFile: false),
                  child: const Text('Sample PDF (Bytes)'),
                ),
                OutlinedButton(
                  onPressed: _isRunning
                      ? null
                      : () => _runSamplePdf(fromFile: true),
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
                  child: Text('Run Camera Frame (${_cameraPixelFormat.name})'),
                ),
                for (final format in VisionPixelFormat.values)
                  ChoiceChip(
                    label: Text(format.name),
                    selected: _cameraPixelFormat == format,
                    onSelected: (_) =>
                        setState(() => _cameraPixelFormat = format),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('OCR options', style: TextStyle(fontWeight: .w600)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final level in VisionRecognitionLevel.values)
                  ChoiceChip(
                    label: Text('Level: ${level.name}'),
                    selected: _recognitionLevel == level,
                    onSelected: (_) =>
                        setState(() => _recognitionLevel = level),
                  ),
                FilterChip(
                  label: const Text('Language correction'),
                  selected: _usesLanguageCorrection,
                  onSelected: (value) =>
                      setState(() => _usesLanguageCorrection = value),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _languagesController,
              decoration: const InputDecoration(
                labelText: 'Language hints (optional, comma-separated, e.g. en-US, fr-FR)',
                border: OutlineInputBorder(),
              ),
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
                  child: Text(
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
                '${result.blocks.length} blocks • ${elapsed.inMilliseconds} ms',
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              const Text(
                'Image & bounding boxes',
                style: TextStyle(fontWeight: .w600),
              ),
              FilterChip(
                label: const Text('Show boxes'),
                selected: _showBoundingBoxes,
                onSelected: (value) =>
                    setState(() => _showBoundingBoxes = value),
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
                  if (_showBoundingBoxes)
                    CustomPaint(
                      painter: OcrOverlayPainter(blocks: result.blocks),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _FullTextCard(
            fullText: result.fullText,
            onCopy: result.fullText.isEmpty
                ? null
                : () => _copyText(result.fullText),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < result.blocks.length; i++)
            _BlockCard(index: i + 1, block: result.blocks[i]),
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
          fullText: pages
              .map((p) => '--- Page ${p.pageIndex + 1} ---\n${p.fullText}')
              .join('\n\n'),
          onCopy: pages.isEmpty
              ? null
              : () => _copyText(
                  pages
                      .map(
                        (p) => '--- Page ${p.pageIndex + 1} ---\n${p.fullText}',
                      )
                      .join('\n\n'),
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
                  SelectableText(
                    page.fullText.isEmpty
                        ? '(No text recognized)'
                        : page.fullText,
                  ),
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
              const Text(
                'Recognized text',
                style: TextStyle(fontWeight: .w600),
              ),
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
  required final VisionTextBlock block,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final rect = block.boundingBox;
    final confidencePercent = (block.confidence * 100).toStringAsFixed(0);
    return Card(
      margin: const .only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(child: Text('#$index')),
        title: Text(block.text, style: const TextStyle(fontWeight: .w600)),
        subtitle: Text(
          'Confidence: $confidencePercent% • '
          'Box: (${rect.left.toStringAsFixed(2)}, ${rect.top.toStringAsFixed(2)}, '
          '${rect.width.toStringAsFixed(2)}, ${rect.height.toStringAsFixed(2)})',
        ),
      ),
    );
  }
}
