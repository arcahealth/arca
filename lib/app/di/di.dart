import 'package:arca/app/app_storage.dart';
import 'package:arca/core/storage/settings_storage.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';

List<CircuitWire> createRootCircuitWires({
  required AppStorage appStorage,
  required KeyValueStorage storage,
  required String supportDirPath,
}) => .unmodifiableOf([
  Wire<KeyValueStorage>(
    () => storage,
    onDispose: (storage) => storage.dispose(),
  ),
  Wire<AppStorage>(() => appStorage),
  Wire<SettingsStorage>(() => SettingsStorage(storage)),
]);
