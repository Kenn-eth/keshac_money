import 'package:flutter/material.dart';

/// Typography for Moneta — Plus Jakarta Sans, three weights only.
///
/// Regular (400) for body, Medium (500) for labels/UI, Semibold (600) for
/// headings, scores, and the wordmark. The font files are bundled under
/// `assets/fonts/` and declared in `pubspec.yaml` against this family name.
abstract final class AppTypography {
  static const String fontFamily = 'PlusJakartaSans';

  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semibold = FontWeight.w600;

  /// Builds the app [TextTheme] with [color] applied to every role.
  ///
  /// Display / headline / title roles use Semibold (headings + scores),
  /// label roles use Medium (UI chrome), and body roles use Regular.
  static TextTheme textTheme(Color color) {
    TextStyle style(double size, FontWeight weight, double height) => TextStyle(
          fontFamily: fontFamily,
          fontSize: size,
          fontWeight: weight,
          height: height,
          color: color,
        );

    return TextTheme(
      displayLarge: style(40, semibold, 1.15),
      displayMedium: style(34, semibold, 1.15),
      displaySmall: style(28, semibold, 1.2),
      headlineLarge: style(26, semibold, 1.2),
      headlineMedium: style(22, semibold, 1.25),
      headlineSmall: style(20, semibold, 1.3),
      titleLarge: style(18, semibold, 1.3),
      titleMedium: style(16, medium, 1.4),
      titleSmall: style(14, medium, 1.4),
      bodyLarge: style(16, regular, 1.5),
      bodyMedium: style(14, regular, 1.5),
      bodySmall: style(12, regular, 1.45),
      labelLarge: style(14, medium, 1.2),
      labelMedium: style(12, medium, 1.2),
      labelSmall: style(11, medium, 1.2),
    );
  }
}
