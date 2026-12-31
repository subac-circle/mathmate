import 'package:flutter/material.dart';

import '../../core/settings/app_prefs.dart';
import '../dashboard/dashboard_screen.dart';
import '../history/history_screen.dart';
import '../settings/settings_screen.dart';

/// Bottom navigation: Home, History and Settings.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<AppPrefs>(
        valueListenable: appPrefs,
        builder: (context, prefs, _) {
          // The key rebuilds the page when the language changes.
          final key = ValueKey('$_index-${prefs.somali}');
          return Scaffold(
            body: switch (_index) {
              0 => DashboardScreen(key: key),
              1 => HistoryScreen(key: key),
              _ => SettingsScreen(key: key),
            },
            bottomNavigationBar: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: [
                NavigationDestination(
                    icon: const Icon(Icons.home_outlined),
                    selectedIcon: const Icon(Icons.home),
                    label: tr('Hoyga', 'Home')),
                NavigationDestination(
                    icon: const Icon(Icons.history),
                    label: tr('Taariikh', 'History')),
                NavigationDestination(
                    icon: const Icon(Icons.settings_outlined),
                    selectedIcon: const Icon(Icons.settings),
                    label: tr('Habayn', 'Settings')),
              ],
            ),
          );
        },
      );
}
