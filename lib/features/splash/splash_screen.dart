import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../home/home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), () {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('+  −\n×  ÷',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900)),
              Icon(Icons.menu_book_rounded, size: 120, color: AppColors.blue),
              Text.rich(
                TextSpan(children: [
                  TextSpan(
                      text: 'Math', style: TextStyle(color: AppColors.blue)),
                  TextSpan(
                      text: 'Mate', style: TextStyle(color: AppColors.coral)),
                ]),
                style: TextStyle(fontSize: 44, fontWeight: FontWeight.w900),
              ),
              Text('Math Teacher Assistant', style: TextStyle(fontSize: 18)),
              SizedBox(height: 16),
              Text('Generate • Practice • Check',
                  style: TextStyle(
                      color: AppColors.blue, fontStyle: FontStyle.italic)),
              SizedBox(height: 32),
              CircularProgressIndicator(),
            ],
          ),
        ),
      );
}
