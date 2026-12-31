import 'package:flutter/material.dart';

import 'core/settings/app_prefs.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/group_repository.dart';
import 'features/splash/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    appPrefs.value = await repository.loadPrefs();
  } catch (e) {
    debugPrint('Could not load preferences: $e');
  }
  runApp(const MathMateApp());
}

class MathMateApp extends StatelessWidget {
  const MathMateApp({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<AppPrefs>(
        valueListenable: appPrefs,
        builder: (context, prefs, _) => MaterialApp(
          title: 'MathMate',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(dark: prefs.dark),
          home: const SplashScreen(),
        ),
      );
}
