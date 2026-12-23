import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/l10n/app_strings.dart';

/// Categorical line colours, in fixed order (light, dark). Validated for
/// colour-blind separation in this order, so slots are never shuffled.
const _seriesLight = [
  Color(0xFF257DE0),
  Color(0xFFF47230),
  Color(0xFF00B894),
  Color(0xFFF2A600),
  Color(0xFFEE7FAC),
  Color(0xFF008A17),
  Color(0xFF6A4CE2),
  Color(0xFFEC4647),
];
const _seriesDark = [
  Color(0xFF338CED),
  Color(0xFFE76624),
  Color(0xFF00A888),
  Color(0xFFD28E05),
  Color(0xFFE24D8B),
  Color(0xFF0AAC23),
  Color(0xFF9887EF),
  Color(0xFFEB6263),
];

/// Colour of categorical [slot] (wraps past the eighth).
Color seriesColor(int slot, Brightness brightness) {
  final colors = brightness == Brightness.dark ? _seriesDark : _seriesLight;
  return colors[slot % colors.length];
}

/// The shape of a trend, without axes, for a row that says its numbers.
class Sparkline extends StatelessWidget {
  const Sparkline({super.key, required this.values});

  final List<double> values;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(56, 26),
      painter: _SparklinePainter(
        values: values,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({required this.values, required this.color});

  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) {
      return;
    }
    const inset = 4.0;
    final low = values.reduce(math.min);
    final high = values.reduce(math.max);
    final area = Rect.fromLTRB(
      inset,
      inset,
      size.width - inset,
      size.height - inset,
    );
    Offset at(int index) => Offset(
      area.left + area.width * index / (values.length - 1),
      high == low
          ? area.center.dy
          : area.bottom - area.height * (values[index] - low) / (high - low),
    );
    final path = ui.Path()..moveTo(at(0).dx, at(0).dy);
    for (var index = 1; index < values.length; index++) {
      path.lineTo(at(index).dx, at(index).dy);
    }
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(at(values.length - 1), 4, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SparklinePainter old) =>
      old.values != values || old.color != color;
}

class ProgressChart extends StatelessWidget {
  const ProgressChart({
    super.key,
    required this.points,
    required this.unit,
    this.colorOf,
  });

  final List<ProgressPoint> points;
  final String unit;

  /// Splits the chart into one line per equipment item, each in its own
  /// colour. Null draws a single line in the primary colour.
  final Color Function(int? equipmentId)? colorOf;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 220,
      width: double.infinity,
      child: CustomPaint(
        painter: _LineChartPainter(
          points: points,
          unit: unit,
          line: theme.colorScheme.primary,
          colorOf: colorOf,
          surface: theme.colorScheme.surface,
          textStyle: theme.textTheme.bodySmall ?? const TextStyle(),
          grid: theme.colorScheme.outlineVariant,
          label: theme.colorScheme.onSurfaceVariant,
          formatDay: context.s.chartDay,
          formatWeight: context.s.weight,
        ),
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  _LineChartPainter({
    required this.points,
    required this.unit,
    required this.line,
    required this.grid,
    required this.label,
    required this.formatDay,
    required this.formatWeight,
    this.colorOf,
    required this.surface,
    required this.textStyle,
  });

  /// The app's small text style, so axis labels use the app font.
  final TextStyle textStyle;

  final Color Function(int? equipmentId)? colorOf;
  final Color surface;

  final List<ProgressPoint> points;
  final String unit;
  final Color line;
  final Color grid;
  final Color label;
  final String Function(DateTime day) formatDay;
  final String Function(double kg) formatWeight;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) {
      return;
    }
    const left = 52.0;
    const bottom = 28.0;
    const top = 12.0;
    const right = 12.0;
    final plot = Rect.fromLTRB(
      left,
      top,
      size.width - right,
      size.height - bottom,
    );
    var minValue = points.map((point) => point.value).reduce(math.min);
    var maxValue = points.map((point) => point.value).reduce(math.max);
    if (minValue == maxValue) {
      minValue -= 1;
      maxValue += 1;
    } else {
      final pad = (maxValue - minValue) * 0.15;
      minValue -= pad;
      maxValue += pad;
    }

    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var tick = 0; tick < 3; tick++) {
      final t = tick / 2;
      final y = plot.bottom - plot.height * t;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), gridPaint);
      final value = minValue + (maxValue - minValue) * t;
      _text(canvas, _shown(value), Offset(0, y - 6), label, plot.left - 4);
    }

    // One line per equipment item when split; x follows the day so lines
    // of the same day line up.
    final split =
        colorOf != null &&
        points.map((point) => point.equipmentId).toSet().length > 1;
    final days = split
        ? (points.map((point) => point.day).toSet().toList()..sort())
        : const <DateTime>[];
    double xOf(int index) {
      final count = split ? days.length : points.length;
      final position = split ? days.indexOf(points[index].day) : index;
      return count == 1
          ? plot.center.dx
          : plot.left + plot.width * position / (count - 1);
    }

    Offset at(int index) {
      final t = (points[index].value - minValue) / (maxValue - minValue);
      return Offset(xOf(index), plot.bottom - plot.height * t);
    }

    final groups = <int?, List<int>>{};
    for (var index = 0; index < points.length; index++) {
      groups
          .putIfAbsent(split ? points[index].equipmentId : 0, () => [])
          .add(index);
    }
    for (final entry in groups.entries) {
      final color = split ? colorOf!(entry.key) : line;
      final linePaint = Paint()
        ..color = color
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round;
      final path = ui.Path();
      for (final (order, index) in entry.value.indexed) {
        final point = at(index);
        if (order == 0) {
          path.moveTo(point.dx, point.dy);
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }
      if (entry.value.length > 1) {
        canvas.drawPath(path, linePaint);
      }
      final dotPaint = Paint()..color = color;
      final ringPaint = Paint()..color = surface;
      for (final index in entry.value) {
        final point = at(index);
        if (split) {
          canvas.drawCircle(point, 6, ringPaint);
        }
        canvas.drawCircle(point, 4, dotPaint);
      }
    }

    _text(
      canvas,
      _day(points.first.day),
      Offset(plot.left, size.height - 16),
      label,
      null,
    );
    if (points.length > 1) {
      final last = _day(points.last.day);
      final width = _measure(last, label);
      _text(
        canvas,
        last,
        Offset(plot.right - width, size.height - 16),
        label,
        null,
      );
    }
  }

  String _shown(double value) {
    // Only weights change with the unit the user reads them in.
    if (unit == 'min' || unit == 'reps' || unit == 's') {
      return value.round().toString();
    }
    return formatWeight(value);
  }

  String _day(DateTime day) => formatDay(day);

  double _measure(String text, Color color) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: textStyle.copyWith(color: color, fontSize: 11),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  void _text(
    Canvas canvas,
    String text,
    Offset offset,
    Color color,
    double? right,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: textStyle.copyWith(color: color, fontSize: 11),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 48);
    final dx = right == null ? offset.dx : right - painter.width;
    painter.paint(canvas, Offset(dx, offset.dy));
    painter.dispose();
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) => true;
}
