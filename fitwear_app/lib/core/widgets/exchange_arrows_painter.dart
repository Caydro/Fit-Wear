import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Two arrows chasing each other around a circle: the exchange cycle from the
/// FitWear mark. Used by the brand loader and the intro animation.
class ExchangeArrowsPainter extends CustomPainter {
  ExchangeArrowsPainter({
    required this.rotation,
    required this.primary,
    required this.secondary,
    this.strokeFraction = 0.14,
  });

  /// Turns, 0..1 = one full rotation.
  final double rotation;
  final Color primary;
  final Color secondary;
  final double strokeFraction;

  static const double _sweep = math.pi * 0.72;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final stroke = side * strokeFraction;
    final radius = (side - stroke) / 2 - stroke * 0.35;
    final center = size.center(Offset.zero);
    final start = rotation * 2 * math.pi - math.pi / 2;

    _arrow(canvas, center, radius, stroke, start, primary);
    _arrow(canvas, center, radius, stroke, start + math.pi, secondary);
  }

  void _arrow(
    Canvas canvas,
    Offset center,
    double radius,
    double stroke,
    double start,
    Color color,
  ) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), start, _sweep, false, paint);

    // Arrow head at the leading end, pointing along the direction of travel.
    final end = start + _sweep;
    final tip = center + Offset(math.cos(end), math.sin(end)) * radius;
    final tangent = Offset(-math.sin(end), math.cos(end));
    final normal = Offset(math.cos(end), math.sin(end));
    final head = stroke * 1.25;
    final path = Path()
      ..moveTo(tip.dx + tangent.dx * head, tip.dy + tangent.dy * head)
      ..lineTo(tip.dx + normal.dx * head, tip.dy + normal.dy * head)
      ..lineTo(tip.dx - normal.dx * head, tip.dy - normal.dy * head)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(ExchangeArrowsPainter oldDelegate) =>
      oldDelegate.rotation != rotation ||
      oldDelegate.primary != primary ||
      oldDelegate.secondary != secondary;
}
