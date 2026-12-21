import 'package:fit_wear/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 colour schemes. Tonal roles come from the crimson seed; the key
/// brand roles are pinned to the logo colours.
abstract final class AppColorSchemes {
  static final ColorScheme light =
      ColorScheme.fromSeed(
        seedColor: BrandColors.crimson,
        dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
      ).copyWith(
        primary: BrandColors.crimson,
        onPrimary: BrandColors.white,
        primaryContainer: const Color(0xFFFFDADD),
        onPrimaryContainer: BrandColors.wine,
        secondary: BrandColors.wine,
        onSecondary: BrandColors.white,
        secondaryContainer: const Color(0xFFF6E3E5),
        onSecondaryContainer: BrandColors.ink,
        surface: BrandColors.cream,
        onSurface: BrandColors.ink,
        onSurfaceVariant: BrandColors.mutedText,
        surfaceContainerLowest: BrandColors.white,
        surfaceContainerLow: const Color(0xFFF3F0EA),
        surfaceContainer: const Color(0xFFEEEAE3),
        surfaceContainerHigh: const Color(0xFFE8E3DC),
        surfaceContainerHighest: const Color(0xFFE2DDD5),
        outline: const Color(0xFF8C7A7D),
        outlineVariant: const Color(0xFFE2D6D7),
        error: const Color(0xFFBA1A1A),
        onError: BrandColors.white,
        shadow: BrandColors.ink,
      );

  static final ColorScheme dark =
      ColorScheme.fromSeed(
        seedColor: BrandColors.crimson,
        brightness: Brightness.dark,
        dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
      ).copyWith(
        primary: BrandColors.nightPrimary,
        onPrimary: BrandColors.nightOnPrimary,
        primaryContainer: BrandColors.wine,
        onPrimaryContainer: const Color(0xFFFFDADD),
        secondary: const Color(0xFFE7BDC2),
        onSecondary: const Color(0xFF44262B),
        secondaryContainer: const Color(0xFF5D3F44),
        onSecondaryContainer: const Color(0xFFFFDADD),
        surface: BrandColors.nightSurface,
        onSurface: BrandColors.nightText,
        onSurfaceVariant: BrandColors.nightMutedText,
        surfaceContainerLowest: const Color(0xFF140C0E),
        surfaceContainerLow: const Color(0xFF221719),
        surfaceContainer: const Color(0xFF2A1D20),
        surfaceContainerHigh: const Color(0xFF33262A),
        surfaceContainerHighest: const Color(0xFF3E3034),
        outline: const Color(0xFFA08C8F),
        outlineVariant: const Color(0xFF524346),
        error: const Color(0xFFFFB4AB),
        onError: const Color(0xFF690005),
        shadow: Colors.black,
      );
}
