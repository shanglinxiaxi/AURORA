import 'package:flutter/material.dart';
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: const [
    Text('Settings', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
    SizedBox(height: 12),
    ListTile(leading: Icon(Icons.offline_bolt_outlined), title: Text('Local-first mode'),
      subtitle: Text('Core prototype data is stored on this device.')),
    ListTile(leading: Icon(Icons.cloud_outlined), title: Text('Cloud connection'),
      subtitle: Text('Not configured in this development build.')),
    ListTile(leading: Icon(Icons.privacy_tip_outlined), title: Text('Privacy'),
      subtitle: Text('Do not store sensitive information in this prototype.')),
  ]);
}
