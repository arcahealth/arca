/// Typed, observable key-value storage layer with swappable backends.
///
/// Ships [SharedPreferencesStorage] for platform persistence via
/// [SharedPreferencesAsync] and [InMemoryKeyValueStorage] for values kept in
/// memory for the lifetime of the instance. Implement [KeyValueStorage] and
/// [KeyValueStorageEntry] to plug in another persistence library (for example,
/// secure storage, MMKV, or a local database) without changing callers.
///
/// Use [ScopedKeyValueStorage.scoped] to group related keys under a shared
/// prefix (default separator `.`), and [KeyValueStorageEntryTransformer.transform]
/// to adapt an existing entry handle to another type.
///
/// ```dart
/// final storage = InMemoryKeyValueStorage();
/// final settings = storage.scoped('app.settings');
/// final haptics = settings.boolEntry('haptics.enabled');
///
/// final current = await haptics.read();
/// final sub = haptics.watch().listen((next) => print('$current -> $next'));
/// await haptics.write(true);
///
/// await sub.cancel();
/// await storage.dispose();
/// ```
library;

import 'dart:async' show StreamController;

import 'package:shared_preferences/shared_preferences.dart' show SharedPreferencesAsync;

/// Handle to a single typed value inside a [KeyValueStorage].
///
/// Entry equality uses [key] and type [T] within the same backend.
abstract interface class KeyValueStorageEntry<T extends Object> {
  /// Backing storage key for this entry.
  String get key;

  /// Reads the stored value for [key], or `null` when unset.
  Future<T?> read();

  /// Broadcasts future updates to [key].
  ///
  /// Emits the new value after [write] finishes and `null` after [remove]
  /// finishes. Existing values are not replayed on subscribe, so call [read]
  /// first if you need the current value.
  Stream<T?> watch();

  /// Saves [value] under [key] and pushes it to active watchers.
  Future<void> write(T value);

  /// Deletes [key] and pushes `null` to active watchers.
  Future<void> remove();
}

/// Creates typed [KeyValueStorageEntry] handles and owns their broadcast streams.
///
/// Bind each key to one type per storage instance. Watching the same key under
/// a second type throws a [TypeError]. Call [dispose] when retiring the
/// instance.
abstract interface class KeyValueStorage {
  /// Opens a [bool] handle at [key].
  KeyValueStorageEntry<bool> boolEntry(String key);

  /// Opens an [int] handle at [key].
  KeyValueStorageEntry<int> intEntry(String key);

  /// Opens a [double] handle at [key].
  KeyValueStorageEntry<double> doubleEntry(String key);

  /// Opens a [String] handle at [key].
  KeyValueStorageEntry<String> stringEntry(String key);

  /// Opens a `List<String>` handle at [key].
  KeyValueStorageEntry<List<String>> stringListEntry(String key);

  /// Opens a handle for [T] stored as an encoded [String].
  ///
  /// Runs [encode] during [KeyValueStorageEntry.write] and [decode] during
  /// [KeyValueStorageEntry.read]. Watchers receive the typed [T] value from
  /// the write call directly, skipping [decode] on every subscriber. Call
  /// [KeyValueStorageEntryTransformer.transform] on [stringListEntry] when raw and decoded handles must share updates on the same key.
  KeyValueStorageEntry<T> entry<T extends Object>(
    String key, {
    required String Function(T) encode,
    required T Function(String) decode,
  });

  /// Opens a handle for [T] stored as an encoded `List<String>`.
  ///
  /// Runs [encode] during [KeyValueStorageEntry.write] and [decode] during
  /// [KeyValueStorageEntry.read]. Watchers receive the typed [T] value from
  /// the write call directly, skipping [decode] on every subscriber. Call
  /// [KeyValueStorageEntryTransformer.transform] on [stringListEntry] when raw and decoded handles must share updates on the same key.
  KeyValueStorageEntry<T> listEntry<T extends Object>(
    String key, {
    required List<String> Function(T) encode,
    required T Function(List<String>) decode,
  });

  /// Closes every broadcast stream created by this instance.
  ///
  /// Subsequent calls do nothing. Writes and removals after [dispose] still
  /// update stored data without emitting stream events.
  Future<void> dispose();
}

