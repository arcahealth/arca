import 'package:sqlite_async/sqlite_async.dart';

/// Database schema migrations for Arca's on-device SQLite database.
final class ArcaDatabaseMigrations {
  static Future<void> migrate(SqliteConnection db) => _migrations.migrate(db);

  static SqliteMigrations get _migrations {
    final migrations = SqliteMigrations();

    migrations.add(
      SqliteMigration(1, (tx) async {
        await tx.execute('''
          CREATE TABLE profiles (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            relationship TEXT NOT NULL,
            date_of_birth TEXT,
            blood_type TEXT,
            allergies TEXT,
            created_at INTEGER NOT NULL
          );
        ''');

        await tx.execute(
          '''
          INSERT INTO profiles (id, name, relationship, created_at)
          VALUES ('self', 'Me (Primary)', 'self', ?);
        ''',
          [DateTime.now().millisecondsSinceEpoch],
        );
      }),
    );

    return migrations;
  }
}
