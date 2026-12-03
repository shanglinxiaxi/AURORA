import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import 'local_database.dart';

class MemoryRepository {
  Future<void> save(String content) async {
    final normalized = content.trim();
    if (normalized.isEmpty) return;

    final db = await LocalDatabase.instance.database;
    final id = const Uuid().v4();
    final createdAt = DateTime.now().toUtc().toIso8601String();

    await db.transaction((txn) async {
      await txn.insert('memories', {
        'id': id,
        'content': normalized,
        'created_at': createdAt,
      });
      try {
        final row = await txn.rawQuery(
          'SELECT rowid FROM memories WHERE id = ?',
          [id],
        );
        if (row.isNotEmpty) {
          await txn.insert('memories_fts', {
            'rowid': row.first['rowid'],
            'content': normalized,
          });
        }
      } catch (_) {
        // FTS5 is optional; LIKE search remains available.
      }
    });
  }

  Future<List<Map<String, Object?>>> list({String query = ''}) async {
    final db = await LocalDatabase.instance.database;
    final normalized = query.trim();
    if (normalized.isEmpty) {
      return db.query('memories', orderBy: 'created_at DESC');
    }

    final escaped = normalized.replaceAll('"', '""');
    try {
      return await db.rawQuery(
        'SELECT memories.* FROM memories '
        'JOIN memories_fts ON memories.rowid = memories_fts.rowid '
        'WHERE memories_fts MATCH ? '
        'ORDER BY bm25(memories_fts), memories.created_at DESC',
        ['"$escaped"'],
      );
    } on DatabaseException {
      return db.query(
        'memories',
        where: 'content LIKE ?',
        whereArgs: ['%$normalized%'],
        orderBy: 'created_at DESC',
      );
    }
  }
}
