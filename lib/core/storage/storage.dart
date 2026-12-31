/// Typed, observable key-value storage layer with swappable backends.
///
/// Ships [InMemoryKeyValueStorage] for values kept in memory for the
/// lifetime of the instance. Implement [KeyValueStorage] and [KeyValueStorageEntry]
/// to plug in another persistence library (for example, secure storage,
/// MMKV, or a local database) without changing callers.
///
/// Use [ScopedKeyValueStorage.scoped] to group related keys under a shared
/// prefix (default separator `.`), and [KeyValueStorageEntryTransformer.transform]
/// to adapt an existing entry handle to another type.
///
/// Some other that are readily available:
/// - hive_ce: [HiveStorage]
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

import 'dart:async' show StreamController, StreamSubscription;

import 'package:hive_ce/hive_ce.dart';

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

/// Keeps key-value entries in a local [Map] for the lifetime of the instance.
///
/// Controllers allocate lazily on [KeyValueStorageEntry.watch], stay local to
/// this instance, and close on [dispose] while leaving stored values intact.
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

/// Stores key-value entries in a `hive` box.
///
/// Supports all four `hive` box types through one sealed interface:
/// - [HiveStorage.box] / [HiveStorage.openBox] for [Box]
/// - [HiveStorage.lazyBox] / [HiveStorage.openLazyBox] for [LazyBox]
/// - [HiveStorage.isolatedBox] / [HiveStorage.openIsolatedBox] for [IsolatedBox]
/// - [HiveStorage.isolatedLazyBox] / [HiveStorage.openIsolatedLazyBox] for [IsolatedLazyBox]
///
/// Watch streams bridge `box.watch(key: ...)` through per-key broadcast
/// controllers so direct-box and cross-isolate writes notify subscribers while
/// decoding once per event (shared across all subscribers).
///
/// Ownership follows how the instance was created:
/// - Factories that open a box ([openBox], [openLazyBox], [openIsolatedBox],
///   [openIsolatedLazyBox]) own it: [dispose] closes watchers, flushes, and
///   closes the box.
/// - Factories that wrap an existing box ([HiveStorage.box],
///   [HiveStorage.lazyBox], [HiveStorage.isolatedBox],
///   [HiveStorage.isolatedLazyBox]) leave ownership with the caller: [dispose]
///   closes watchers only and leaves the box open and writable.
sealed class HiveStorage._({final bool _ownsBox = false}) implements KeyValueStorage {
  late final _HiveWatchers _watchers = .new(_watchRaw);

  /// Wraps an already-opened [Box] without taking ownership.
  factory HiveStorage.box(Box box) = _HiveBoxStorage;

  /// Wraps an already-opened [LazyBox] without taking ownership.
  factory HiveStorage.lazyBox(LazyBox box) = _HiveLazyBoxStorage;

  /// Wraps an already-opened [IsolatedBox] without taking ownership.
  factory HiveStorage.isolatedBox(IsolatedBox box) = _HiveIsolatedBoxStorage;

  /// Wraps an already-opened [IsolatedLazyBox] without taking ownership.
  factory HiveStorage.isolatedLazyBox(IsolatedLazyBox box) = _HiveIsolatedLazyBoxStorage;

  /// Opens a [Box] and takes ownership of its lifecycle.
  static Future<HiveStorage> openBox(
    String name, {
    required String path,
    HiveCipher? encryptionCipher,
  }) async {
    final box = await Hive.openBox(
      name,
      path: path,
      encryptionCipher: encryptionCipher,
    );

    return _HiveBoxStorage(box, ownsBox: true);
  }

  /// Opens a [LazyBox] and takes ownership of its lifecycle.
  static Future<HiveStorage> openLazyBox(
    String name, {
    required String path,
    HiveCipher? encryptionCipher,
  }) async {
    final box = await Hive.openLazyBox(name, path: path, encryptionCipher: encryptionCipher);
    return _HiveLazyBoxStorage(box, ownsBox: true);
  }

  /// Opens an [IsolatedBox] and takes ownership of its lifecycle.
  static Future<HiveStorage> openIsolatedBox(
    String name, {
    required String path,
    HiveCipher? encryptionCipher,
  }) async {
    final box = await IsolatedHive.openBox(
      name,
      path: path,
      encryptionCipher: encryptionCipher,
    );
    return _HiveIsolatedBoxStorage(box, ownsBox: true);
  }

