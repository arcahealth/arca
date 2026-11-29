import 'package:arca/core/database/database_service.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:path_manager/path_manager.dart';
import 'package:path/path.dart' as p;

final appWires = <CircuitWire>[dbConfigWire, dbWire];

final dbConfigWire = AsyncWire(() async {
  final supportDir = await PathManager.getApplicationSupportDirectory();
  return DatabaseConfig(path: p.join(supportDir.path, 'arca_vault.db'));
});

final AsyncWire<DatabaseService> dbWire = AsyncWire.takes<DatabaseConfig>().to(
  DatabaseManager.open,
  onDispose: (db) async => db.close(),
);
