import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:aurora_mobile/core/storage/local_database.dart';
import 'package:aurora_mobile/core/storage/memory_repository.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  tearDown(() async {
    await LocalDatabase.instance.close();
  });

  test('saves memory and retrieves it through offline search', () async {
    final repository = MemoryRepository();
    const marker = 'aurora-memory-search-marker';
    await repository.save('Remember $marker for the local test');
    final results = await repository.list(query: marker);
    expect(results, isNotEmpty);
    expect(results.first['content'], contains(marker));
  });

  test('returns all memories when search query is empty', () async {
    final repository = MemoryRepository();
    const marker = 'aurora-memory-list-marker';
    await repository.save(marker);
    final results = await repository.list();
    expect(results.any((row) => row['content'] == marker), isTrue);
  });
}
