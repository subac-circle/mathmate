import 'package:flutter/material.dart';

import '../../core/settings/app_prefs.dart';
import '../../core/theme/app_theme.dart';
import '../calculator/calculator_screen.dart';
import '../account/account_screen.dart';
import '../../services/sync_service.dart';
import '../exam/exam_screen.dart';
import '../home/home_screen.dart';
import '../students/students_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void open(Widget page) => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => page))
        .then((_) {
      if (context.mounted) (context as Element).markNeedsBuild();
    });
    final items = <(IconData, String, VoidCallback)>[
      (Icons.groups, tr('Kooxahayga', 'My Groups'), () => open(const HomeScreen())),
      (Icons.calculate, tr('Xisaabiye', 'Calculator'), () => open(const CalculatorScreen())),
      (Icons.quiz, tr('Imtixaan', 'Exam'), () => open(const ExamScreen())),
      (Icons.school, tr('Ardayda', 'Students'), () => open(const StudentsScreen())),
      (Icons.person, syncService.signedIn ? tr('Ka bax (Sign out)', 'Sign out') : 'Sign up / Login', () => open(const AccountScreen())),
      (
        Icons.info,
        tr('Ku saabsan', 'About'),
        () => showAboutDialog(
            context: context,
            applicationName: 'MathMate',
            applicationVersion: '0.5.0')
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
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
              color: const Color(0xFF14463C),
              border: Border.all(color: const Color(0xFFB9824A), width: 6),
              borderRadius: BorderRadius.circular(12)),
          child: const Text('Math\nMade Easy!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 28)),
        ),
        const SizedBox(height: 12),
        GridView.count(
        crossAxisCount: 2,
        childAspectRatio: 1.3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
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
        Card(
          child: ListTile(
            leading: const Icon(Icons.rocket_launch, color: AppColors.coral),
            title: Text(tr('Samee Xisaab Cusub', 'Generate New Exercises')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => open(const HomeScreen()),
          ),
        ),
      ]),
    );
  }
}
