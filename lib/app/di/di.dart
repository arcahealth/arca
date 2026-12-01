import 'package:arca/core/database/database_service.dart';
import 'package:arca/core/document_intelligence/document_intelligence.dart';
import 'package:arca/core/storage/storage.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:path_manager/path_manager.dart';
import 'package:path/path.dart' as p;

List<CircuitWire> createAppCircuitWires(KeyValueStore store) => .unmodifiableOf([
  dbConfigWire,
  dbWire,
  documentIntelligenceWire,
  documentPickerWire,
  Wire(
    () => store,
    onDispose: (store) => store.close(),
  ),
]);

final Wire<DocumentIntelligenceService> documentIntelligenceWire = .new(
  PlatformDocumentIntelligenceService.new,
);

final Wire<DocumentPickerService> documentPickerWire = .new(
  NativeDocumentPickerService.new,
);

final AsyncWire<DatabaseConfig> dbConfigWire = .new(() async {
  final supportDir = await PathManager.getApplicationSupportDirectory();
  return .new(path: p.join(supportDir.path, 'arca_vault.db'));
});

final AsyncWire<DatabaseService> dbWire = .takes<DatabaseConfig>().to(
  DatabaseManager.open,
  onDispose: (db) async => db.close(),
);
