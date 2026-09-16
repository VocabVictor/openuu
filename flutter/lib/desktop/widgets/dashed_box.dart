import 'package:flutter/material.dart';

/// A rounded rectangle drawn with a dashed outline.
///
/// Flutter's `Border` only draws solid lines, and the empty state of a card
/// that invites you to add something reads as a placeholder rather than as a
/// panel when its edge is dashed. Drawn by walking the rounded-rect path and
/// taking alternate pieces of it, so the dashes follow the corners instead of
/// breaking at them.
class DashedBox extends StatelessWidget {
  final Color color;
  final double radius;
  final double dash;
  final double gap;
  final double strokeWidth;
  final Widget child;

  const DashedBox({
    super.key,
    required this.color,
    required this.child,
    this.radius = 10,
    this.dash = 5,
    this.gap = 4,
    this.strokeWidth = 1,
  });

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _DashedPainter(
            color: color,
            radius: radius,
            dash: dash,
            gap: gap,
            strokeWidth: strokeWidth),
        child: child,
      );
}

class _DashedPainter extends CustomPainter {
  final Color color;
  final double radius, dash, gap, strokeWidth;

  _DashedPainter({
    required this.color,
    required this.radius,
    required this.dash,
    required this.gap,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = RRect.fromRectAndRadius(
        Offset.zero & size, Radius.circular(radius));
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    for (final metric in (Path()..addRRect(rect)).computeMetrics()) {
      var at = 0.0;
      while (at < metric.length) {
        canvas.drawPath(
            metric.extractPath(at, (at + dash).clamp(0.0, metric.length)),
            paint);
        at += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.dash != dash ||
      old.gap != gap ||
      old.strokeWidth != strokeWidth;
}
