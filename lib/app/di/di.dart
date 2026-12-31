import 'package:arca/core/storage/storage.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';

List<CircuitWire> createRootCircuitWires(String supportDirPath, KeyValueStorage storage) => .unmodifiableOf([
  Wire<KeyValueStorage>(
    () => storage,
    onDispose: (storage) => storage.dispose(),
  ),
]);
