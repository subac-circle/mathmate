import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../shell/main_shell.dart';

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
        MaterialPageRoute<void>(builder: (_) => const MainShell()),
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
        body: CustomPaint(
          painter: _Waves(),
          child: SizedBox.expand(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image(image: AssetImage('assets/icon/logo.png'), width: 180),
              SizedBox(height: 20),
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
      ));
}

class _Waves extends CustomPainter {
  const _Waves();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    Path top(double y) => Path()
      ..lineTo(w, 0)
      ..lineTo(w, y * .4)
      ..quadraticBezierTo(w * .35, y * .4, 0, y)
      ..close();
    Path bottom(double y) => Path()
      ..moveTo(0, h - y)
      ..quadraticBezierTo(w * .35, h - y * .15, w, h - y * .55)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(top(h * .2), Paint()..color = AppColors.blue);
    canvas.drawPath(bottom(h * .17), Paint()..color = AppColors.coral);
    canvas.drawPath(bottom(h * .13), Paint()..color = AppColors.blue);
  }

  @override
  bool shouldRepaint(_Waves oldDelegate) => false;
}
