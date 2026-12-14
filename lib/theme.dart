import 'package:flutter/material.dart';

/// Vatandosh ilovasining asosiy ranglari (dizayn kanvasidagi bilan bir xil).
class AppColors {
  static const primary = Color(0xFF0A6A85);
  static const primaryDark = Color(0xFF084F63);
  static const primarySoft = Color(0xFFE3F1F5);
  static const green = Color(0xFF1B7A3D);
  static const greenText = Color(0xFF145C2E);
  static const greenSoft = Color(0xFFE8F4EC);
  static const amberText = Color(0xFF7A4A06);
  static const amberSoft = Color(0xFFFDF1DC);
  static const background = Color(0xFFF6F8F9);
  static const surface = Color(0xFFFFFFFF);
  static const text = Color(0xFF12212B);
  static const textMuted = Color(0xFF4A5A64);
  static const textSubtle = Color(0xFF5B6B75);
  static const border = Color(0xFFD3DDE2);
  static const chip = Color(0xFFF0F4F6);
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    surface: AppColors.surface,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: AppColors.text,
        fontSize: 20,
        fontWeight: FontWeight.w800,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.text,
        minimumSize: const Size.fromHeight(52),
        side: const BorderSide(color: AppColors.border, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
  );
}
