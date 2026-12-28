import 'package:arca/core/database/migrations.dart';
import 'package:sqlite_async/sqlite_async.dart';

/// Abstract service interface for managing the on-device SQLite connection pool.
abstract interface class DatabaseService {
  /// Active SQLite database connection pool.
  SqliteDatabase get db;

  /// Closes database connections safely.
  Future<void> close();
}

/// Manages lifecycle, connection pool, and migrations for the on-device SQLite vault.
final class const DatabaseManager(this.db) implements DatabaseService {
  @override
  final SqliteDatabase db;

  /// Opens the SQLite connection pool at [path], runs pending migrations, and returns the manager.
  static Future<DatabaseManager> open(String path) async {
    final database = SqliteDatabase(path: path);
    await ArcaDatabaseMigrations.migrate(database);
    return DatabaseManager(database);
  }

  @override
  Future<void> close() => db.close();
}
