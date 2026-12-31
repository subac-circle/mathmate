import 'package:flutter/material.dart';

class AppColors {
  static const blue = Color(0xFF012DB2);
  static const cream = Color(0xFFF4F0EB);
  static const coral = Color(0xFFE65747);
  static const black = Color(0xFF000000);
}

ThemeData buildTheme({bool dark = false}) {
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
  const size = Size.fromHeight(52);
  final brightness = dark ? Brightness.dark : Brightness.light;
  final background = dark ? const Color(0xFF121318) : AppColors.cream;
  final card = dark ? const Color(0xFF1F212A) : Colors.white;
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.blue, brightness: brightness)
        .copyWith(
      // A lighter blue keeps text readable on the dark background.
      primary: dark ? const Color(0xFF9DB1FF) : AppColors.blue,
      secondary: AppColors.coral,
      surface: background,
      onSurface: dark ? Colors.white : AppColors.black,
    ),
    scaffoldBackgroundColor: background,
    cardTheme: CardThemeData(color: card),
    navigationBarTheme: NavigationBarThemeData(backgroundColor: card),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.blue,
      foregroundColor: Colors.white,
      centerTitle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: size,
        shape: shape,
        backgroundColor: AppColors.blue,
        foregroundColor: Colors.white,
      ),
    ),
  );
}
