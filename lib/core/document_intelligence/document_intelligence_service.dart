import 'dart:typed_data';

/// Structured profile and clinical fields extracted on-device from a document.
final class const ExtractedProfileData({
  final String name = '',
  final String dob = '',
  final String medication = '',
  final String allergy = '',
  final String rawText = '',
}) {
  /// Whether at least one structured profile field was extracted.
  bool get hasAnyField => name.isNotEmpty || dob.isNotEmpty || medication.isNotEmpty || allergy.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExtractedProfileData &&
          name == other.name &&
          dob == other.dob &&
          medication == other.medication &&
          allergy == other.allergy &&
          rawText == other.rawText;

  @override
  int get hashCode => Object.hash(name, dob, medication, allergy, rawText);

  @override
  String toString() => 'ExtractedProfileData(name: $name, dob: $dob, medication: $medication, allergy: $allergy)';
}

/// Contract for on-device document OCR and clinical profile extraction.
abstract interface class DocumentIntelligenceService {
  /// Recognizes text from a local image or PDF at [filePath] and extracts profile fields.
  Future<ExtractedProfileData> extractFromFile(String filePath, {bool isPdf = false});

  /// Recognizes text from encoded image or PDF [bytes] and extracts profile fields.
  Future<ExtractedProfileData> extractFromBytes(Uint8List bytes, {bool isPdf = false});

  /// Extracts structured profile fields from already-recognized [rawText].
  Future<ExtractedProfileData> extractFromText(String rawText);
}