final class _TransformedKeyValueStorageEntry<R extends Object, T extends Object>(
  final KeyValueStorageEntry<R> _inner, {
  required final R Function(T) _encode,
  required final T Function(R) _decode,
}) implements KeyValueStorageEntry<T> {
  @override
  String get key => _inner.key;

  @override
  Future<T?> read() async {
    final val = await _inner.read();
    if (val == null) return null;

    return _decode(val);
  }

  @override
  Future<void> write(T value) => _inner.write(_encode(value));

  @override
  Future<void> remove() => _inner.remove();

  @override
  Stream<T?> watch() => _inner.watch().map((val) => val == null ? null : _decode(val));

  @override
  int get hashCode => _inner.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is _TransformedKeyValueStorageEntry<R, T> && other._inner == _inner;
  }
}

// -----------------------------------------------------------------------------
// Implementations
// -----------------------------------------------------------------------------

final class _Listeners {
  final Map<String, StreamController<Object?>> _controllers = .new();

  Stream<T?> watch<T extends Object>(String key) {
    if (_controllers[key] case final existing?) {
      return (existing as StreamController<T?>).stream;
    }

    final controller = StreamController<T?>.broadcast();
    _controllers[key] = controller;

    return controller.stream;
  }

  bool hasListener(String key) {
    final controller = _controllers[key];
    return controller != null && !controller.isClosed && controller.hasListener;
  }

  void emit<T extends Object>(String key, T? value) {
    final controller = _controllers[key];
    if (controller == null || controller.isClosed || !controller.hasListener) return;

    controller.add(value);
  }

  Future<void> dispose() async {
    final controllers = List.unmodifiableOf(_controllers.values);
    _controllers.clear();

    await Future.wait([for (final controller in controllers) controller.close()]);
  }
}

final class _ScopedKeyValueStorage(
  final KeyValueStorage _inner, {
  required final String _prefix,
  required final String _separator,
}) implements KeyValueStorage {
  String _resolve(String key) {
    if (_prefix.isEmpty) return key;
    if (key.isEmpty) return _prefix;

    return "$_prefix$_separator$key";
  }

  @override
  KeyValueStorageEntry<bool> boolEntry(String key) => _inner.boolEntry(_resolve(key));

  @override
  KeyValueStorageEntry<double> doubleEntry(String key) => _inner.doubleEntry(_resolve(key));

  @override
  KeyValueStorageEntry<T> entry<T extends Object>(
    String key, {
    required String Function(T) encode,
    required T Function(String) decode,
  }) => _inner.entry(_resolve(key), encode: encode, decode: decode);

  @override
  KeyValueStorageEntry<int> intEntry(String key) => _inner.intEntry(_resolve(key));

  @override
  KeyValueStorageEntry<T> listEntry<T extends Object>(
    String key, {
    required List<String> Function(T) encode,
    required T Function(List<String>) decode,
  }) => _inner.listEntry(_resolve(key), encode: encode, decode: decode);

  @override
  KeyValueStorageEntry<String> stringEntry(String key) => _inner.stringEntry(_resolve(key));

  @override
  KeyValueStorageEntry<List<String>> stringListEntry(String key) => _inner.stringListEntry(_resolve(key));

  @override
  Future<void> dispose() async {
    return;
  }
}

final class _SharedPreferencesStorageEntry<T extends Object>(
  @override final String key, {
  required final Future<T?> Function(String) _get,
  required final Future<void> Function(String, T) _set,
  required final Future<void> Function(String) _del,
  required final void Function(String, T?) _emit,
  required final Stream<T?> Function(String) _sub,
}) implements KeyValueStorageEntry<T> {
  @override
  Future<T?> read() => _get(key);

  @override
  Future<void> write(T value) async {
    await _set(key, value);
    _emit(key, value);
  }

  @override
  Future<void> remove() async {
    await _del(key);
    _emit(key, null);
  }

  @override
  Stream<T?> watch() => _sub(key);

  @override
  int get hashCode => key.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is _SharedPreferencesStorageEntry<T> && other.key == key;
  }
}

/// Stores key-value entries in [SharedPreferencesAsync].
///
/// Broadcast controllers allocate per key the first time
/// [KeyValueStorageEntry.watch] is called. Keys that are only read or written
/// allocate no stream controller. Separate handles for the same key share one
/// channel on this instance, so a write from one handle notifies watchers on
/// another.
///
/// Pass a custom [client] to [SharedPreferencesStorage.new] to supply test
/// doubles or non-default preferences options.
final class SharedPreferencesStorage({SharedPreferencesAsync? client}) implements KeyValueStorage {
  this : _client = client ?? .new();

