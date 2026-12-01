import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

/// Centralized application themes built from provisional design tokens.
///
/// Palette and typography are exploratory. Screens should consume theme values
/// instead of hardcoding colors or text styles.
abstract final class AppTheme {
  static ThemeData get light =>
      _build(brightness: Brightness.light, colorScheme: _lightScheme);

  static ThemeData get dark =>
      _build(brightness: Brightness.dark, colorScheme: _darkScheme);

  static final ColorScheme _lightScheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.deepViolet,
        brightness: Brightness.light,
      ).copyWith(
        primary: AppColors.deepViolet,
        onPrimary: AppColors.white,
        secondary: AppColors.lavender,
        onSecondary: AppColors.ink,
        tertiary: AppColors.terracotta,
        onTertiary: AppColors.ink,
        surface: AppColors.warmPaper,
        onSurface: AppColors.ink,
      );

  static final ColorScheme _darkScheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.deepViolet,
        brightness: Brightness.dark,
      ).copyWith(
        primary: AppColors.lavender,
        onPrimary: AppColors.deepViolet,
        secondary: AppColors.terracotta,
        onSecondary: AppColors.ink,
        tertiary: AppColors.lavender,
        onTertiary: AppColors.deepViolet,
        surface: AppColors.ink,
        onSurface: AppColors.warmPaper,
      );

  static ThemeData _build({
    required Brightness brightness,
    required ColorScheme colorScheme,
  }) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      fontFamily: AppTypography.sansFamily,
      scaffoldBackgroundColor: colorScheme.surface,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
      hoverColor: Colors.transparent,
      textTheme: AppTypography.textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        labelTextStyle: WidgetStatePropertyAll(
          AppTypography.textTheme.labelLarge?.copyWith(
            color: colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