  /// Opens an [IsolatedLazyBox] and takes ownership of its lifecycle.
  static Future<HiveStorage> openIsolatedLazyBox(
    String name, {
    required String path,
    HiveCipher? encryptionCipher,
  }) async {
    final box = await IsolatedHive.openLazyBox(
      name,
      path: path,
      encryptionCipher: encryptionCipher,
    );
    return _HiveIsolatedLazyBoxStorage(box, ownsBox: true);
  }

  static Future<T?> _syncFuture<T extends Object>(T? Function() compute) {
    try {
      return .value(compute());
    } on Object catch (error, stackTrace) {
      return .error(error, stackTrace);
    }
  }

  Future<T?> _get<T extends Object>(String key) => switch (this) {
    _HiveBoxStorage(:final _box) => _syncFuture(() => _box.get(key) as T?),
    _HiveLazyBoxStorage(:final _box) => _box.get(key).then((v) => v as T?),
    _HiveIsolatedBoxStorage(:final _box) => _box.get(key).then((v) => v as T?),
    _HiveIsolatedLazyBoxStorage(:final _box) => _box.get(key).then((v) => v as T?),
  };

  Future<T?> _mapRaw<T extends Object>(String key, T? Function(Object? raw) map) => switch (this) {
    _HiveBoxStorage(:final _box) => _syncFuture(() => map(_box.get(key))),
    _HiveLazyBoxStorage(:final _box) => _box.get(key).then(map),
    _HiveIsolatedBoxStorage(:final _box) => _box.get(key).then(map),
    _HiveIsolatedLazyBoxStorage(:final _box) => _box.get(key).then(map),
  };

  Future<void> _putRaw(String key, Object value) => switch (this) {
    _HiveBoxStorage(:final _box) => _box.put(key, value),
    _HiveLazyBoxStorage(:final _box) => _box.put(key, value),
    _HiveIsolatedBoxStorage(:final _box) => _box.put(key, value),
    _HiveIsolatedLazyBoxStorage(:final _box) => _box.put(key, value),
  };

  Future<void> _deleteRaw(String key) => switch (this) {
    _HiveBoxStorage(:final _box) => _box.delete(key),
    _HiveLazyBoxStorage(:final _box) => _box.delete(key),
    _HiveIsolatedBoxStorage(:final _box) => _box.delete(key),
    _HiveIsolatedLazyBoxStorage(:final _box) => _box.delete(key),
  };

  Stream<BoxEvent> _watchRaw(String key) => switch (this) {
    _HiveBoxStorage(:final _box) => _box.watch(key: key),
    _HiveLazyBoxStorage(:final _box) => _box.watch(key: key),
    _HiveIsolatedBoxStorage(:final _box) => _box.watch(key: key),
    _HiveIsolatedLazyBoxStorage(:final _box) => _box.watch(key: key),
  };

  List<String>? _decodeStringList(Object? raw) => switch (raw) {
    null => null,
    // Hive deserializes stored string lists as List<dynamic>.
    final List list => .unmodifiableOf(list.cast<String>()),
    _ => raw as List<String>,
  };

  List<String> _copyStringList(Object? raw) => switch (raw) {
    final List list => .of(list.cast<String>()),
    _ => raw as List<String>,
  };

  @override
  KeyValueStorageEntry<bool> boolEntry(String key) => _HiveStorageEntry(
    key,
    get: _get,
    set: _putRaw,
    del: _deleteRaw,
    sub: (k) => _watchers.watch<bool>(k, decode: (raw) => raw as bool),
  );

  @override
  KeyValueStorageEntry<double> doubleEntry(String key) => _HiveStorageEntry(
    key,
    get: _get,
    set: _putRaw,
    del: _deleteRaw,
    sub: (k) => _watchers.watch<double>(k, decode: (raw) => raw as double),
  );

  @override
  KeyValueStorageEntry<int> intEntry(String key) => _HiveStorageEntry(
    key,
    get: _get,
    set: _putRaw,
    del: _deleteRaw,
    sub: (k) => _watchers.watch<int>(k, decode: (raw) => raw as int),
  );

  @override
  KeyValueStorageEntry<String> stringEntry(String key) => _HiveStorageEntry(
    key,
    get: _get,
    set: _putRaw,
    del: _deleteRaw,
    sub: (k) => _watchers.watch<String>(k, decode: (raw) => raw as String),
  );

  @override
  KeyValueStorageEntry<List<String>> stringListEntry(String key) => _HiveStorageEntry(
    key,
    get: (k) => _mapRaw(k, _decodeStringList),
    set: (k, v) => _putRaw(k, List<String>.of(v)),
    del: _deleteRaw,
    sub: (k) => _watchers.watch<List<String>>(k, decode: _copyStringList),
  );

