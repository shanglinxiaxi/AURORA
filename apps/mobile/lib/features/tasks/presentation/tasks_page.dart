import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../core/storage/local_database.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});
  @override
  State<TasksPage> createState() => _TasksPageState();
}
class _TasksPageState extends State<TasksPage> {
  final _controller = TextEditingController();
  List<Map<String, Object?>> _tasks = [];
  bool _loading = true;
  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  Future<void> _load() async {
    final db = await LocalDatabase.instance.database;
    final rows = await db.query('tasks', orderBy: 'created_at DESC');
    if (mounted) setState(() { _tasks = rows; _loading = false; });
  }
  Future<void> _add() async {
    final title = _controller.text.trim();
    if (title.isEmpty) return;
    final db = await LocalDatabase.instance.database;
    await db.insert('tasks', {'id': const Uuid().v4(), 'title': title,
      'status': 'open', 'created_at': DateTime.now().toUtc().toIso8601String()});
    _controller.clear();
    await _load();
  }
  Future<void> _toggle(Map<String, Object?> task) async {
    final db = await LocalDatabase.instance.database;
    await db.update('tasks', {'status': task['status'] == 'done' ? 'open' : 'done'},
      where: 'id = ?', whereArgs: [task['id']]);
    await _load();
  }
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(20),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Your workspace', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      const Text('Tasks are stored on this device in this prototype.'),
      const SizedBox(height: 20),
      Row(children: [
        Expanded(child: TextField(controller: _controller,
          decoration: const InputDecoration(hintText: 'Add a task', border: OutlineInputBorder()))),
        const SizedBox(width: 8),
        IconButton.filled(onPressed: _add, icon: const Icon(Icons.add)),
      ]),
      const SizedBox(height: 16),
      if (_loading) const Center(child: CircularProgressIndicator())
      else Expanded(child: _tasks.isEmpty ? const Center(child: Text('No tasks yet'))
        : ListView.builder(itemCount: _tasks.length, itemBuilder: (context, index) {
          final task = _tasks[index];
          final done = task['status'] == 'done';
          return Card(child: CheckboxListTile(value: done, onChanged: (_) => _toggle(task),
            title: Text(task['title'] as String,
              style: TextStyle(decoration: done ? TextDecoration.lineThrough : null))));
        })),
    ]),
  );
}
