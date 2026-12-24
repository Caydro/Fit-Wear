import 'package:fit_wear/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// 4/8 pt spacing scale. Use these instead of literal paddings.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// How round corners are.
abstract final class AppRadii {
  static const double input = 14;
  static const double button = 16;
  static const double card = 20;
  static const double sheet = 28;
  static const double pill = 999;
}

/// Shared sizes of buttons, loaders and pictures.
abstract final class AppSizes {
  /// Minimum tap target (Material and WCAG guidance).
  static const double minTapTarget = 48;
  static const double buttonHeight = 52;
  static const double loaderSmall = 20;
  static const double loaderMedium = 40;
  static const double loaderLarge = 64;
  static const double introMark = 132;
  static const double illustration = 96;
}

/// How long animations take.
abstract final class AppMotion {
  static const fast = Duration(milliseconds: 150);
  static const medium = Duration(milliseconds: 250);
  static const slow = Duration(milliseconds: 300);

  /// One full turn of the exchange arrows (brand loader and intro).
  static const loaderTurn = Duration(milliseconds: 1200);

  /// Total intro animation; the app moves on earlier if startup finishes first.
  static const intro = Duration(milliseconds: 1800);
}

/// Theme-dependent design tokens that Material's ThemeData doesn't model.
@immutable
class FitWearTokens extends ThemeExtension<FitWearTokens> {
  const FitWearTokens({
    required this.softShadow,
    required this.raisedShadow,
    required this.arrowPrimary,
    required this.arrowSecondary,
    required this.success,
    required this.warning,
    required this.skeletonBase,
    required this.skeletonHighlight,
  });

  static const light = FitWearTokens(
    softShadow: [BoxShadow(color: Color(0x14310D14), blurRadius: 16, offset: Offset(0, 6))],
    raisedShadow: [BoxShadow(color: Color(0x24310D14), blurRadius: 28, offset: Offset(0, 12))],
    arrowPrimary: BrandColors.crimson,
    arrowSecondary: BrandColors.wine,
    success: StatusColors.successLight,
    warning: StatusColors.warningLight,
    skeletonBase: Color(0xFFEDE8E1),
    skeletonHighlight: Color(0xFFF8F5F0),
  );

  static const dark = FitWearTokens(
    softShadow: [BoxShadow(color: Color(0x66000000), blurRadius: 16, offset: Offset(0, 6))],
    raisedShadow: [BoxShadow(color: Color(0x80000000), blurRadius: 28, offset: Offset(0, 12))],
    arrowPrimary: BrandColors.nightPrimary,
    arrowSecondary: BrandColors.rose,
    success: StatusColors.successDark,
    warning: StatusColors.warningDark,
    skeletonBase: Color(0xFF2A1D20),
    skeletonHighlight: Color(0xFF3A2B2F),
  );

  final List<BoxShadow> softShadow;
  final List<BoxShadow> raisedShadow;
  final Color arrowPrimary;
  final Color arrowSecondary;
  final Color success;
  final Color warning;
  final Color skeletonBase;
  final Color skeletonHighlight;

  @override
  FitWearTokens copyWith({
    List<BoxShadow>? softShadow,
    List<BoxShadow>? raisedShadow,
    Color? arrowPrimary,
    Color? arrowSecondary,
    Color? success,
    Color? warning,
    Color? skeletonBase,
    Color? skeletonHighlight,
  }) => FitWearTokens(
    softShadow: softShadow ?? this.softShadow,
    raisedShadow: raisedShadow ?? this.raisedShadow,
    arrowPrimary: arrowPrimary ?? this.arrowPrimary,
    arrowSecondary: arrowSecondary ?? this.arrowSecondary,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    skeletonBase: skeletonBase ?? this.skeletonBase,
    skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
  );

  @override
  FitWearTokens lerp(covariant FitWearTokens? other, double t) {
    if (other == null) return this;
    return FitWearTokens(
      softShadow: BoxShadow.lerpList(softShadow, other.softShadow, t) ?? softShadow,
      raisedShadow: BoxShadow.lerpList(raisedShadow, other.raisedShadow, t) ?? raisedShadow,
      arrowPrimary: Color.lerp(arrowPrimary, other.arrowPrimary, t)!,
      arrowSecondary: Color.lerp(arrowSecondary, other.arrowSecondary, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      skeletonBase: Color.lerp(skeletonBase, other.skeletonBase, t)!,
      skeletonHighlight: Color.lerp(skeletonHighlight, other.skeletonHighlight, t)!,
    );
  }
}

/// Shorthand for theme values: `context.colors`, `context.textStyles`, `context.tokens`.
extension FitWearThemeX on BuildContext {
  FitWearTokens get tokens => Theme.of(this).extension<FitWearTokens>()!;
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textStyles => Theme.of(this).textTheme;
}
