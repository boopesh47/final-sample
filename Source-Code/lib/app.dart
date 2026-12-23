import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';

/// Root widget for AccessMap. State wiring and navigation are expanded in M1.
class AccessMapApp extends StatelessWidget {
  const AccessMapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AccessMap',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const _ShellPlaceholder(),
    );
  }
}

class _ShellPlaceholder extends StatefulWidget {
  const _ShellPlaceholder();

  @override
  State<_ShellPlaceholder> createState() => _ShellPlaceholderState();
}

class _ShellPlaceholderState extends State<_ShellPlaceholder> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AccessMap')),
      body: Center(
        child: Text('Tab $_index - project scaffold ready'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.list_alt), label: 'Reports'),
          NavigationDestination(icon: Icon(Icons.add_a_photo_outlined), label: 'Report'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Board'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Activity'),
        ],
      ),
    );
  }
}