  @override
  KeyValueStorageEntry<T> entry<T extends Object>(
    String key, {
    required String Function(T) encode,
    required T Function(String) decode,
  }) => _HiveStorageEntry(
    key,
    get: (k) => _mapRaw(k, (raw) {
      final value = raw as String?;
      return value == null ? null : decode(value);
    }),
    set: (k, v) => _putRaw(k, encode(v)),
    del: _deleteRaw,
    sub: (k) => _watchers.watch<T>(k, decode: (raw) => decode(raw as String)),
  );

  @override
  KeyValueStorageEntry<T> listEntry<T extends Object>(
    String key, {
    required List<String> Function(T) encode,
    required T Function(List<String>) decode,
  }) => _HiveStorageEntry(
    key,
    get: (k) => _mapRaw(k, (raw) {
      final list = _decodeStringList(raw);
      return list == null ? null : decode(list);
    }),
    set: (k, v) => _putRaw(k, List<String>.of(encode(v))),
    del: _deleteRaw,
    sub: (k) => _watchers.watch<T>(k, decode: (raw) => decode(_decodeStringList(raw)!)),
  );

  @override
  Future<void> dispose() async {
    await _watchers.dispose();
    if (!_ownsBox) return;
    await _flushAndClose();
  }

  Future<void> _flushAndClose() => switch (this) {
    _HiveBoxStorage(:final _box) when _box.isOpen => _box.flush().then((_) => _box.close()),
    _HiveLazyBoxStorage(:final _box) when _box.isOpen => _box.flush().then((_) => _box.close()),
    _HiveIsolatedBoxStorage(:final _box) when _box.isOpen => _box.flush().then((_) => _box.close()),
    _HiveIsolatedLazyBoxStorage(:final _box) when _box.isOpen => _box.flush().then((_) => _box.close()),
    _ => .value(),
  };
}

final class _HiveWatchers(final Stream<BoxEvent> Function(String key) _watchBox) {
  final Map<String, StreamController<Object?>> _controllers = .new();
  final Map<String, StreamSubscription<BoxEvent>> _subscriptions = .new();

  Stream<T?> watch<T extends Object>(
    String key, {
    required T Function(Object? raw) decode,
  }) {
    if (_controllers[key] case final existing?) {
      return (existing as StreamController<T?>).stream;
    }

    late final StreamController<T?> controller;
    controller = StreamController<T?>.broadcast(
      onListen: () {
        _subscriptions[key] = _watchBox(key).listen(
          (event) {
            if (controller.isClosed) return;
            if (event.deleted) {
              controller.add(null);
              return;
            }
            try {
              controller.add(event.value == null ? null : decode(event.value));
            } on Object catch (error, stackTrace) {
              controller.addError(error, stackTrace);
            }
          },
          onError: controller.addError,
        );
      },
      onCancel: () async {
        final sub = _subscriptions.remove(key);
        await sub?.cancel();
      },
    );
    _controllers[key] = controller;

    return controller.stream;
  }

  Future<void> dispose() async {
    final subscriptions = List.unmodifiableOf(_subscriptions.values);
    final controllers = List.unmodifiableOf(_controllers.values);
    _subscriptions.clear();
    _controllers.clear();

    await Future.wait([for (final sub in subscriptions) sub.cancel()]);
    await Future.wait([for (final controller in controllers) controller.close()]);
  }
}

final class _HiveBoxStorage(final Box _box, {super.ownsBox}) extends HiveStorage {
  this : super._();
}

final class _HiveLazyBoxStorage(final LazyBox _box, {super.ownsBox}) extends HiveStorage {
  this : super._();
}

final class _HiveIsolatedBoxStorage(final IsolatedBox _box, {super.ownsBox}) extends HiveStorage {
  this : super._();
}

final class _HiveIsolatedLazyBoxStorage(final IsolatedLazyBox _box, {super.ownsBox}) extends HiveStorage {
  this : super._();
}

final class _HiveStorageEntry<T extends Object>(
  @override final String key, {
  required final Future<T?> Function(String) _get,
  required final Future<void> Function(String, T) _set,
  required final Future<void> Function(String) _del,
  required final Stream<T?> Function(String) _sub,
}) implements KeyValueStorageEntry<T> {
  @override
  Future<T?> read() => _get(key);

  @override
  Future<void> write(T value) {
    try {
      return _set(key, value);
    } on Object catch (error, stackTrace) {
      return .error(error, stackTrace);
    }
  }

  @override
  Future<void> remove() => _del(key);

  @override
  Stream<T?> watch() => _sub(key);

  @override
  int get hashCode => key.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is _HiveStorageEntry<T> && other.key == key;
  }
}
