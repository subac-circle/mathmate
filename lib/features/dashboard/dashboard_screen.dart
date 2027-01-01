import 'package:flutter/material.dart';

import '../../core/settings/app_prefs.dart';
import '../../services/sync_service.dart';
import '../account/account_screen.dart';
import '../calculator/calculator_screen.dart';
import '../exam/exam_screen.dart';
import '../home/home_screen.dart';
import '../students/students_screen.dart';
import '../tools/tool_screen.dart';

const _blue = Color(0xFF0A3FC4);
const _navy = Color(0xFF0B1F5C);
const _green = Color(0xFF7BE33B);

typedef _Item = (IconData, String, String, Color, VoidCallback);

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void open(Widget page) => Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => page))
            .then((_) {
          if (context.mounted) (context as Element).markNeedsBuild();
        });
    void calculator([int tab = 0]) => open(CalculatorScreen(tab: tab));

    final items = <_Item>[
      (
        Icons.groups,
        'My Groups',
        tr('Arag kooxahaaga', 'View your groups'),
        const Color(0xFF0B5CF0),
        () => open(const HomeScreen())
      ),
      (
        Icons.calculate,
        'Calculator',
        tr('Si fudud u xisaabi', 'Calculate easily'),
        const Color(0xFF0DA52B),
        calculator
      ),
      (
        Icons.edit_document,
        tr('Imtixaan', 'Exam'),
        tr('Samee imtixaan', 'Take a test'),
        const Color(0xFF6A1FE0),
        () => open(const ExamScreen())
      ),
      (
        Icons.school,
        tr('Ardayda', 'Students'),
        tr('Maaree ardayda', 'Manage students'),
        const Color(0xFFF57C00),
        () => open(const StudentsScreen())
      ),
      (
        Icons.info,
        'About',
        tr('Ku saabsan app-ka', 'App information'),
        const Color(0xFF0A75F0),
        () => showDialog<void>(
              context: context,
              builder: (_) => const AlertDialog(
                title: Text('MathMate 0.6.0'),
                content: Text('Math Teacher Assistant'),
              ),
            )
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FE),
      appBar: AppBar(
        backgroundColor: _blue,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.calculate, size: 38),
          SizedBox(width: 8),
          Text.rich(
            TextSpan(text: 'Math', children: [
              TextSpan(text: 'Mate', style: TextStyle(color: _green)),
            ]),
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
          ),
        ]),
      ),
      drawer: Drawer(
        child: ListView(children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: _blue),
            child: Image.asset('assets/icon/logo.png'),
          ),
          for (final (icon, label, _, color, tap) in [
            ...items,
            (
              syncService.signedIn ? Icons.logout : Icons.person,
              syncService.signedIn ? 'Sign out' : 'Sign up / Login',
              '',
              const Color(0xFFE8103E),
              () => open(const AccountScreen())
            ),
          ])
            ListTile(
              leading: Icon(icon, color: color),
              title: Text(label),
              onTap: () {
                Navigator.pop(context);
                tap();
              },
            ),
        ]),
      ),
      body: ListView(padding: const EdgeInsets.all(14), children: [
        Image.asset('assets/home/banner.png'),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          childAspectRatio: 1.5,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [for (final item in items.take(4)) _card(item)],
        ),
        const SizedBox(height: 12),
        SizedBox(height: 112, child: _card(items.last)),
        const SizedBox(height: 12),
        _panel(
          Icons.bolt,
          tr('Qalab Degdeg ah', 'Quick Tools'),
          calculator,
          Row(children: [
            _tool('√x', 'Square Root', const Color(0xFF0B5CF0),
                () => open(ToolScreen('Square Root', squareRoot))),
            _tool('%', 'Percentage', const Color(0xFF0DA52B),
                () => open(ToolScreen('Percentage', percentage))),
            _tool('½', 'Fractions', const Color(0xFF6A1FE0),
                () => calculator(2)),
            _tool('△', 'Geometry', const Color(0xFFF57C00),
                () => open(ToolScreen('Geometry', geometry))),
          ]),
        ),
        const SizedBox(height: 12),
        _panel(
          Icons.schedule,
          tr('Dhaqdhaqaaqa', 'Recent Activity'),
          () => open(const ExamScreen()),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: const Color(0xFFDCE9FB),
                borderRadius: BorderRadius.circular(16)),
            child: Row(children: [
              Image.asset('assets/home/trophy.png', width: 60),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                    tr('Sii wad!\nSi fiican ayaad u shaqaynaysaa.',
                        'Keep going!\nYou’re doing great in MathMate!'),
                    style: const TextStyle(color: _navy)),
              ),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _card(_Item item) {
    final (icon, title, subtitle, color, tap) = item;
    return Material(
      color: Color.lerp(color, Colors.white, .91),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: Color.lerp(color, Colors.white, .75)!),
      ),
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      child: InkWell(
        onTap: tap,
        child: Stack(children: [
          Positioned(
            right: -30,
            top: -45,
            child: CircleAvatar(
                radius: 60,
                backgroundColor: Color.lerp(color, Colors.white, .8)),
          ),
          Positioned(
              left: 16, top: 8, child: Icon(icon, size: 54, color: color)),
          Positioned(
            left: 16,
            right: 48,
            bottom: 8,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (text, size, weight) in [
                  (title, 17.0, FontWeight.w800),
                  (subtitle, 12.0, FontWeight.w500),
                ])
                  FittedBox(
                    child: Text(text,
                        style: TextStyle(
                            color: _navy,
                            fontSize: size,
                            fontWeight: weight)),
                  ),
              ],
            ),
          ),
          Positioned(
            right: 10,
            bottom: 12,
            child: CircleAvatar(
              radius: 14,
              backgroundColor: color,
              child: const Icon(Icons.chevron_right, color: Colors.white),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _panel(
          IconData icon, String title, VoidCallback seeAll, Widget child) =>
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(22)),
        child: Column(children: [
          Row(children: [
            Icon(icon, color: _blue),
            const SizedBox(width: 6),
            Expanded(
              child: Text(title,
                  style: const TextStyle(
                      color: _navy,
                      fontSize: 16,
                      fontWeight: FontWeight.w800)),
            ),
            TextButton(
              onPressed: seeAll,
              style: TextButton.styleFrom(foregroundColor: _blue),
              child: const Text('See All ›'),
            ),
          ]),
          child,
        ]),
      );

  Widget _tool(String symbol, String label, Color color, VoidCallback tap) =>
      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Material(
            color: Color.lerp(color, Colors.white, .88),
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: tap,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Column(children: [
                  Text(symbol,
                      style: TextStyle(
                          color: color,
                          fontSize: 28,
                          fontWeight: FontWeight.w900)),
                  FittedBox(
                    child: Text(label,
                        style: const TextStyle(
                            color: _navy,
                            fontSize: 11,
                            fontWeight: FontWeight.w700)),
                  ),
                ]),
              ),
            ),
          ),
        ),
      );
}
