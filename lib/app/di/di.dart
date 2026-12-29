import 'package:arca/core/database/database_service.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:path/path.dart' as p;
import 'package:path_manager/path_manager.dart';

List<CircuitWire> createAppCircuitWires(KeyValueStorage store) => .unmodifiableOf([
  dbWire,
  Wire(
    () => store,
    onDispose: (store) => store.dispose(),
  ),
]);

final AsyncWire<DatabaseService> dbWire = .new(
  () async {
    final supportDir = await PathManager.getApplicationSupportDirectory();
    return DatabaseManager.open(p.join(supportDir.path, 'arca_vault.db'));
  },
  onDispose: (db) async => db.close(),
);
