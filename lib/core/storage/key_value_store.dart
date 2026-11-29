/// Reactive, type-safe key-value storage abstraction and [SharedPreferencesAsync] implementation.
library;

import 'dart:async';
import 'dart:convert' as convert;

import 'package:analyzer_kit_annotation/analyzer_kit_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Change event emitted when a [KeyValueStore] entry is updated or removed.
typedef StorageChange = ({StorageKey<Object> key, Object? value});

/// Typed key for persisted key-value storage entries.
@overrideEquality
final class const StorageKey<T extends Object>(
  /// Backing key in platform key-value storage.
  final String key,
) {
  @override
  int get hashCode => key.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StorageKey<T> && other.key == key;
  }
}

/// Reactive key-value store for lightweight application flags, settings, and UI state.
abstract interface class KeyValueStore {
  /// Broadcast stream emitting the changed [StorageKey] and its new value (`null` on removal).
  Stream<StorageChange> get changes;

  /// Typed reactive stream of values for [key] whenever it changes or is removed.
  Stream<T?> watch<T extends Object>(StorageKey<T> key);

  /// Reads the persisted value for [key], or `null` if not set.
  Future<T?> get<T extends Object>(StorageKey<T> key);

  /// Persists [value] under [key] and emits a [StorageChange] event.
  Future<void> set<T extends Object>(StorageKey<T> key, T value);

  /// Deletes the entry for [key] from storage and emits `null` on [changes].
  Future<void> remove(StorageKey<Object> key);

  /// Clears only the specified [keys] from storage and notifies listeners.
  Future<void> clear(Iterable<StorageKey<Object>> keys);

  /// Releases resources held by the reactive stream controller.
  Future<void> close();
}

/// [SharedPreferencesAsync]-backed implementation of [KeyValueStore].
final class SharedPrefsStore([SharedPreferencesAsync? prefs]) implements KeyValueStore {
  this : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;
  final StreamController<StorageChange> _changes = .broadcast();

  @override
  Stream<StorageChange> get changes => _changes.stream;

  @override
  Stream<T?> watch<T extends Object>(StorageKey<T> key) => changes
      .where((e) => e.key == key)
      .map(
        (e) => e.value as T?,
      );

  @override
  Future<T?> get<T extends Object>(StorageKey<T> key) async {
    final Object? value = switch (T) {
      const (bool) => await _prefs.getBool(key.key),
      const (int) => await _prefs.getInt(key.key),
      const (double) => await _prefs.getDouble(key.key),
      const (String) => await _prefs.getString(key.key),
      const (List<String>) => await _prefs.getStringList(key.key),
      const (Map<String, Object?>) => await _getJson(key.key),
      _ => throw UnsupportedError('Unsupported StorageKey type: $T'),
    };
    return value as T?;
  }

  @override
  Future<void> set<T extends Object>(StorageKey<T> key, T value) async {
    switch (value) {
      case final bool v:
        await _prefs.setBool(key.key, v);
      case final int v:
        await _prefs.setInt(key.key, v);
      case final double v:
        await _prefs.setDouble(key.key, v);
      case final String v:
        await _prefs.setString(key.key, v);
      case final List<String> v:
        await _prefs.setStringList(key.key, v);
        _notify(key, List<String>.unmodifiable(v));
        return;
      case final Map<String, Object?> v:
        await _prefs.setString(key.key, convert.json.encode(v));
        _notify(key, Map<String, Object?>.unmodifiable(v));
        return;
      default:
        throw UnsupportedError('Unsupported StorageKey type: $T');
    }
    _notify(key, value);
  }

  @override
  Future<void> remove(StorageKey<Object> key) async {
    await _prefs.remove(key.key);
    _notify(key, null);
  }

  @override
  Future<void> clear(Iterable<StorageKey<Object>> keys) async {
    final allowList = keys.map((k) => k.key).toSet();
    await _prefs.clear(allowList: allowList);
    for (final key in keys) {
      _notify(key, null);
    }
  }

  @override
  Future<void> close() => _changes.close();

  Future<Map<String, Object?>?> _getJson(String rawKey) async {
    final raw = await _prefs.getString(rawKey);
    if (raw == null) return null;

    final decoded = convert.json.decode(raw);
    if (decoded is Map) {
      return .from(decoded);
    }
    return null;
  }

  void _notify(StorageKey<Object> key, Object? value) {
    if (!_changes.isClosed) {
      _changes.add((key: key, value: value));
    }
  }
}
