import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/exchange_arrows_painter.dart';
import 'package:material_ui/material_ui.dart';

/// The FitWear loading indicator (rotating exchange arrows). Use it instead of
/// CircularProgressIndicator everywhere. With "reduce motion" on, it pulses
/// gently instead of spinning.
class FwLoader extends StatefulWidget {
  const FwLoader({super.key, this.size = AppSizes.loaderMedium, this.color});

  const FwLoader.small({super.key, this.color}) : size = AppSizes.loaderSmall;

  const FwLoader.large({super.key, this.color}) : size = AppSizes.loaderLarge;

  final double size;

  /// Single colour for both arrows, e.g. on a filled button.
  final Color? color;

  @override
  State<FwLoader> createState() => _FwLoaderState();
}

class _FwLoaderState extends State<FwLoader> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.loaderTurn,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_controller.isAnimating) _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final primary = widget.color ?? tokens.arrowPrimary;
    final secondary = widget.color ?? tokens.arrowSecondary;

    return Semantics(
      label: context.l10n.loadingLabel,
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final value = Curves.easeInOut.transform(_controller.value);
            return Opacity(
              opacity: reduceMotion ? 0.55 + 0.45 * (1 - (2 * value - 1).abs()) : 1,
              child: CustomPaint(
                painter: ExchangeArrowsPainter(
                  rotation: reduceMotion ? 0 : value,
                  primary: primary,
                  secondary: secondary,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Full-screen centred loader.
class FwLoadingView extends StatelessWidget {
  const FwLoadingView({super.key});

  @override
  Widget build(BuildContext context) => const Center(child: FwLoader.large());
}
