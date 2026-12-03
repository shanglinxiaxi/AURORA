import 'package:flutter/material.dart';
import '../../../core/storage/memory_repository.dart';

class MemoryPage extends StatefulWidget {
  const MemoryPage({super.key});
  @override
  State<MemoryPage> createState() => _MemoryPageState();
}

class _MemoryPageState extends State<MemoryPage> {
  final _controller = TextEditingController();
  final _searchController = TextEditingController();
  final _repository = MemoryRepository();
  List<Map<String, Object?>> _items = [];
  bool _saving = false;

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _controller.dispose(); _searchController.dispose(); super.dispose(); }

  Future<void> _load() async {
    final rows = await _repository.list(query: _searchController.text);
    if (mounted) setState(() => _items = rows);
  }

  Future<void> _save() async {
    final value = _controller.text.trim();
    if (value.isEmpty || _saving) return;
    setState(() => _saving = true);
    try {
      await _repository.save(value);
      _controller.clear();
      await _load();
    } finally { if (mounted) setState(() => _saving = false); }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(20),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Memory', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
      const Text('Saved locally. Search works offline; cloud sync is not enabled.'),
      const SizedBox(height: 16),
      TextField(controller: _controller, maxLines: 3, decoration: const InputDecoration(hintText: 'Write something to remember', border: OutlineInputBorder())),
      Align(alignment: Alignment.centerRight, child: FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Saving…' : 'Save locally'))),
      const SizedBox(height: 12),
      TextField(controller: _searchController, onChanged: (_) => _load(), decoration: InputDecoration(hintText: 'Search saved memories', prefixIcon: const Icon(Icons.search), suffixIcon: IconButton(tooltip: 'Clear search', onPressed: () { _searchController.clear(); _load(); }, icon: const Icon(Icons.clear)), border: const OutlineInputBorder())),
      const SizedBox(height: 8),
      Expanded(child: _items.isEmpty ? const Center(child: Text('No matching memories')) : ListView.builder(itemCount: _items.length, itemBuilder: (context, index) => Card(child: ListTile(leading: const Icon(Icons.bookmark_outline), title: Text(_items[index]['content'] as String))))),
    ]),
  );
}
