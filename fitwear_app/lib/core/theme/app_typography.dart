import 'package:material_ui/material_ui.dart';

/// Serif display + sans body, per script. Latin: Fraunces / Manrope.
/// Arabic: Amiri / IBM Plex Sans Arabic. The other script is the fallback, so
/// mixed text (an Arabic title with an English brand name) still renders well.
/// Serif is used only at 20 px and above; 1.2 type scale on a 16 px base.
abstract final class AppTypography {
  static const _frauncesFamily = 'Fraunces';
  static const _manropeFamily = 'Manrope';
  static const _amiriFamily = 'Amiri';
  static const _plexArabicFamily = 'IBMPlexSansArabic';

  static TextTheme textTheme({required bool isArabic, required Color color}) {
    final display = isArabic ? _amiriFamily : _frauncesFamily;
    final body = isArabic ? _plexArabicFamily : _manropeFamily;
    final displayFallback = isArabic ? const [_frauncesFamily] : const [_amiriFamily];
    final bodyFallback = isArabic ? const [_manropeFamily] : const [_plexArabicFamily];

    TextStyle serif(double size, FontWeight weight, double height, {double spacing = 0}) =>
        TextStyle(
          fontFamily: display,
          fontFamilyFallback: displayFallback,
          fontSize: size,
          fontWeight: weight,
          // Fraunces and Manrope are variable fonts: the weight axis must be set explicitly.
          fontVariations: [FontVariation.weight(weight.value.toDouble())],
          height: height,
          letterSpacing: spacing,
          color: color,
        );

    TextStyle sans(double size, FontWeight weight, double height, {double spacing = 0}) =>
        TextStyle(
          fontFamily: body,
          fontFamilyFallback: bodyFallback,
          fontSize: size,
          fontWeight: weight,
          fontVariations: [FontVariation.weight(weight.value.toDouble())],
          height: height,
          letterSpacing: spacing,
          color: color,
        );

    // Arabic script needs more line height and no negative tracking.
    final tight = isArabic ? 0.0 : -0.4;
    final headingHeight = isArabic ? 1.45 : 1.2;

    return TextTheme(
      displayLarge: serif(48, FontWeight.w600, headingHeight, spacing: tight),
      displayMedium: serif(40, FontWeight.w600, headingHeight, spacing: tight),
      displaySmall: serif(33, FontWeight.w600, headingHeight, spacing: tight),
      headlineLarge: serif(33, FontWeight.w600, headingHeight, spacing: tight),
      headlineMedium: serif(28, FontWeight.w600, headingHeight),
      headlineSmall: serif(23, FontWeight.w600, headingHeight),
      titleLarge: serif(20, FontWeight.w600, headingHeight),
      titleMedium: sans(16, FontWeight.w600, 1.4),
      titleSmall: sans(14, FontWeight.w600, 1.4),
      bodyLarge: sans(16, FontWeight.w400, 1.5),
      bodyMedium: sans(14, FontWeight.w400, 1.5),
      bodySmall: sans(12, FontWeight.w400, 1.45),
      labelLarge: sans(14, FontWeight.w600, 1.3, spacing: 0.1),
      labelMedium: sans(12, FontWeight.w600, 1.3, spacing: 0.2),
      labelSmall: sans(11, FontWeight.w600, 1.3, spacing: 0.3),
    );
  }

  /// The "FitWear" wordmark: geometric sans with a heavier "Wear", like the logo.
  static TextStyle wordmark({required Color color, required FontWeight weight}) => TextStyle(
    fontFamily: _manropeFamily,
    fontSize: 34,
    height: 1.1,
    letterSpacing: -0.6,
    fontWeight: weight,
    fontVariations: [FontVariation.weight(weight.value.toDouble())],
    color: color,
  );
}
