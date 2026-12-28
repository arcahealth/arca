import 'dart:io';

import 'package:arca/core/database/database_service.dart';
import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite_async/sqlite_async.dart';

void main() {
  group('DatabaseService Tests', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('arca_db_service_test_');
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('DatabaseManager.open initializes database, runs migrations, and creates profiles table', () async {
      final dbPath = p.join(tempDir.path, 'vault.db');
      final service = await DatabaseManager.open(dbPath);
      addTearDown(service.close);

      final tables = await service.db.getAll(
        "SELECT name FROM sqlite_master WHERE type='table' ORDER BY name",
      );
      final tableNames = tables.map((r) => r['name'] as String).toList();

      expect(tableNames, contains('profiles'));
      expect(tableNames, isNot(contains('journal_entries')));
    });

    test('DatabaseManager wraps existing SqliteDatabase directly and closes cleanly', () async {
      final dbPath = p.join(tempDir.path, 'direct_vault.db');
      final sqliteDb = SqliteDatabase(path: dbPath);
      final service = DatabaseManager(sqliteDb);

      expect(service.db, equals(sqliteDb));
      await service.close();
    });

    test('Circuit builds single AsyncWire<DatabaseService> and disposes cleanly', () async {
      final dbPath = p.join(tempDir.path, 'circuit_vault.db');
      final circuit = await Circuit.build([
        AsyncWire<DatabaseService>(
          () => DatabaseManager.open(dbPath),
          onDispose: (db) async => db.close(),
        ),
      ]);

      final service = circuit.get<DatabaseService>();
      final tables = await service.db.getAll(
        "SELECT name FROM sqlite_master WHERE type='table' ORDER BY name",
      );
      expect(tables.map((r) => r['name'] as String), contains('profiles'));

      await circuit.dispose();
    });
  });
}
