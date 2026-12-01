import 'package:flutter/material.dart';

/// Typography system based on `docs/DESIGN_SYSTEM.md`.
///
/// - [displayFamily] (`Figtree`): bold, approachable geometric-humanist sans
///   for profile names, screen headings, and primary brand titles.
/// - [sansFamily] (`Figtree`): clean interface controls, navigation, and bios.
/// - [monoFamily] (`IBMPlexMono`): discrete counters, indices, and metadata
///   with tabular figures.
abstract final class AppTypography {
  static const displayFamily = 'Figtree';
  static const sansFamily = 'Figtree';
  static const monoFamily = 'IBMPlexMono';

  static const TextTheme textTheme = TextTheme(
    displaySmall: TextStyle(
      fontFamily: displayFamily,
      fontSize: 36,
      height: 1.08,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.6,
    ),
    headlineMedium: TextStyle(
      fontFamily: displayFamily,
      fontSize: 28,
      height: 1.12,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.4,
    ),
    titleLarge: TextStyle(
      fontFamily: sansFamily,
      fontSize: 22,
      height: 1.25,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
    ),
    titleMedium: TextStyle(
      fontFamily: sansFamily,
      fontSize: 16,
      height: 1.35,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: TextStyle(
      fontFamily: sansFamily,
      fontSize: 16,
      height: 1.52,
      fontWeight: FontWeight.w400,
    ),
    bodyMedium: TextStyle(
      fontFamily: sansFamily,
      fontSize: 14,
      height: 1.46,
      fontWeight: FontWeight.w400,
    ),
    labelLarge: TextStyle(
      fontFamily: sansFamily,
      fontSize: 14,
      height: 1.2,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.1,
    ),
  );

  /// Monospaced metadata style with tabular numerals (e.g. `01 / 03 hoy`).
  static TextStyle mono({
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double letterSpacing = 0.2,
  }) {
    return TextStyle(
      fontFamily: monoFamily,
      fontSize: fontSize,
      height: 1.2,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  /// Italic display style for prompts or subtle brand accents.
  static TextStyle editorialItalic({
    double fontSize = 20,
    Color? color,
    double height = 1.28,
  }) {
    return TextStyle(
      fontFamily: displayFamily,
      fontStyle: FontStyle.italic,
      fontSize: fontSize,
      height: height,
      fontWeight: FontWeight.w500,
      color: color,
    );
  }
}
