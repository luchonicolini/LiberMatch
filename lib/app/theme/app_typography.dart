import 'package:flutter/material.dart';

/// Editorial typography system based on `docs/DESIGN_SYSTEM.md`.
///
/// - [editorialFamily] (`InstrumentSerif`): expressive titles, profile names,
///   and editorial pull quotes (rendered in its true 400/italic cuts to avoid
///   synthetic faux-bolding).
/// - [sansFamily] (`Manrope`): clean interface controls, navigation, and bios.
/// - [monoFamily] (`IBMPlexMono`): discrete counters, indices, and metadata
///   with tabular figures.
abstract final class AppTypography {
  static const editorialFamily = 'InstrumentSerif';
  static const sansFamily = 'Manrope';
  static const monoFamily = 'IBMPlexMono';

  static const TextTheme textTheme = TextTheme(
    displaySmall: TextStyle(
      fontFamily: editorialFamily,
      fontSize: 40,
      height: 1.05,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.3,
    ),
    headlineMedium: TextStyle(
      fontFamily: editorialFamily,
      fontSize: 32,
      height: 1.1,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.2,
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

  /// Italic editorial display style for prompts or subtle brand accents.
  static TextStyle editorialItalic({
    double fontSize = 22,
    Color? color,
    double height = 1.22,
  }) {
    return TextStyle(
      fontFamily: editorialFamily,
      fontStyle: FontStyle.italic,
      fontSize: fontSize,
      height: height,
      fontWeight: FontWeight.w400,
      color: color,
    );
  }
}
