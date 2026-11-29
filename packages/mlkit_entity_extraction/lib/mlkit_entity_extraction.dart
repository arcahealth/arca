/// Android-only Google ML Kit Entity Extraction plugin via Pigeon Native Interop (JNI).
library;

import 'package:meta/meta.dart';
import 'package:mlkit_core/mlkit_core.dart';

import 'src/entity_extraction_api.g.dart';

export 'package:mlkit_core/mlkit_core.dart' show MlkitEntityMatch, MlkitEntityType;

/// Extracts structured entities from text on Android using Google ML Kit Entity Extraction.
///
/// Communicates with the Android host implementation directly over Pigeon JNI Native Interop
/// without a `MethodChannel`. Safe to instantiate before native calls because the JNI binding
/// is resolved lazily on first use.
final class MlkitEntityExtractor({
  /// Default BCP-47 language tag used for model management and entity extraction (e.g. `'en'`).
  final String languageTag = 'en',
  @visibleForTesting MlkitEntityExtractionHostApi? hostApi,
}) {
  final MlkitEntityExtractionHostApi? _hostApi = hostApi;
  late final MlkitEntityExtractionHostApi _api = _hostApi ?? MlkitEntityExtractionHostApi.createWithNativeInteropApi();

  /// Returns `true` if the on-device entity extraction model for [languageTag] (or [this.languageTag])
  /// is already downloaded.
  Future<bool> isModelDownloaded({String? languageTag}) => _api.isModelDownloaded(languageTag ?? this.languageTag);

  /// Downloads the on-device entity extraction model for [languageTag] (or [this.languageTag]) if needed.
  ///
  /// When [requireWifi] is `true` (default), ML Kit waits for an unmetered Wi-Fi connection.
  Future<void> downloadModel({String? languageTag, bool requireWifi = true}) =>
      _api.downloadModel(languageTag ?? this.languageTag, requireWifi);

  /// Deletes the downloaded on-device entity extraction model for [languageTag] (or [this.languageTag]).
  Future<void> deleteModel({String? languageTag}) => _api.deleteModel(languageTag ?? this.languageTag);

  /// Extracts all recognized entities from [text] using the model for [languageTag] (or [this.languageTag]).
  ///
  /// Returns an empty list immediately when [text] is empty.
  Future<List<MlkitEntityMatch>> extractEntities(String text, {String? languageTag}) async {
    if (text.isEmpty) {
      return const [];
    }
    final entities = await _api.extractEntities(text, languageTag ?? this.languageTag);
    return entities.map(_mapEntity).toList(growable: false);
  }

  static MlkitEntityMatch _mapEntity(ExtractedEntity entity) => MlkitEntityMatch(
    text: entity.text,
    type: switch (entity.type) {
      .address => .address,
      .dateTime => .dateTime,
      .email => .email,
      .flightNumber => .flightNumber,
      .iban => .iban,
      .isbn => .isbn,
      .money => .money,
      .paymentCard => .paymentCard,
      .phone => .phone,
      .trackingNumber => .trackingNumber,
      .url => .url,
      .unknown => .unknown,
    },
    startOffset: entity.startOffset,
    endOffset: entity.endOffset,
    rawValue: entity.rawValue,
    timestampMillis: entity.timestampMillis,
  );
}
