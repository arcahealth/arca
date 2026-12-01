import 'dart:typed_data';

import 'package:apple_vision_nltagger/apple_vision_nltagger.dart';
import 'package:apple_vision_nsdatadetector/apple_vision_nsdatadetector.dart';
import 'package:apple_vision_text_recognition/apple_vision_text_recognition.dart';
import 'package:arca/core/document_intelligence/clinical_profile_text_parser.dart';
import 'package:arca/core/document_intelligence/document_intelligence_service.dart';

/// iOS on-device [DocumentIntelligenceService] backed by Apple Vision,
/// NaturalLanguage (`NLTagger`), and Foundation (`NSDataDetector`).
final class AppleVisionDocumentIntelligenceService implements DocumentIntelligenceService {
  AppleVisionDocumentIntelligenceService({
    AppleVisionTextRecognition? textRecognition,
    AppleVisionNlTagger? nlTagger,
    AppleVisionNsDataDetector? dataDetector,
  }) : _textRecognition = textRecognition ?? AppleVisionTextRecognition(),
       _nlTagger = nlTagger ?? AppleVisionNlTagger(),
       _dataDetector = dataDetector ?? AppleVisionNsDataDetector();

  final AppleVisionTextRecognition _textRecognition;
  final AppleVisionNlTagger _nlTagger;
  final AppleVisionNsDataDetector _dataDetector;

  @override
  Future<ExtractedProfileData> extractFromFile(String filePath, {bool isPdf = false}) async {
    final fullText = isPdf
        ? (await _textRecognition.recognizeFromPdfFile(filePath)).map((page) => page.fullText).join('\n')
        : (await _textRecognition.recognizeFromFile(filePath)).fullText;
    return extractFromText(fullText);
  }

  @override
  Future<ExtractedProfileData> extractFromBytes(Uint8List bytes, {bool isPdf = false}) async {
    final fullText = isPdf
        ? (await _textRecognition.recognizeFromPdfBytes(bytes)).map((page) => page.fullText).join('\n')
        : (await _textRecognition.recognizeFromBytes(bytes)).fullText;
    return extractFromText(fullText);
  }

  @override
  Future<ExtractedProfileData> extractFromText(String rawText) async {
    if (rawText.trim().isEmpty) {
      return ExtractedProfileData(rawText: rawText);
    }

    final tags = await _nlTagger.tagText(
      rawText,
      schemes: const [.nameType],
      joinNames: true,
    );
    final personName = tags
        .where((tag) => tag.tag == 'PersonalName' && tag.text.trim().isNotEmpty)
        .map((tag) => tag.text.trim())
        .firstOrNull;

    final matches = await _dataDetector.detectMatches(
      rawText,
      checkingTypes: const [.date],
    );
    final firstDate = matches.map((match) => _normalizeIsoDate(match.isoDate) ?? match.text).firstOrNull;

    return ClinicalProfileTextParser.parse(
      rawText,
      fallbackName: personName,
      fallbackDob: firstDate,
    );
  }

  static String? _normalizeIsoDate(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) {
      return null;
    }
    final datePart = isoDate.split('T').first;
    return datePart.isNotEmpty ? datePart : isoDate;
  }
}
