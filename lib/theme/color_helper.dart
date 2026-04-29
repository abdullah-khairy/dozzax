import 'package:flutter/material.dart';
import 'package:dozzax/theme/app_colors.dart';

/// دالة مساعدة للحصول على اللون بناءً على الوضع الحالي
class ColorHelper {
  static Color getBgColor(ThemeData theme) {
    return theme.brightness == Brightness.dark
        ? AppColors.darkBg
        : AppColors.lightBg;
  }

  static Color getSurfaceColor(ThemeData theme) {
    return theme.brightness == Brightness.dark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
  }

  static Color getTextColor(ThemeData theme) {
    return theme.brightness == Brightness.dark
        ? AppColors.darkText
        : AppColors.lightText;
  }

  static Color getSecondaryTextColor(ThemeData theme) {
    return theme.brightness == Brightness.dark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
  }

  static Color getSecondaryColor(ThemeData theme) {
    return theme.brightness == Brightness.dark
        ? AppColors.darkSecondary
        : AppColors.lightSecondary;
  }

  static Color getBorderColor(ThemeData theme) {
    return theme.brightness == Brightness.dark
        ? AppColors.darkBorder
        : AppColors.lightBorder;
  }

  static Gradient getGradient(ThemeData theme) {
    return theme.brightness == Brightness.dark
        ? AppColors.darkGradient
        : AppColors.lightGradient;
  }
}
