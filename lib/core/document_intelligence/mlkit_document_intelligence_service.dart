import 'dart:typed_data';

import 'package:arca/core/document_intelligence/clinical_profile_text_parser.dart';
import 'package:arca/core/document_intelligence/document_intelligence_service.dart';
import 'package:mlkit_entity_extraction/mlkit_entity_extraction.dart';
import 'package:mlkit_text_recognition/mlkit_text_recognition.dart';

/// Android on-device [DocumentIntelligenceService] backed by Google ML Kit
/// Text Recognition and Entity Extraction.
final class MlkitDocumentIntelligenceService implements DocumentIntelligenceService {
  MlkitDocumentIntelligenceService({
    MlkitTextRecognizer? textRecognizer,
    MlkitEntityExtractor? entityExtractor,
  }) : _textRecognizer = textRecognizer ?? MlkitTextRecognizer(),
       _entityExtractor = entityExtractor ?? MlkitEntityExtractor();

  final MlkitTextRecognizer _textRecognizer;
  final MlkitEntityExtractor _entityExtractor;

  @override
  Future<ExtractedProfileData> extractFromFile(String filePath, {bool isPdf = false}) async {
    final fullText = isPdf
        ? (await _textRecognizer.recognizeFromPdfFile(filePath)).map((page) => page.fullText).join('\n')
        : (await _textRecognizer.recognizeFromFile(filePath)).fullText;
    return extractFromText(fullText);
  }

  @override
  Future<ExtractedProfileData> extractFromBytes(Uint8List bytes, {bool isPdf = false}) async {
    final fullText = isPdf
        ? (await _textRecognizer.recognizeFromPdfBytes(bytes)).map((page) => page.fullText).join('\n')
        : (await _textRecognizer.recognizeFromBytes(bytes)).fullText;
    return extractFromText(fullText);
  }

  @override
  Future<ExtractedProfileData> extractFromText(String rawText) async {
    if (rawText.trim().isEmpty) {
      return ExtractedProfileData(rawText: rawText);
    }

    String? detectedDate;
    // Stay strictly offline: only invoke entity extraction if the local model is already present.
    if (await _entityExtractor.isModelDownloaded()) {
      final entities = await _entityExtractor.extractEntities(rawText);
      final dateEntity = entities.where((entity) => entity.type == .dateTime).firstOrNull;
      if (dateEntity != null) {
        detectedDate = _formatTimestamp(dateEntity.timestampMillis) ?? dateEntity.text;
      }
    }

    return ClinicalProfileTextParser.parse(
      rawText,
      fallbackDob: detectedDate,
    );
  }

  static String? _formatTimestamp(int? timestampMillis) {
    if (timestampMillis == null) {
      return null;
    }
    final date = DateTime.fromMillisecondsSinceEpoch(timestampMillis, isUtc: true);
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
