import 'package:material_ui/material_ui.dart';

/// Brand palette measured from the FitWear logo. The only file with raw
/// colour values; widgets read colours from the theme.
abstract final class BrandColors {
  static const crimson = Color(0xFFC22A44);
  static const wine = Color(0xFF8B1B31);
  static const rose = Color(0xFFE96D7D); // decorative only: fails text contrast on cream
  static const ink = Color(0xFF310D14);
  static const cream = Color(0xFFF8F7F3);
  static const white = Color(0xFFFFFFFF);

  // Dark theme anchors (wine-black surfaces, light crimson primary).
  static const nightSurface = Color(0xFF1A1113);
  static const nightPrimary = Color(0xFFFFB2BA);
  static const nightOnPrimary = Color(0xFF5C0F20);
  static const nightText = Color(0xFFF1DEE0);
  static const nightMutedText = Color(0xFFB5A2A5);

  static const mutedText = Color(0xFF6B5A5D);
}

/// Status colours. Errors always come with an icon and text, because the
/// error red is close to the brand crimson.
abstract final class StatusColors {
  static const successLight = Color(0xFF1E7A46);
  static const successDark = Color(0xFF7DDBA0);
  static const warningLight = Color(0xFF8A5A00);
  static const warningDark = Color(0xFFF3C26B);
}
