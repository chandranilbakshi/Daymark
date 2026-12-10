import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();
  static const _databaseName = 'daymark_v2.db';
  static const _databaseVersion = 1;

  Database? _database;

  Future<Database> get database async {
    if (_database case final database?) return database;
    final databasePath = await getDatabasesPath();
    final opened = await openDatabase(
      p.join(databasePath, _databaseName),
      version: _databaseVersion,
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _createSchema,
    );
    _database = opened;
    return opened;
  }

  Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE folders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE task_lists (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        folder_id INTEGER,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (folder_id) REFERENCES folders(id) ON DELETE SET NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        list_id INTEGER,
        due_at INTEGER,
        priority INTEGER NOT NULL DEFAULT 1 CHECK (priority BETWEEN 0 AND 2),
        is_completed INTEGER NOT NULL DEFAULT 0 CHECK (is_completed IN (0, 1)),
        created_at INTEGER NOT NULL,
        FOREIGN KEY (list_id) REFERENCES task_lists(id) ON DELETE SET NULL
      )
    ''');
    await db.execute('CREATE INDEX tasks_list_id_idx ON tasks(list_id)');
    await db.execute('CREATE INDEX tasks_due_at_idx ON tasks(due_at)');
  }
}
