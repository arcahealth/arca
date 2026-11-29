import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Inventory of persisted key-value storage keys.
enum StorageKey {
  hasOnboarded('has_onboarded');

  const StorageKey(this.key);

  /// Backing key in platform key-value storage.
  final String key;
}

/// Reactive key-value store for lightweight application flags, settings, and UI state.
abstract interface class KeyValueStore {
  /// Broadcast stream emitting a [StorageKey] whenever its stored value changes or is removed.
  Stream<StorageKey> get changes;

  Future<bool?> getBool(StorageKey key);
  Future<void> setBool(StorageKey key, bool value);

  Future<int?> getInt(StorageKey key);
  Future<void> setInt(StorageKey key, int value);

  Future<double?> getDouble(StorageKey key);
  Future<void> setDouble(StorageKey key, double value);

  Future<String?> getString(StorageKey key);
  Future<void> setString(StorageKey key, String value);

  Future<List<String>?> getStringList(StorageKey key);
  Future<void> setStringList(StorageKey key, List<String> value);

  Future<Map<String, Object?>?> getJson(StorageKey key);
  Future<void> setJson(StorageKey key, Map<String, Object?> value);

  Future<void> remove(StorageKey key);

  /// Releases resources held by the reactive stream controller.
  Future<void> close();
}

/// [SharedPreferencesAsync]-backed implementation of [KeyValueStore].
final class SharedPrefsStore([SharedPreferencesAsync? prefs]) implements KeyValueStore {
  this : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;
  final StreamController<StorageKey> _changes = StreamController<StorageKey>.broadcast();

  @override
  Stream<StorageKey> get changes => _changes.stream;

  void _notify(StorageKey key) {
    if (!_changes.isClosed) {
      _changes.add(key);
    }
  }

  @override
  Future<bool?> getBool(StorageKey key) => _prefs.getBool(key.key);

  @override
  Future<void> setBool(StorageKey key, bool value) async {
    await _prefs.setBool(key.key, value);
    _notify(key);
  }

  @override
  Future<int?> getInt(StorageKey key) => _prefs.getInt(key.key);

  @override
  Future<void> setInt(StorageKey key, int value) async {
    await _prefs.setInt(key.key, value);
    _notify(key);
  }

  @override
  Future<double?> getDouble(StorageKey key) => _prefs.getDouble(key.key);

  @override
  Future<void> setDouble(StorageKey key, double value) async {
    await _prefs.setDouble(key.key, value);
    _notify(key);
  }

  @override
  Future<String?> getString(StorageKey key) => _prefs.getString(key.key);

  @override
  Future<void> setString(StorageKey key, String value) async {
    await _prefs.setString(key.key, value);
    _notify(key);
  }

  @override
  Future<List<String>?> getStringList(StorageKey key) => _prefs.getStringList(key.key);

  @override
  Future<void> setStringList(StorageKey key, List<String> value) async {
    await _prefs.setStringList(key.key, value);
    _notify(key);
  }

  @override
  Future<Map<String, Object?>?> getJson(StorageKey key) async {
    final raw = await _prefs.getString(key.key);
    if (raw == null) return null;
    final decoded = jsonDecode(raw);
    if (decoded is Map) {
      return Map<String, Object?>.from(decoded);
    }
    return null;
  }

  @override
  Future<void> setJson(StorageKey key, Map<String, Object?> value) async {
    await _prefs.setString(key.key, jsonEncode(value));
    _notify(key);
  }

  @override
  Future<void> remove(StorageKey key) async {
    await _prefs.remove(key.key);
    _notify(key);
  }

  @override
  Future<void> close() => _changes.close();
}
