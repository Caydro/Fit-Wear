import 'package:fit_wear/core/config/app_assets.dart';
import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/theme/app_typography.dart';
import 'package:fit_wear/core/widgets/exchange_arrows_painter.dart';
import 'package:material_ui/material_ui.dart';

/// Brand intro: the exchange arrows make one turn, the FW mark settles in with
/// a small bounce, then the wordmark fades and slides up. 1.8 s in total; the
/// app leaves as soon as startup is done, so it never holds the user back.
/// With "reduce motion" on, everything simply fades in.
class IntroAnimation extends StatefulWidget {
  const IntroAnimation({super.key});

  @override
  State<IntroAnimation> createState() => _IntroAnimationState();
}

class _IntroAnimationState extends State<IntroAnimation> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.intro,
  );

  // Phases as fractions of the 1.8 s timeline.
  late final _rotation = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.667, curve: Curves.easeInOut),
  );
  late final Animation<double> _arrowsFade = Tween<double>(
    begin: 1,
    end: 0,
  ).animate(CurvedAnimation(parent: _controller, curve: const Interval(0.55, 0.75)));
  late final Animation<double> _markScale = Tween<double>(begin: 0.6, end: 1).animate(
    CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.5, 0.85, curve: Curves.easeOutBack),
    ),
  );
  late final _markFade = CurvedAnimation(parent: _controller, curve: const Interval(0.5, 0.7));
  late final _wordFade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.66, 1, curve: Curves.easeOut),
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final content = _content(context);
    if (!reduceMotion) return content;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.slow,
      builder: (context, opacity, child) => Opacity(opacity: opacity, child: child),
      child: content,
    );
  }

  Widget _content(BuildContext context) {
    final tokens = context.tokens;
    final colors = context.colors;
    final l10n = context.l10n;

    return Semantics(
      label: '${l10n.appName}, ${l10n.appTagline}',
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: AppSizes.introMark,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Opacity(
                      opacity: _arrowsFade.value,
                      child: CustomPaint(
                        size: const Size.square(AppSizes.introMark),
                        painter: ExchangeArrowsPainter(
                          rotation: _rotation.value,
                          primary: tokens.arrowPrimary,
                          secondary: tokens.arrowSecondary,
                          strokeFraction: 0.1,
                        ),
                      ),
                    ),
                    Opacity(
                      opacity: _markFade.value,
                      child: Transform.scale(
                        scale: _markScale.value,
                        child: Image.asset(
                          AppAssets.fwMark,
                          width: AppSizes.introMark,
                          height: AppSizes.introMark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Opacity(
                opacity: _wordFade.value,
                child: Transform.translate(
                  offset: Offset(0, AppSpacing.sm * (1 - _wordFade.value)),
                  child: Column(
                    children: [
                      // The brand name stays Latin and left-to-right in both languages.
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: l10n.wordmarkFit,
                              style: AppTypography.wordmark(
                                color: colors.onSurface,
                                weight: FontWeight.w500,
                              ),
                            ),
                            TextSpan(
                              text: l10n.wordmarkWear,
                              style: AppTypography.wordmark(
                                color: colors.onSurface,
                                weight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        textDirection: TextDirection.ltr,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        l10n.appTagline,
                        style: context.textStyles.labelLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
