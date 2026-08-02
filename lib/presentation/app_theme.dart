import 'package:flutter/material.dart';

/// Centralised colour palette for the app.
class AppColors {
  AppColors._();

  static const bg = Color(0xFF101418);
  static const surface = Color(0xFF1A2026);
  static const surfaceHigh = Color(0xFF232B33);
  static const accent = Color(0xFF4DA6FF);
  static const accentDim = Color(0xFF2A4A6B);
  static const operator = Color(0xFFF5A623);
  static const danger = Color(0xFFE5484D);
  static const success = Color(0xFF2EB872);
  static const textPrimary = Color(0xFFEAF0F6);
  static const textSecondary = Color(0xFF9AA8B5);
  static const textFaint = Color(0xFF5C6A77);
  static const border = Color(0xFF2E3842);
}

ThemeData buildAppTheme() {
  const scheme = ColorScheme.dark(
    primary: AppColors.accent,
    onPrimary: Colors.white,
    secondary: AppColors.operator,
    onSecondary: Colors.black,
    surface: AppColors.surface,
    onSurface: AppColors.textPrimary,
    error: AppColors.danger,
    onError: Colors.white,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.bg,
    splashFactory: InkSparkle.splashFactory,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bg,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      centerTitle: true,
    ),
    textTheme: const TextTheme(
      bodyMedium: TextStyle(color: AppColors.textPrimary),
      bodyLarge: TextStyle(color: AppColors.textPrimary),
      titleLarge: TextStyle(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    ),
    dividerColor: AppColors.border,
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.surfaceHigh,
      contentTextStyle: TextStyle(color: AppColors.textPrimary),
      behavior: SnackBarBehavior.floating,
    ),
  );
}
