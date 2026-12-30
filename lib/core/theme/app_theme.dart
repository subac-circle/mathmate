import 'package:flutter/material.dart';

class AppColors {
  static const blue = Color(0xFF012DB2);
  static const cream = Color(0xFFF4F0EB);
  static const coral = Color(0xFFE65747);
  static const black = Color(0xFF000000);
}

ThemeData buildTheme() {
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
  const size = Size.fromHeight(52);
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.blue).copyWith(
      primary: AppColors.blue,
      secondary: AppColors.coral,
      surface: AppColors.cream,
      onSurface: AppColors.black,
    ),
    scaffoldBackgroundColor: AppColors.cream,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.blue,
      foregroundColor: Colors.white,
      centerTitle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: size, shape: shape),
    ),
  );
}
