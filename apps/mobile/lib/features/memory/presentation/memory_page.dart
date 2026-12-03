import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../core/storage/local_database.dart';

class MemoryPage extends StatefulWidget {
  const MemoryPage({super.key});
  @override
  State<MemoryPage> createState() => _MemoryPageState();
}
class _MemoryPageState extends State<MemoryPage> {
  final _controller = TextEditingController();
  List<Map<String, Object?>> _items = [];
  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _controller.dispose(); super.dispose(); }
  Future<void> _load() async {
    final db = await LocalDatabase.instance.database;
    final rows = await db.query('memories', orderBy: 'created_at DESC');
    if (mounted) setState(() => _items = rows);
  }
  Future<void> _save() async {
    final content = _controller.text.trim();
    if (content.isEmpty) return;
    final db = await LocalDatabase.instance.database;
    await db.insert('memories', {'id': const Uuid().v4(), 'content': content,
      'created_at': DateTime.now().toUtc().toIso8601String()});
    _controller.clear();
    await _load();
  }
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(20),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Memory', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
      const Text('Save notes locally. Cloud sync is not enabled in this build.'),
      const SizedBox(height: 16),
      TextField(controller: _controller, maxLines: 3,
        decoration: const InputDecoration(hintText: 'Write something to remember', border: OutlineInputBorder())),
      Align(alignment: Alignment.centerRight,
        child: FilledButton(onPressed: _save, child: const Text('Save locally'))),
      Expanded(child: ListView.builder(itemCount: _items.length, itemBuilder: (context, index) =>
        Card(child: ListTile(leading: const Icon(Icons.bookmark_outline),
          title: Text(_items[index]['content'] as String))))),
    ]),
  );
}