  final SharedPreferencesAsync _client;
  final _Listeners _listeners = .new();

  @override
  KeyValueStorageEntry<bool> boolEntry(String key) => _SharedPreferencesStorageEntry(
    key,
    get: _client.getBool,
    set: _client.setBool,
    del: _client.remove,
    emit: _listeners.emit,
    sub: _listeners.watch,
  );

  @override
  KeyValueStorageEntry<double> doubleEntry(String key) => _SharedPreferencesStorageEntry(
    key,
    get: _client.getDouble,
    set: _client.setDouble,
    del: _client.remove,
    emit: _listeners.emit,
    sub: _listeners.watch,
  );

  @override
  KeyValueStorageEntry<int> intEntry(String key) => _SharedPreferencesStorageEntry(
    key,
    get: _client.getInt,
    set: _client.setInt,
    del: _client.remove,
    emit: _listeners.emit,
    sub: _listeners.watch,
  );

  @override
  KeyValueStorageEntry<String> stringEntry(String key) => _SharedPreferencesStorageEntry(
    key,
    get: _client.getString,
    set: _client.setString,
    del: _client.remove,
    emit: _listeners.emit,
    sub: _listeners.watch,
  );

  @override
  KeyValueStorageEntry<List<String>> stringListEntry(String key) => _SharedPreferencesStorageEntry(
    key,
    get: _client.getStringList,
    set: _client.setStringList,
    del: _client.remove,
    emit: _listeners.emit,
    sub: _listeners.watch,
  );

  @override
  KeyValueStorageEntry<T> entry<T extends Object>(
    String key, {
    required String Function(T) encode,
    required T Function(String) decode,
  }) => _SharedPreferencesStorageEntry(
    key,
    get: (k) async {
      final raw = await _client.getString(k);
      return raw == null ? null : decode(raw);
    },
    set: (k, v) => _client.setString(k, encode(v)),
    del: _client.remove,
    emit: _listeners.emit,
    sub: _listeners.watch,
  );

  @override
  KeyValueStorageEntry<T> listEntry<T extends Object>(
    String key, {
    required List<String> Function(T) encode,
    required T Function(List<String>) decode,
  }) => _SharedPreferencesStorageEntry(
    key,
    get: (k) async {
      final raw = await _client.getStringList(k);
      return raw == null ? null : decode(raw);
    },
    set: (k, v) => _client.setStringList(k, encode(v)),
    del: _client.remove,
    emit: _listeners.emit,
    sub: _listeners.watch,
  );

  @override
  Future<void> dispose() => _listeners.dispose();
}

final class _InMemoryStorageEntry<T extends Object>(
  @override final String key, {
  required final Future<T?> Function(String) _get,
  required final void Function(String, T) _set,
  required final void Function(String) _del,
  required final void Function(String, T?) _emit,
  required final Stream<T?> Function(String) _sub,
}) implements KeyValueStorageEntry<T> {
  @override
  Future<T?> read() => _get(key);

  @override
  Future<void> write(T value) {
    try {
      _set(key, value);
      _emit(key, value);
      return .value();
    } on Object catch (error, stackTrace) {
      return .error(error, stackTrace);
    }
  }

  @override
  Future<void> remove() {
    _del(key);
    _emit(key, null);
    return .value();
  }

  @override
  Stream<T?> watch() => _sub(key);

  @override
  int get hashCode => key.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is _InMemoryStorageEntry<T> && other.key == key;
  }
}

/// Keeps key-value entries in a local [Map] for the lifetime of the instance.
///
/// Uses the same channel lifecycle as [SharedPreferencesStorage]: controllers
/// allocate lazily on [KeyValueStorageEntry.watch], stay local to this
/// instance, and close on [dispose] while leaving stored values intact.
///
/// `List<String>` values are copied on write, read, and emit so caller
/// mutations cannot alter stored state. Multiple watchers on the same list key
/// share that single emitted copy.
final class InMemoryKeyValueStorage() implements KeyValueStorage {
  final Map<String, Object> _values = .new();
  final _Listeners _listeners = .new();

  Future<T?> _get<T extends Object>(String key) async => _values[key] as T?;

