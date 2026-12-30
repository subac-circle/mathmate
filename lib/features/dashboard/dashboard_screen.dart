import 'package:flutter/material.dart';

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
      (Icons.groups, 'My Groups', () => open(const HomeScreen())),
      (Icons.calculate, 'Calculator', () => open(const CalculatorScreen())),
      (
        Icons.info,
        'About',
        () => showAboutDialog(
            context: context,
            applicationName: 'MathMate',
            applicationVersion: '0.3.0')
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
              leading: Icon(icon, color: AppColors.blue),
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
              color: Colors.white,
              child: InkWell(
                onTap: tap,
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: 56, color: AppColors.blue),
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
