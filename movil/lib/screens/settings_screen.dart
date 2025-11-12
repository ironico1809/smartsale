import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      'Tema',
      'Idioma',
      'Permisos micrófono',
      'Notificaciones',
      'Acerca de',
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView.separated(
        itemCount: items.length,
        separatorBuilder: (_, __) => const Divider(height: 0),
        itemBuilder: (_, i) => ListTile(
          title: Text(items[i]),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {}, // mock
        ),
      ),
    );
  }
}
