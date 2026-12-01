import 'dart:typed_data';

import 'package:arca/core/document_intelligence/document_intelligence.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Events dispatched by the onboarding document scan UI.
sealed class const OnboardingExtractionEvent();

final class const OnboardingDocumentFileRequested({
  required final String filePath,
  final bool isPdf = false,
}) extends OnboardingExtractionEvent;

final class const OnboardingDocumentBytesRequested({
  required final Uint8List bytes,
  final bool isPdf = false,
}) extends OnboardingExtractionEvent;

final class const OnboardingTextExtractionRequested(final String rawText) extends OnboardingExtractionEvent;

final class const OnboardingExtractionReset() extends OnboardingExtractionEvent;

/// States emitted during on-device onboarding document extraction.
sealed class const OnboardingExtractionState();

final class const OnboardingExtractionIdle() extends OnboardingExtractionState;

final class const OnboardingExtractionProcessing() extends OnboardingExtractionState;

final class const OnboardingExtractionSuccess(final ExtractedProfileData profile) extends OnboardingExtractionState {
  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is OnboardingExtractionSuccess && profile == other.profile;

  @override
  int get hashCode => profile.hashCode;
}

final class const OnboardingExtractionFailure(final String message) extends OnboardingExtractionState {
  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is OnboardingExtractionFailure && message == other.message;

  @override
  int get hashCode => message.hashCode;
}

/// Coordinates on-device OCR and clinical profile extraction for onboarding.
final class OnboardingExtractionBloc extends Bloc<OnboardingExtractionEvent, OnboardingExtractionState> {
  OnboardingExtractionBloc(this._documentService) : super(const OnboardingExtractionIdle()) {
    on<OnboardingDocumentFileRequested>(_onFileRequested);
    on<OnboardingDocumentBytesRequested>(_onBytesRequested);
    on<OnboardingTextExtractionRequested>(_onTextRequested);
    on<OnboardingExtractionReset>((_, emit) => emit(const OnboardingExtractionIdle()));
  }

  final DocumentIntelligenceService _documentService;

  Future<void> _onFileRequested(
    OnboardingDocumentFileRequested event,
    Emitter<OnboardingExtractionState> emit,
  ) => _runExtraction(
    emit,
    () => _documentService.extractFromFile(event.filePath, isPdf: event.isPdf),
  );

  Future<void> _onBytesRequested(
    OnboardingDocumentBytesRequested event,
    Emitter<OnboardingExtractionState> emit,
  ) => _runExtraction(
    emit,
    () => _documentService.extractFromBytes(event.bytes, isPdf: event.isPdf),
  );

  Future<void> _onTextRequested(
    OnboardingTextExtractionRequested event,
    Emitter<OnboardingExtractionState> emit,
  ) => _runExtraction(
    emit,
    () => _documentService.extractFromText(event.rawText),
  );

  Future<void> _runExtraction(
    Emitter<OnboardingExtractionState> emit,
    Future<ExtractedProfileData> Function() task,
  ) async {
    emit(const OnboardingExtractionProcessing());
    try {
      final profile = await task();
      emit(OnboardingExtractionSuccess(profile));
    } on Object catch (error) {
      emit(OnboardingExtractionFailure(error.toString()));
    }
  }
}
