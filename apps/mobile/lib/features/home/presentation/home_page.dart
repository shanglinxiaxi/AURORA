import 'package:flutter/material.dart';
import '../../tasks/presentation/tasks_page.dart';
import '../../memory/presentation/memory_page.dart';
import '../../settings/presentation/settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  int _index = 0;
  final _pages = const [TasksPage(), MemoryPage(), SettingsPage()];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('AURORA')),
    body: _pages[_index],
    bottomNavigationBar: NavigationBar(
      selectedIndex: _index,
      onDestinationSelected: (value) => setState(() => _index = value),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.check_circle_outline), label: 'Tasks'),
        NavigationDestination(icon: Icon(Icons.bookmark_outline), label: 'Memory'),
        NavigationDestination(icon: Icon(Icons.tune), label: 'Settings'),
      ],
    ),
  );
}
