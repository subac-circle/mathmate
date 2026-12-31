import 'package:flutter/material.dart';

import '../../core/settings/app_prefs.dart';
import '../../core/theme/app_theme.dart';
import '../calculator/calculator_screen.dart';
import '../home/home_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void open(Widget page) => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => page));
    final items = <(IconData, String, VoidCallback)>[
      (Icons.groups, tr('Kooxahayga', 'My Groups'), () => open(const HomeScreen())),
      (Icons.calculate, tr('Xisaabiye', 'Calculator'), () => open(const CalculatorScreen())),
      (
        Icons.info,
        tr('Ku saabsan', 'About'),
        () => showAboutDialog(
            context: context,
            applicationName: 'MathMate',
            applicationVersion: '0.4.0')
      ),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('MathMate')),
      drawer: Drawer(
        child: ListView(children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: AppColors.blue),
            child: Image.asset('assets/icon/logo.png'),
          ),
          for (final (icon, label, tap) in items)
            ListTile(
              leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
              title: Text(label),
              onTap: () {
                Navigator.pop(context);
                tap();
              },
            ),
        ]),
      ),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        children: [
          for (final (icon, label, tap) in items)
            Card(
              child: InkWell(
                onTap: tap,
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon,
                          size: 56,
                          color: Theme.of(context).colorScheme.primary),
                      Text(label,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ]),
              ),
            ),
        ],
      ),
    );
  }
}
