import 'package:flutter/material.dart';

import 'tokens.dart';

/// Inter for Latin script, Noto Sans Devanagari (Hindi, Marathi) and
/// Noto Sans Gujarati as fallbacks. Font files are added to the apps in a
/// later sprint; until then the platform fonts are used.
const _fontFallback = ['Noto Sans Devanagari', 'Noto Sans Gujarati'];

ThemeData buildAanganTheme({bool guard = false}) {
  final scheme = ColorScheme.fromSeed(
    seedColor: AanganColors.brand,
    primary: AanganColors.brand,
    error: AanganColors.danger,
    surface: AanganColors.surface,
    onSurface: AanganColors.ink,
  );
  final minTap = guard ? AanganTouch.guard : AanganTouch.min;
  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AanganRadius.md),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AanganColors.background,
    fontFamily: 'Inter',
    fontFamilyFallback: _fontFallback,
    textTheme: Typography.blackMountainView.apply(
      bodyColor: AanganColors.ink,
      displayColor: AanganColors.ink,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AanganColors.background,
      foregroundColor: AanganColors.ink,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: AanganColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AanganRadius.lg),
        side: const BorderSide(color: AanganColors.border),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: Size(minTap, minTap),
        shape: buttonShape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: Size(minTap, minTap),
        shape: buttonShape,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AanganColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AanganRadius.md),
        borderSide: const BorderSide(color: AanganColors.border),
      ),
    ),
  );
}
