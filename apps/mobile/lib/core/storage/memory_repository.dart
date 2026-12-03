import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import 'local_database.dart';

class MemoryRepository {
  Future<void> save(String content) async {
    final value = content.trim();
    if (value.isEmpty) return;
    final db = await LocalDatabase.instance.database;
    final id = const Uuid().v4();
    await db.transaction((txn) async {
      await txn.insert('memories', {'id': id, 'content': value, 'created_at': DateTime.now().toUtc().toIso8601String()});
      try {
        final rows = await txn.rawQuery('SELECT rowid FROM memories WHERE id = ?', [id]);
        if (rows.isNotEmpty) await txn.insert('memories_fts', {'rowid': rows.first['rowid'], 'content': value});
      } catch (_) { /* FTS5 unavailable; LIKE fallback remains active. */ }
    });
  }

  Future<List<Map<String, Object?>>> list({String query = ''}) async {
    final db = await LocalDatabase.instance.database;
    final value = query.trim();
    if (value.isEmpty) return db.query('memories', orderBy: 'created_at DESC');
    try {
      final phrase = '"${value.replaceAll('"', '""')}"';
      final matches = await db.rawQuery('SELECT memories.* FROM memories JOIN memories_fts ON memories.rowid = memories_fts.rowid WHERE memories_fts MATCH ? ORDER BY bm25(memories_fts), memories.created_at DESC', [phrase]);
      // Some FTS tokenizers do not segment CJK text. Fall back when no hit exists.
      if (matches.isNotEmpty) return matches;
    } on DatabaseException {
      // Continue with portable substring matching.
    }
    return db.query('memories', where: 'content LIKE ?', whereArgs: ['%$value%'], orderBy: 'created_at DESC');
  }
}
