import 'package:apple_vision_core/apple_vision_core.dart';
import 'package:meta/meta.dart';

import 'src/nsdatadetector_api.g.dart';

export 'package:apple_vision_core/apple_vision_core.dart' show DataDetectorCheckingType, DataDetectorMatch;

/// Client for Apple Foundation `NSDataDetector` via Pigeon Native Interop (Swift FFI).
final class AppleVisionNsDataDetector({
  @visibleForTesting final AppleVisionNsDataDetectorHostApi? api,
}) {
  late final AppleVisionNsDataDetectorHostApi _api = api ?? .createWithNativeInteropApi();

  /// Detects structured entities matching [checkingTypes] within [text].
  ///
  /// Defaults to all supported [DataDetectorCheckingType] values.
  Future<List<DataDetectorMatch>> detectMatches(
    String text, {
    Iterable<DataDetectorCheckingType> checkingTypes = DataDetectorCheckingType.values,
  }) async {
    final typeNames = {for (final type in checkingTypes) type.name}.toList();
    if (text.isEmpty || typeNames.isEmpty) {
      return const [];
    }

    final rawMatches = await _api.detectMatches(text, typeNames);
    return [for (final match in rawMatches) _mapMatch(match)];
  }

  DataDetectorMatch _mapMatch(NsDataDetectorMatch match) => DataDetectorMatch(
    text: match.text,
    type: _parseCheckingType(match.type),
    startOffset: match.startOffset,
    endOffset: match.endOffset,
    isoDate: match.isoDate,
    url: match.url,
    phoneNumber: match.phoneNumber,
  );

  DataDetectorCheckingType _parseCheckingType(String rawType) => switch (rawType) {
    'date' => .date,
    'address' => .address,
    'link' => .link,
    'phoneNumber' => .phoneNumber,
    'transitInformation' => .transitInformation,
    _ => throw FormatException(
      'Unsupported NSDataDetector checking type: $rawType',
    ),
  };
}
