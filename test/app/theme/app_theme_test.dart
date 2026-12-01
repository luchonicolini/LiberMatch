import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:libermatch/app/theme/app_colors.dart';
import 'package:libermatch/app/theme/app_theme.dart';
import 'package:libermatch/app/theme/app_typography.dart';

void main() {
  test('light and dark themes use the provisional palette', () {
    expect(AppTheme.light.brightness, Brightness.light);
    expect(AppTheme.light.colorScheme.surface, AppColors.warmPaper);
    expect(AppTheme.light.colorScheme.onSurface, AppColors.ink);
    expect(AppTheme.light.splashFactory, NoSplash.splashFactory);

    expect(AppTheme.dark.brightness, Brightness.dark);
    expect(AppTheme.dark.colorScheme.surface, AppColors.ink);
    expect(AppTheme.dark.colorScheme.onSurface, AppColors.warmPaper);
  });

  test('editorial typography maps display, interface, and mono families', () {
    expect(
      AppTheme.light.textTheme.displaySmall?.fontFamily,
      AppTypography.editorialFamily,
    );
    expect(
      AppTheme.light.textTheme.bodyLarge?.fontFamily,
      AppTypography.sansFamily,
    );
    expect(AppTypography.mono().fontFamily, AppTypography.monoFamily);
  });

  test('key text pairs meet WCAG AA contrast', () {
    _expectAa(
      AppTheme.light.colorScheme.primary,
      AppTheme.light.colorScheme.onPrimary,
    );
    _expectAa(
      AppTheme.light.colorScheme.secondary,
      AppTheme.light.colorScheme.onSecondary,
    );
    _expectAa(
      AppTheme.light.colorScheme.surface,
      AppTheme.light.colorScheme.onSurface,
    );
    _expectAa(
      AppTheme.dark.colorScheme.primary,
      AppTheme.dark.colorScheme.onPrimary,
    );
    _expectAa(
      AppTheme.dark.colorScheme.secondary,
      AppTheme.dark.colorScheme.onSecondary,
    );
    _expectAa(
      AppTheme.dark.colorScheme.surface,
      AppTheme.dark.colorScheme.onSurface,
    );
  });
}

void _expectAa(Color background, Color foreground) {
  final ratio = _contrastRatio(background, foreground);
  expect(
    ratio,
    greaterThanOrEqualTo(4.5),
    reason: 'contrast ratio was ${ratio.toStringAsFixed(2)}:1',
  );
}

double _contrastRatio(Color a, Color b) {
  final luminanceA = a.computeLuminance();
  final luminanceB = b.computeLuminance();
  final lighter = luminanceA > luminanceB ? luminanceA : luminanceB;
  final darker = luminanceA > luminanceB ? luminanceB : luminanceA;

  return (lighter + 0.05) / (darker + 0.05);
}
