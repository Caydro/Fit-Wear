import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// The outline of a clothing hang tag: a tapered start side with a punched hole.
class HangTagBorder extends OutlinedBorder {
  const HangTagBorder({super.side});

  static const double _cut = 22;
  static const double _radius = 12;
  static const double _holeRadius = 3.5;

  /// Centre of the hole from the start edge.
  static const double holeInset = 16;

  /// Where content can start without touching the hole.
  static const double contentInset = 32;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final isRtl = textDirection == TextDirection.rtl;
    double x(double fromStart) => isRtl ? rect.right - fromStart : rect.left + fromStart;
    final width = rect.width;
    return Path()
      ..fillType = PathFillType.evenOdd
      ..moveTo(x(_cut), rect.top)
      ..lineTo(x(width - _radius), rect.top)
      ..quadraticBezierTo(x(width), rect.top, x(width), rect.top + _radius)
      ..lineTo(x(width), rect.bottom - _radius)
      ..quadraticBezierTo(x(width), rect.bottom, x(width - _radius), rect.bottom)
      ..lineTo(x(_cut), rect.bottom)
      ..lineTo(x(0), rect.bottom - _cut)
      ..lineTo(x(0), rect.top + _cut)
      ..close()
      ..addOval(Rect.fromCircle(center: Offset(x(holeInset), rect.center.dy), radius: _holeRadius));
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect.deflate(side.width), textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    canvas.drawPath(
      getOuterPath(rect.deflate(side.width / 2), textDirection: textDirection),
      side.toPaint(),
    );
  }

  @override
  HangTagBorder copyWith({BorderSide? side}) => HangTagBorder(side: side ?? this.side);

  @override
  HangTagBorder scale(double t) => HangTagBorder(side: side.scale(t));
}

/// The string a hang tag is tied on with: from the hole out past the start edge.
class _ThreadPainter extends CustomPainter {
  const _ThreadPainter({required this.color, required this.isRtl});

  final Color color;
  final bool isRtl;

  /// Room the thread needs beside the tag.
  static const double reach = 20;
  static const double _rise = 12;
  static const double _strokeWidth = 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    double x(double fromStart) => isRtl ? size.width - fromStart : fromStart;
    final y = size.height / 2;
    const hole = HangTagBorder.holeInset;
    final strand = Path()
      ..moveTo(x(hole), y)
      ..cubicTo(x(hole / 2), y + _rise / 2, x(-reach / 3), y + _rise / 3, x(-reach), y - _rise);
    canvas.drawPath(
      strand,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = _strokeWidth,
    );
  }

  @override
  bool shouldRepaint(_ThreadPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.isRtl != isRtl;
}

/// Something that happened to the deal, shown in the chat as a hang tag so it never
/// reads as one more message.
class HangTagCard extends StatelessWidget {
  const HangTagCard({
    required this.icon,
    required this.title,
    required this.time,
    super.key,
    this.lines = const [],
    this.highlighted = false,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String time;
  final List<String> lines;

  /// A milestone, such as an agreement.
  final bool highlighted;
  final VoidCallback? onTap;

  static const double _maxWidth = 340;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isLight = Theme.of(context).brightness == Brightness.light;
    final background = highlighted
        ? colors.secondaryContainer
        : (isLight ? colors.surfaceContainerLowest : colors.surfaceContainerHigh);
    return Center(
      child: Padding(
        // The same on both sides, so the tag itself stays centred.
        padding: const EdgeInsets.symmetric(horizontal: _ThreadPainter.reach),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: CustomPaint(
            foregroundPainter: _ThreadPainter(
              color: colors.primary,
              isRtl: Directionality.of(context) == TextDirection.rtl,
            ),
            child: Material(
              color: background,
              clipBehavior: Clip.antiAlias,
              shape: HangTagBorder(
                side: BorderSide(color: highlighted ? colors.primary : colors.outlineVariant),
              ),
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    HangTagBorder.contentInset,
                    AppSpacing.sm,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  child: _content(context),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.textStyles.titleSmall),
              for (final line in lines) Text(line, style: context.textStyles.bodyMedium),
              Text(
                time,
                style: context.textStyles.labelSmall?.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Icon(icon, color: colors.primary),
      ],
    );
  }
}
