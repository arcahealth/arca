import 'package:arca/core/storage/storage.dart';

/// User-selectable color theme mode.
enum AppThemeMode { system, light, dark }

/// Scoped key-value handles for shared application settings.
final class SettingsStorage(KeyValueStorage storage) {
  this : _storage = storage.scoped('settings');

  final KeyValueStorage _storage;

  /// Preferred color theme mode (`settings.theme_mode`).
  late final KeyValueStorageEntry<AppThemeMode> themeMode = _storage.entry(
    'theme_mode',
    encode: (mode) => mode.name,
    decode: (raw) => AppThemeMode.values.asNameMap()[raw] ?? .system,
  );

  /// Whether tactile haptic feedback is enabled (`settings.haptics`).
  late final KeyValueStorageEntry<bool> haptics = _storage.boolEntry('haptics');

  /// Whether animations should be reduced (`settings.reduce_motion`).
  late final KeyValueStorageEntry<bool> reduceMotion = _storage.boolEntry('reduce_motion');

  /// Whether usage analytics are enabled (`settings.analytics`).
  late final KeyValueStorageEntry<bool> analytics = _storage.boolEntry('analytics');
}
