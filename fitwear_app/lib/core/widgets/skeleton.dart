import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Shimmer placeholder in the shape of the content being loaded. Wrap several
/// [SkeletonBox]es in one [Skeleton] so they shimmer together.
class Skeleton extends StatefulWidget {
  const Skeleton({required this.child, super.key});

  final Widget child;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.loaderTurn,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) {
          final shift = (isRtl ? -1 : 1) * (_controller.value * 2 - 1);
          return ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) => LinearGradient(
              begin: Alignment(-1 + shift, 0),
              end: Alignment(1 + shift, 0),
              colors: [tokens.skeletonBase, tokens.skeletonHighlight, tokens.skeletonBase],
            ).createShader(bounds),
            child: child,
          );
        },
      ),
    );
  }
}

/// One grey block of a [Skeleton], in the shape of what will appear.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.width, this.height, this.radius = AppRadii.input});

  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: context.tokens.skeletonBase,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}
