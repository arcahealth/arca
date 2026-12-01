import 'dart:typed_data';

import 'package:flutter/widget_previews.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import 'package:arca_ui/arca_ui.dart';
import 'package:arca/core/document_intelligence/document_intelligence.dart';
import 'package:arca/core/widgets/widgets.dart';
import 'package:arca/features/onboarding/presentation/bloc/onboarding_extraction_bloc.dart';

/// Onboarding screen for scanning a medical document or pasting clinical text on-device.
class const DocumentScanScreen({
  required final ValueChanged<ExtractedProfileData> onExtracted,
  required final VoidCallback onManualEntry,
  super.key,
  final VoidCallback? onBack,
  final Future<String?> Function()? onCapturePhoto,
  final Future<String?> Function()? onPickImage,
  final Future<String?> Function()? onPickPdf,
}) extends StatefulWidget {
  @override
  State<DocumentScanScreen> createState() => _DocumentScanScreenState();
}

class _DocumentScanScreenState extends State<DocumentScanScreen> {
  late final TextEditingController _inputController;

  @override
  void initState() {
    super.initState();
    _inputController = TextEditingController();
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  Future<void> _pickAndExtract(
    Future<String?> Function() picker, {
    required bool isPdf,
  }) async {
    final path = await picker();
    if (!mounted || path == null || path.trim().isEmpty) {
      return;
    }
    context.read<OnboardingExtractionBloc>().add(
      OnboardingDocumentFileRequested(filePath: path.trim(), isPdf: isPdf),
    );
  }

  void _extractFromInput() {
    final input = _inputController.text.trim();
    if (input.isEmpty) {
      return;
    }

    final bloc = context.read<OnboardingExtractionBloc>();
    final lower = input.toLowerCase();
    final looksLikeFilePath =
        input.startsWith('/') ||
        lower.endsWith('.pdf') ||
        lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg');

    if (looksLikeFilePath) {
      bloc.add(
        OnboardingDocumentFileRequested(
          filePath: input,
          isPdf: lower.endsWith('.pdf'),
        ),
      );
    } else {
      bloc.add(OnboardingTextExtractionRequested(input));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<OnboardingExtractionBloc, OnboardingExtractionState>(
      listener: (context, state) {
        if (state case OnboardingExtractionSuccess(:final profile)) {
          widget.onExtracted(profile);
        }
      },
      child: ArcaScaffold(
        bottomBar: ArcaBottomBar(
          leading: NullableBuilder(
            widget.onBack,
            builder: (context, back) => ArcaButton(
              label: 'Back',
              leadingIcon: const PhosphorIcon(
                PhosphorIconsBold.arrowLeft,
                size: 18,
              ),
              variant: .secondary,
              semanticsLabel: 'Go back',
              onPressed: back,
            ),
          ),
          trailing: ArcaButton(
            label: 'Enter Manually',
            trailingIcon: const PhosphorIcon(
              PhosphorIconsBold.pencilSimple,
              size: 18,
            ),
            variant: .secondary,
            semanticsLabel: 'Enter profile details manually',
            onPressed: widget.onManualEntry,
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: ArcaSpacing.lg,
              vertical: ArcaSpacing.xl,
            ),
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Text(
                      'ARCA',
                      style: ArcaTypography.label.copyWith(
                        color: ArcaColors.textPrimary,
                      ),
                    ),
                    Text(
                      'DOCUMENT SCAN',
                      style: ArcaTypography.label.copyWith(
                        color: ArcaColors.textMuted,
                      ),
                    ),
                  ],
                ),
                const ArcaDivider(
                  margin: EdgeInsets.symmetric(vertical: ArcaSpacing.md),
                ),
                const Text('Scan Medical Record', style: ArcaTypography.display),
                const SizedBox(height: ArcaSpacing.xs),
                Text(
                  'Extract your name, date of birth, medications, and allergies on-device using native OS Vision and ML Kit.',
                  style: ArcaTypography.bodyLarge.copyWith(
                    color: ArcaColors.textSecondary,
                  ),
                ),
                const SizedBox(height: ArcaSpacing.xl),
                BlocBuilder<OnboardingExtractionBloc, OnboardingExtractionState>(
                  builder: (context, state) {
                    final isProcessing = state is OnboardingExtractionProcessing;

                    return Column(
                      crossAxisAlignment: .stretch,
                      children: [
                        if (widget.onCapturePhoto != null) ...[
                          ArcaButton(
                            label: 'Take Photo',
                            leadingIcon: const PhosphorIcon(
                              PhosphorIconsBold.camera,
                              size: 18,
                            ),
                            variant: .primary,
                            semanticsLabel: 'Take photo of medical document',
                            onPressed: isProcessing
                                ? null
                                : () => _pickAndExtract(
                                    widget.onCapturePhoto!,
                                    isPdf: false,
                                  ),
                          ),
                          const SizedBox(height: ArcaSpacing.sm),
                        ],
                        if (widget.onPickImage != null) ...[
                          ArcaButton(
                            label: 'Scan Image',
                            leadingIcon: const PhosphorIcon(
                              PhosphorIconsBold.image,
                              size: 18,
                            ),
                            variant: widget.onCapturePhoto == null ? .primary : .secondary,
                            semanticsLabel: 'Scan medical document image',
                            onPressed: isProcessing
                                ? null
                                : () => _pickAndExtract(
                                    widget.onPickImage!,
                                    isPdf: false,
                                  ),
                          ),
                          const SizedBox(height: ArcaSpacing.sm),
                        ],
                        if (widget.onPickPdf != null) ...[
                          ArcaButton(
                            label: 'Import PDF',
                            leadingIcon: const PhosphorIcon(
                              PhosphorIconsBold.filePdf,
                              size: 18,
                            ),
                            variant: .secondary,
                            semanticsLabel: 'Import medical PDF document',
                            onPressed: isProcessing
                                ? null
                                : () => _pickAndExtract(
                                    widget.onPickPdf!,
                                    isPdf: true,
                                  ),
                          ),
                          const SizedBox(height: ArcaSpacing.lg),
                        ],
                        ArcaTextField(
                          controller: _inputController,
                          label: 'DOCUMENT PATH OR CLINICAL TEXT',
                          hintText: 'e.g. Name: Alex Morgan, DOB: 1988-04-12',
                        ),
                        const SizedBox(height: ArcaSpacing.md),
                        ArcaButton(
                          label: isProcessing ? 'Extracting On-Device...' : 'Extract On-Device',
                          trailingIcon: const PhosphorIcon(
                            PhosphorIconsBold.sparkle,
                            size: 18,
                          ),
                          variant: .primary,
                          semanticsLabel: 'Extract profile fields on-device',
                          onPressed: isProcessing ? null : _extractFromInput,
                        ),
                        if (state case OnboardingExtractionFailure(:final message)) ...[
                          const SizedBox(height: ArcaSpacing.md),
                          ArcaCard(
                            padding: const EdgeInsets.all(ArcaSpacing.md),
                            child: Column(
                              crossAxisAlignment: .start,
                              children: [
                                const ArcaBadge(label: 'Extraction Error', variant: .warning),
                                const SizedBox(height: ArcaSpacing.xs),
                                Text(
                                  message,
                                  style: ArcaTypography.bodyMedium.copyWith(
                                    color: ArcaColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

@Preview(
  name: 'Document Scan Screen',
  group: 'Onboarding',
  size: PreviewSizes.phone,
)
Widget previewDocumentScanScreen() => Directionality(
  textDirection: .ltr,
  child: BlocProvider(
    create: (_) => OnboardingExtractionBloc(const _PreviewDocumentIntelligenceService()),
    child: DocumentScanScreen(
      onExtracted: (_) {},
      onManualEntry: () {},
      onBack: () {},
      onCapturePhoto: () async => null,
      onPickImage: () async => null,
      onPickPdf: () async => null,
    ),
  ),
);

final class const _PreviewDocumentIntelligenceService() implements DocumentIntelligenceService {
  @override
  Future<ExtractedProfileData> extractFromBytes(Uint8List bytes, {bool isPdf = false}) async =>
      const ExtractedProfileData();

  @override
  Future<ExtractedProfileData> extractFromFile(String filePath, {bool isPdf = false}) async =>
      const ExtractedProfileData();

  @override
  Future<ExtractedProfileData> extractFromText(String rawText) async => const ExtractedProfileData();
}
