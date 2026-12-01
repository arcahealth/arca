import 'package:arca/core/document_intelligence/document_intelligence_service.dart';

/// Pure-Dart heuristic parser for labeled and semi-structured clinical fields in OCR text.
abstract final class ClinicalProfileTextParser {
  static final RegExp _nameLabelOnly = RegExp(
    r'^(?:patient\s*name|full\s*name|patient|name)\s*[:\-]?$',
    caseSensitive: false,
  );
  static final RegExp _nameInline = RegExp(
    r'^(?:patient\s*name|full\s*name|patient|name)\s*(?:[:\-]\s*|\s{2,})(.+)$',
    caseSensitive: false,
  );

  static final RegExp _dobLabelOnly = RegExp(
    r'^(?:date\s*of\s*birth|birth\s*date|dob|born)\s*[:\-]?$',
    caseSensitive: false,
  );
  static final RegExp _dobInline = RegExp(
    r'^(?:date\s*of\s*birth|birth\s*date|dob|born)\s*(?:[:\-]\s*|\s+)(.+)$',
    caseSensitive: false,
  );

  static final RegExp _medicationLabelOnly = RegExp(
    r'^(?:current\s*medications?|medications?|prescribed|rx)\s*[:\-]?$',
    caseSensitive: false,
  );
  static final RegExp _medicationInline = RegExp(
    r'^(?:current\s*medications?|medications?|prescribed|rx)\s*(?:[:\-]\s*|\s+)(.+)$',
    caseSensitive: false,
  );

  static final RegExp _allergyLabelOnly = RegExp(
    r'^(?:known\s*allerg(?:y|ies)|allerg(?:y|ies))\s*[:\-]?$',
    caseSensitive: false,
  );
  static final RegExp _allergyInline = RegExp(
    r'^(?:known\s*allerg(?:y|ies)|allerg(?:y|ies))\s*(?:[:\-]\s*|\s+)(.+)$',
    caseSensitive: false,
  );
  static final RegExp _allergicToPattern = RegExp(
    r'\ballergic\s+to\s+([^.;,\n]+)',
    caseSensitive: false,
  );
  static final RegExp _nkdaPattern = RegExp(
    r'\b(?:nkda|no\s+known\s+(?:drug\s+)?allergies)\b',
    caseSensitive: false,
  );

  static final RegExp _dateFallbackPattern = RegExp(
    r'\b(\d{4}-\d{2}-\d{2}|\d{1,2}[/-]\d{1,2}[/-]\d{2,4}|'
    r'(?:jan|feb|mar|apr|may|jun|jul|aug|sep|sept|oct|nov|dec)[a-z]*\s+\d{1,2},?\s+\d{4})\b',
    caseSensitive: false,
  );

  /// Parses [rawText] into [ExtractedProfileData] using inline, multi-line, and phrase patterns.
  static ExtractedProfileData parse(
    String rawText, {
    String? fallbackName,
    String? fallbackDob,
  }) {
    final lines = [
      for (final rawLine in rawText.split(RegExp(r'[\n;]')))
        if (rawLine.trim().isNotEmpty) rawLine.trim(),
    ];

    var name = '';
    var dob = '';
    var medication = '';
    var allergy = '';

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final nextLine = i + 1 < lines.length && !_isAnyLabel(lines[i + 1]) ? lines[i + 1] : null;

      if (name.isEmpty) {
        final extracted = _extractField(line, nextLine, _nameInline, _nameLabelOnly);
        if (extracted != null) {
          name = extracted.value;
          if (extracted.consumedNextLine) {
            i += 1;
          }
          continue;
        }
      }

      if (dob.isEmpty) {
        final extracted = _extractField(line, nextLine, _dobInline, _dobLabelOnly);
        if (extracted != null) {
          dob = extracted.value;
          if (extracted.consumedNextLine) {
            i += 1;
          }
          continue;
        }
      }

      if (medication.isEmpty) {
        final extracted = _extractField(line, nextLine, _medicationInline, _medicationLabelOnly);
        if (extracted != null) {
          medication = extracted.value;
          if (extracted.consumedNextLine) {
            i += 1;
          }
          continue;
        }
      }

      if (allergy.isEmpty) {
        final extracted = _extractField(line, nextLine, _allergyInline, _allergyLabelOnly);
        if (extracted != null) {
          allergy = extracted.value;
          if (extracted.consumedNextLine) {
            i += 1;
          }
          continue;
        }
      }
    }

    if (allergy.isEmpty) {
      final allergicTo = _allergicToPattern.firstMatch(rawText)?.group(1)?.trim();
      if (allergicTo != null && allergicTo.isNotEmpty) {
        allergy = allergicTo;
      } else if (_nkdaPattern.hasMatch(rawText)) {
        allergy = 'No known allergies';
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

  static ({String value, bool consumedNextLine})? _extractField(
    String line,
    String? nextLine,
    RegExp inlinePattern,
    RegExp labelOnlyPattern,
  ) {
    final inlineMatch = inlinePattern.firstMatch(line);
    if (inlineMatch != null) {
      final value = inlineMatch.group(1)?.trim() ?? '';
      if (value.isNotEmpty) {
        return (value: value, consumedNextLine: false);
      }
    }
    if (nextLine != null && labelOnlyPattern.hasMatch(line)) {
      return (value: nextLine, consumedNextLine: true);
    }
    return null;
  }

  static bool _isAnyLabel(String line) =>
      _nameLabelOnly.hasMatch(line) ||
      _nameInline.hasMatch(line) ||
      _dobLabelOnly.hasMatch(line) ||
      _dobInline.hasMatch(line) ||
      _medicationLabelOnly.hasMatch(line) ||
      _medicationInline.hasMatch(line) ||
      _allergyLabelOnly.hasMatch(line) ||
      _allergyInline.hasMatch(line);
}
