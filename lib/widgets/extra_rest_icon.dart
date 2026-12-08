import 'package:flutter/material.dart';

/// Sleep Zs with a plus: more rest. Takes the colour and size of the
/// surrounding [IconTheme], like an [Icon].
class ExtraRestIcon extends StatelessWidget {
  const ExtraRestIcon({super.key, this.size, this.color});

  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final side = size ?? theme.size ?? 24;
    return SizedBox.square(
      dimension: side,
      child: CustomPaint(
        painter: _ExtraRestPainter(color ?? theme.color ?? Colors.black),
      ),
    );
  }
}

class _ExtraRestPainter extends CustomPainter {
  _ExtraRestPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 24;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * unit
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // A big Z at the bottom left and a small one above it.
    void zee(double left, double top, double width) {
      canvas.drawPath(
        Path()
          ..moveTo(left * unit, top * unit)
          ..lineTo((left + width) * unit, top * unit)
          ..lineTo(left * unit, (top + width) * unit)
          ..lineTo((left + width) * unit, (top + width) * unit),
        paint,
      );
    }

    zee(1.5, 13, 8.5);
    zee(11, 7.5, 5);

    // The plus at the top right.
    canvas
      ..drawLine(
        Offset(19 * unit, 2 * unit),
        Offset(19 * unit, 10 * unit),
        paint,
      )
      ..drawLine(
        Offset(15 * unit, 6 * unit),
        Offset(23 * unit, 6 * unit),
        paint,
      );
  }

  @override
  bool shouldRepaint(_ExtraRestPainter old) => old.color != color;
}
