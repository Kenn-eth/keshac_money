import 'package:flutter/material.dart';

/// Central palette for Moneta.
///
/// Every colour used in the app MUST come from here — no inline `Color(0x...)`
/// or `Colors.*` literals anywhere else in the codebase. The six brand tokens
/// below are defined in the brand brief; the neutral/semantic tokens beneath
/// them are the minimum needed to build accessible light and dark themes and
/// are derived to sit alongside the brand colours.
abstract final class AppColors {
  // --- Brand tokens (see brand brief, section 2) -------------------------
  /// Primary brand green — buttons, active states, brand mark.
  static const Color brand = Color(0xFF1E5E41);

  /// Light green surfaces, success backgrounds.
  static const Color brandLight = Color(0xFFE8F5ED);

  /// Secondary accent — warmth, savings wins, highlights.
  static const Color amber = Color(0xFFC4861A);

  /// Light amber surfaces.
  static const Color amberLight = Color(0xFFFDF0DC);

  /// Primary text (light mode) and background (dark mode).
  static const Color dark = Color(0xFF1A1D1B);

  /// App background (light mode).
  static const Color offWhite = Color(0xFFF7F5F0);

  // --- Derived neutrals --------------------------------------------------
  /// Card / elevated surface on the light background.
  static const Color surfaceLight = Color(0xFFFFFFFF);

  /// Card / elevated surface on the dark background.
  static const Color surfaceDark = Color(0xFF242826);

  /// Muted secondary text on light surfaces.
  static const Color mutedLight = Color(0xFF5C615E);

  /// Muted secondary text on dark surfaces.
  static const Color mutedDark = Color(0xFFB4B8B5);

  /// Hairline borders / dividers (light).
  static const Color borderLight = Color(0xFFE4E1DA);

  /// Hairline borders / dividers (dark).
  static const Color borderDark = Color(0xFF353A37);

  // --- Semantic tokens ---------------------------------------------------
  /// Positive movement — savings wins, score increases.
  static const Color positive = brand;

  /// Negative movement — overspend, predatory APR warnings.
  static const Color negative = Color(0xFFB3261E);

  /// On-brand foreground (text/icons on a [brand] fill).
  static const Color onBrand = Color(0xFFFFFFFF);
}
