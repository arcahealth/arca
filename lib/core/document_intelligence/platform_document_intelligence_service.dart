import 'package:arca/core/document_intelligence/apple_vision_document_intelligence_service.dart';
import 'package:arca/core/document_intelligence/clinical_profile_text_parser.dart';
import 'package:arca/core/document_intelligence/document_intelligence_service.dart';
import 'package:arca/core/document_intelligence/mlkit_document_intelligence_service.dart';
import 'package:flutter/foundation.dart';

/// Selects the native on-device [DocumentIntelligenceService] for the current OS.
final class PlatformDocumentIntelligenceService implements DocumentIntelligenceService {
  PlatformDocumentIntelligenceService({
    TargetPlatform? targetPlatform,
    this.iosService,
    this.androidService,
  }) : _targetPlatform = targetPlatform ?? defaultTargetPlatform;

  final TargetPlatform _targetPlatform;
  final DocumentIntelligenceService? iosService;
  final DocumentIntelligenceService? androidService;

  late final DocumentIntelligenceService _delegate = switch (_targetPlatform) {
    .iOS => iosService ?? AppleVisionDocumentIntelligenceService(),
    .android => androidService ?? MlkitDocumentIntelligenceService(),
    _ => const _UnsupportedDocumentIntelligenceService(),
  };

  @override
  Future<ExtractedProfileData> extractFromFile(String filePath, {bool isPdf = false}) =>
      _delegate.extractFromFile(filePath, isPdf: isPdf);

  @override
  Future<ExtractedProfileData> extractFromBytes(Uint8List bytes, {bool isPdf = false}) =>
      _delegate.extractFromBytes(bytes, isPdf: isPdf);

  @override
  Future<ExtractedProfileData> extractFromText(String rawText) => _delegate.extractFromText(rawText);
}

final class const _UnsupportedDocumentIntelligenceService() implements DocumentIntelligenceService {
  @override
  Future<ExtractedProfileData> extractFromFile(String filePath, {bool isPdf = false}) =>
      throw UnsupportedError('On-device document OCR is supported only on iOS and Android.');

  @override
  Future<ExtractedProfileData> extractFromBytes(Uint8List bytes, {bool isPdf = false}) =>
      throw UnsupportedError('On-device document OCR is supported only on iOS and Android.');

  @override
  Future<ExtractedProfileData> extractFromText(String rawText) async => ClinicalProfileTextParser.parse(rawText);
}
