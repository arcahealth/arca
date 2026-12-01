import 'package:arca/core/storage/storage.dart';

/// Persistence keys for the Settings feature.
abstract final class SettingsStorageKeys {
  static const weightUnit = StorageKey<String>('arca_settings_weight_unit');
  static const temperatureUnit = StorageKey<String>('arca_settings_temperature_unit');
  static const glucoseUnit = StorageKey<String>('arca_settings_glucose_unit');
}
