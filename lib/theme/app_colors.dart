import 'package:flutter/material.dart';

/// نظام الألوان الشامل للتطبيق
class AppColors {
  static Color text(BuildContext context) =>
      Theme.of(context).colorScheme.onSurface;

  static Color secondaryText(BuildContext context) =>
      Theme.of(context).colorScheme.onSurfaceVariant;

  static Color surface(BuildContext context) =>
      Theme.of(context).colorScheme.surface;

  static Color background(BuildContext context) =>
      Theme.of(context).scaffoldBackgroundColor;

  static Gradient pageGradient(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isDark
          ? [const Color(0xFF211D46), darkBg]
          : [const Color(0xFFF0EFFF), lightBg],
    );
  }

  // Dark Mode Colors
  static const Color darkBg = Color(0xFF0A0A0A); // أسود فاخر
  static const Color darkSurface = Color(0xFF151515); // رمادي غامق
  static const Color darkSecondary = Color(0xFF1A1A2E); // أزرق غامق
  static const Color darkText = Color(0xFFFFFFFF); // أبيض
  static const Color darkTextSecondary = Color(0xFFFFFFB2); // أبيض مع شفافية

  // Light Mode Colors
  static const Color lightBg = Color(0xFFFAFAFA); // أبيض فاتح جداً
  static const Color lightSurface = Color(0xFFFFFFFF); // أبيض
  static const Color lightSecondary = Color(0xFFF5F5F5); // رمادي خفيف جداً
  static const Color lightText = Color(0xFF1A1A2E); // أسود غامق
  static const Color lightTextSecondary = Color(0xFF666666); // رمادي

  // Primary Colors (Same for both)
  static const Color primary = Color(0xFF6C63FF); // بنفسجي الرئيسي
  static const Color primaryLight = Color(0xFF7E78FF); // بنفسجي فاتح
  static const Color primaryDark = Color(0xFF4C45CC); // بنفسجي غامق

  // Accent Colors
  static const Color success = Color(0xFF00D9A3); // أخضر
  static const Color warning = Color(0xFFFFA500); // برتقالي
  static const Color error = Color(0xFFFF6B6B); // أحمر
  static const Color info = Color(0xFF00D9FF); // أزرق فاتح

  // Gradient Colors
  static const Gradient darkGradient = LinearGradient(
    colors: [Color(0xFF1A1A2E), Color(0xFF0A0A0A)],
  );

  static const Gradient lightGradient = LinearGradient(
    colors: [Color(0xFFFAFAFA), Color(0xFFFFFFFF)],
  );

  // Border Colors
  static const Color darkBorder = Color(0xFF2A2A3E);
  static const Color lightBorder = Color(0xFFE0E0E0);
}

/// Theme Data للتطبيق
class AppTheme {
  // Dark Theme
  static ThemeData darkTheme() {
    return ThemeData.dark().copyWith(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.darkBg,
      primaryColor: AppColors.primary,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.darkSecondary,
        surface: AppColors.darkSurface,
        background: AppColors.darkBg,
        error: AppColors.error,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkSurface,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        elevation: 2,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
    );
  }

  // Light Theme
  static ThemeData lightTheme() {
    return ThemeData.light().copyWith(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.lightBg,
      primaryColor: AppColors.primary,
      brightness: Brightness.light,
      colorScheme: ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.lightSecondary,
        surface: AppColors.lightSurface,
        background: AppColors.lightBg,
        error: AppColors.error,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.lightSurface,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightSurface,
        elevation: 2,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightSecondary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
    );
  }
}
