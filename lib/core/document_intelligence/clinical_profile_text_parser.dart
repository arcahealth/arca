import 'package:arca/core/document_intelligence/document_intelligence_service.dart';

/// Pure-Dart heuristic parser for labeled clinical profile fields in OCR text.
abstract final class ClinicalProfileTextParser {
  static final RegExp _nameLinePattern = RegExp(
    r'^(?:patient\s*name|full\s*name|patient|name)\s*[:\-]\s*(.+)$',
    caseSensitive: false,
  );
  static final RegExp _dobLinePattern = RegExp(
    r'^(?:date\s*of\s*birth|birth\s*date|dob|born)\s*[:\-]\s*(.+)$',
    caseSensitive: false,
  );
  static final RegExp _medicationLinePattern = RegExp(
    r'^(?:current\s*medications?|medications?|prescribed|rx)\s*[:\-]\s*(.+)$',
    caseSensitive: false,
  );
  static final RegExp _allergyLinePattern = RegExp(
    r'^(?:known\s*allerg(?:y|ies)|allerg(?:y|ies))\s*[:\-]\s*(.+)$',
    caseSensitive: false,
  );
  static final RegExp _dateFallbackPattern = RegExp(
    r'\b(\d{4}-\d{2}-\d{2}|\d{1,2}[/-]\d{1,2}[/-]\d{2,4})\b',
  );

  /// Parses [rawText] into [ExtractedProfileData] using labeled line patterns.
  static ExtractedProfileData parse(
    String rawText, {
    String? fallbackName,
    String? fallbackDob,
  }) {
    var name = '';
    var dob = '';
    var medication = '';
    var allergy = '';

    for (final rawLine in rawText.split(RegExp(r'[\n;]'))) {
      final line = rawLine.trim();
      if (line.isEmpty) {
        continue;
      }

      if (name.isEmpty) {
        final match = _nameLinePattern.firstMatch(line);
        if (match != null) {
          name = match.group(1)?.trim() ?? '';
          continue;
        }
      }

      if (dob.isEmpty) {
        final match = _dobLinePattern.firstMatch(line);
        if (match != null) {
          dob = match.group(1)?.trim() ?? '';
          continue;
        }
      }

      if (medication.isEmpty) {
        final match = _medicationLinePattern.firstMatch(line);
        if (match != null) {
          medication = match.group(1)?.trim() ?? '';
          continue;
        }
      }

      if (allergy.isEmpty) {
        final match = _allergyLinePattern.firstMatch(line);
        if (match != null) {
          allergy = match.group(1)?.trim() ?? '';
          continue;
        }
      }
    }

    if (name.isEmpty && fallbackName != null && fallbackName.trim().isNotEmpty) {
      name = fallbackName.trim();
    }

    if (dob.isEmpty) {
      if (fallbackDob != null && fallbackDob.trim().isNotEmpty) {
        dob = fallbackDob.trim();
      } else {
        dob = _dateFallbackPattern.firstMatch(rawText)?.group(1) ?? '';
      }
    }

    return ExtractedProfileData(
      name: name,
      dob: dob,
      medication: medication,
      allergy: allergy,
      rawText: rawText,
    );
  }
}
