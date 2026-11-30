import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:native_pdf_renderer/native_pdf_renderer.dart';

import 'sample_pdf.dart';

void main() {
  runApp(const NativePdfRendererExampleApp());
}

/// Interactive demo app for [NativePdfRenderer].
class NativePdfRendererExampleApp extends StatelessWidget {
  /// Creates the example application.
  const NativePdfRendererExampleApp({super.key, this.renderer});

  /// Optional renderer instance for testing.
  final NativePdfRenderer? renderer;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Native PDF Renderer Demo',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1E5F74),
        useMaterial3: true,
      ),
      home: PdfPreviewPage(renderer: renderer ?? NativePdfRenderer()),
    );
  }
}

/// Interactive PDF page renderer screen.
class PdfPreviewPage extends StatefulWidget {
  /// Creates the preview screen.
  const PdfPreviewPage({super.key, required this.renderer});

  /// Renderer used to open and rasterize PDFs.
  final NativePdfRenderer renderer;

  @override
  State<PdfPreviewPage> createState() => _PdfPreviewPageState();
}

class _PdfPreviewPageState extends State<PdfPreviewPage> {
  NativePdfDocument? _document;
  PdfRenderedPage? _renderedPage;
  String _documentLabel = 'No PDF loaded';
  int _currentPageIndex = 0;
  double _renderScale = 2.0;
  Duration? _lastRenderDuration;
  bool _isBusy = false;
  String? _errorMessage;

  @override
  void dispose() {
    final doc = _document;
    _document = null;
    if (doc != null) {
      unawaited(doc.close());
    }
    super.dispose();
  }

  Future<void> _loadSamplePdf() async {
    final bytes = buildSamplePdfBytes([
      [
        'Arca Native PDF Renderer',
        'Page 1 of 2 - Sample Medical Lab Summary',
        'Patient: Sample Profile',
        'Hemoglobin A1c: 5.4% (Normal)',
        'Rendered natively via PDFKit / PdfRenderer.',
      ],
      [
        'Arca Native PDF Renderer',
        'Page 2 of 2 - Prescription & Notes',
        'Vitamin D3 2000 IU daily',
        'Follow-up in 6 months',
        'Zero network calls, zero bundled C++ PDFium.',
      ],
    ]);
    await _openBytes(bytes, label: 'Sample 2-page PDF');
  }

  Future<void> _pickPdfFile() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (!mounted || picked == null) {
      return;
    }
    final path = picked.path;
    if (path != null && path.isNotEmpty) {
      await _openFile(path, label: picked.name);
      return;
    }
    final bytes = await picked.readAsBytes();
    await _openBytes(bytes, label: picked.name);
  }

  Future<void> _openFile(String path, {required String label}) async {
    await _replaceDocument(
      label: label,
      opener: () => widget.renderer.openFile(path),
    );
  }

  Future<void> _openBytes(Uint8List bytes, {required String label}) async {
    await _replaceDocument(
      label: label,
      opener: () => widget.renderer.openBytes(bytes),
    );
  }

  Future<void> _replaceDocument({
    required String label,
    required Future<NativePdfDocument> Function() opener,
  }) async {
    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });

    final previous = _document;
    _document = null;
    if (previous != null) {
      await previous.close();
    }

    try {
      final doc = await opener();
      if (!mounted) {
        await doc.close();
        return;
      }
      _document = doc;
      _documentLabel = label;
      _currentPageIndex = 0;
      await _renderCurrentPage();
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _renderedPage = null;
        _errorMessage = error.toString();
        _isBusy = false;
      });
    }
  }

  Future<void> _renderCurrentPage() async {
    final doc = _document;
    if (doc == null || doc.pageCount == 0) {
      setState(() {
        _renderedPage = null;
        _isBusy = false;
      });
      return;
    }

    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });

    final stopwatch = Stopwatch()..start();
    try {
      final rendered = await doc.renderPage(
        _currentPageIndex,
        renderScale: _renderScale,
      );
      stopwatch.stop();
      if (!mounted) {
        return;
      }
      setState(() {
        _renderedPage = rendered;
        _lastRenderDuration = stopwatch.elapsed;
        _isBusy = false;
      });
    } catch (error) {
      stopwatch.stop();
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.toString();
        _isBusy = false;
      });
    }
  }

  Future<void> _goToPage(int index) async {
    final doc = _document;
    if (doc == null || index < 0 || index >= doc.pageCount) {
      return;
    }
    _currentPageIndex = index;
    await _renderCurrentPage();
  }

  @override
  Widget build(BuildContext context) {
    final doc = _document;
    final page = _renderedPage;
    final canPrev = !_isBusy && doc != null && _currentPageIndex > 0;
    final canNext =
        !_isBusy && doc != null && _currentPageIndex + 1 < doc.pageCount;

    return Scaffold(
      appBar: AppBar(title: const Text('Native PDF Renderer')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: .stretch,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  FilledButton(
                    onPressed: _isBusy ? null : _loadSamplePdf,
                    child: const Text('Load Sample PDF'),
                  ),
                  OutlinedButton(
                    onPressed: _isBusy ? null : _pickPdfFile,
                    child: const Text('Pick PDF File'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                doc == null
                    ? _documentLabel
                    : '$_documentLabel • Page ${_currentPageIndex + 1} of ${doc.pageCount}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              if (page != null)
                Text(
                  '${page.width}×${page.height} px • ${(page.bytes.lengthInBytes / 1024).toStringAsFixed(1)} KB'
                  '${_lastRenderDuration != null ? ' • ${_lastRenderDuration!.inMilliseconds} ms' : ''}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              Row(
                children: [
                  Text('Scale ${_renderScale.toStringAsFixed(1)}×'),
                  Expanded(
                    child: Slider(
                      value: _renderScale,
                      min: 1.0,
                      max: 3.0,
                      divisions: 4,
                      label: '${_renderScale.toStringAsFixed(1)}×',
                      onChanged: _isBusy
                          ? null
                          : (value) {
                              setState(() {
                                _renderScale = value;
                              });
                            },
                      onChangeEnd: _document == null
                          ? null
                          : (_) => _renderCurrentPage(),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Previous page',
                    onPressed: canPrev
                        ? () => _goToPage(_currentPageIndex - 1)
                        : null,
                    icon: const Text('‹'),
                  ),
                  IconButton(
                    tooltip: 'Next page',
                    onPressed: canNext
                        ? () => _goToPage(_currentPageIndex + 1)
                        : null,
                    icon: const Text('›'),
                  ),
                ],
              ),
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: switch ((_isBusy, page)) {
                    (true, null) => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    (_, final PdfRenderedPage rendered) => InteractiveViewer(
                      minScale: 0.5,
                      maxScale: 4.0,
                      child: Center(
                        child: Image.memory(
                          rendered.bytes,
                          fit: .contain,
                          gaplessPlayback: true,
                        ),
                      ),
                    ),
                    _ => const Center(
                      child: Text(
                        'Tap "Load Sample PDF" or "Pick PDF File" to preview pages.',
                      ),
                    ),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
