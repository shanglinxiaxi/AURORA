import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class LocalDatabase {
  LocalDatabase._();
  static final LocalDatabase instance = LocalDatabase._();
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final root = await getDatabasesPath();
    _database = await openDatabase(p.join(root, 'aurora.db'), version: 2,
      onCreate: (db, version) async {
        await db.execute("CREATE TABLE tasks (id TEXT PRIMARY KEY, title TEXT NOT NULL, status TEXT NOT NULL DEFAULT 'open', created_at TEXT NOT NULL)");
        await db.execute('CREATE TABLE memories (id TEXT PRIMARY KEY, content TEXT NOT NULL, created_at TEXT NOT NULL)');
        await _createMemoryIndex(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) await _createMemoryIndex(db);
      });
    return _database!;
  }

  Future<void> _createMemoryIndex(DatabaseExecutor db) async {
    try {
      await db.execute("CREATE VIRTUAL TABLE IF NOT EXISTS memories_fts USING fts5(content, content='memories', content_rowid='rowid')");
      await db.execute("INSERT INTO memories_fts(memories_fts) VALUES('rebuild')");
    } catch (_) {
      // FTS5 is optional on some platform SQLite builds; repository uses LIKE fallback.
    }
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