  void _set<T extends Object>(String key, T value) {
    _values[key] = value;
  }

  void _del(String key) {
    _values.remove(key);
  }

  @override
  KeyValueStorageEntry<bool> boolEntry(String key) => _InMemoryStorageEntry(
    key,
    get: _get,
    set: _set,
    del: _del,
    emit: _listeners.emit,
    sub: _listeners.watch,
  );

  @override
  KeyValueStorageEntry<double> doubleEntry(String key) => _InMemoryStorageEntry(
    key,
    get: _get,
    set: _set,
    del: _del,
    emit: _listeners.emit,
    sub: _listeners.watch,
  );

  @override
  KeyValueStorageEntry<int> intEntry(String key) => _InMemoryStorageEntry(
    key,
    get: _get,
    set: _set,
    del: _del,
    emit: _listeners.emit,
    sub: _listeners.watch,
  );

  @override
  KeyValueStorageEntry<String> stringEntry(String key) => _InMemoryStorageEntry(
    key,
    get: _get,
    set: _set,
    del: _del,
    emit: _listeners.emit,
    sub: _listeners.watch,
  );

  @override
  KeyValueStorageEntry<List<String>> stringListEntry(String key) => _InMemoryStorageEntry(
    key,
    get: (k) async {
      final raw = _values[k] as List<String>?;
      return raw == null ? null : List<String>.unmodifiableOf(raw);
    },
    set: (k, v) {
      _values[k] = List<String>.unmodifiableOf(v);
    },
    del: _del,
    emit: (k, v) {
      if (!_listeners.hasListener(k)) return;
      _listeners.emit(k, v == null ? null : List<String>.of(v));
    },
    sub: _listeners.watch,
  );

  @override
  KeyValueStorageEntry<T> entry<T extends Object>(
    String key, {
    required String Function(T) encode,
    required T Function(String) decode,
  }) => _InMemoryStorageEntry(
    key,
    get: (k) async {
      final raw = _values[k] as String?;
      return raw == null ? null : decode(raw);
    },
    set: (k, v) {
      _values[k] = encode(v);
    },
    del: _del,
    emit: _listeners.emit,
    sub: _listeners.watch,
  );

  @override
  KeyValueStorageEntry<T> listEntry<T extends Object>(
    String key, {
    required List<String> Function(T) encode,
    required T Function(List<String>) decode,
  }) => _InMemoryStorageEntry(
    key,
    get: (k) async {
      final raw = _values[k] as List<String>?;
      return raw == null ? null : decode(List<String>.unmodifiableOf(raw));
    },
    set: (k, v) {
      _values[k] = List<String>.unmodifiableOf(encode(v));
    },
    del: _del,
    emit: _listeners.emit,
    sub: _listeners.watch,
  );

  @override
  Future<void> dispose() => _listeners.dispose();
}

/// Adapts an existing [KeyValueStorageEntry] to another type.
extension KeyValueStorageEntryTransformer<R extends Object> on KeyValueStorageEntry<R> {
  /// Projects values of type [R] to [T] using [encode] and [decode].
  ///
  /// Raw and projected handles share key notifications. Every subscriber runs
  /// [decode] on each non-`null` event emitted by [KeyValueStorageEntry.watch].
  /// Equality and [Object.hashCode] follow the wrapped entry and type pair
  /// (`R`, `T`).
  KeyValueStorageEntry<T> transform<T extends Object>({
    required R Function(T) encode,
    required T Function(R) decode,
  }) => _TransformedKeyValueStorageEntry<R, T>(
    this,
    encode: encode,
    decode: decode,
  );
}

/// Adds key-prefix scoping to any [KeyValueStorage].
extension ScopedKeyValueStorage on KeyValueStorage {
  /// Returns a view that prepends [prefix] and [separator] to every entry key.
  ///
  /// When [prefix] or a requested key is empty, [separator] is omitted so no
  /// dangling separator is added. Scoped views delegate to this instance, so
  /// equivalent root and scoped handles share values, watchers, and equality.
  /// Calling [KeyValueStorage.dispose] on the returned view does nothing; the
  /// root storage owns stream lifecycle.
  KeyValueStorage scoped(String prefix, {String separator = "."}) =>
      _ScopedKeyValueStorage(this, prefix: prefix, separator: separator);
}
