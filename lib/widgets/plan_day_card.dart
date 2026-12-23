import 'package:flutter/material.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/theme.dart';

/// One day of a weekly plan or a custom pattern, drawn as its own capsule.
///
/// A workout day is a raised card. A rest day has a dashed outline on a
/// muted fill, the same in the weekly plan and in patterns.
class PlanDayCard extends StatelessWidget {
  const PlanDayCard({
    super.key,
    required this.title,
    required this.isRest,
    this.label,
    this.number,
    this.subtitle,
    this.dragHandle,
    this.onSwap,
    this.onEdit,
    this.onAssign,
    this.onRemove,
  });

  /// Small caps label above the title, such as the weekday.
  final String? label;

  /// Pattern position shown in a round badge.
  final int? number;

  /// Workout name, "Rest", or a plan description.
  final String title;

  /// Line under the title, such as "Day 3".
  final String? subtitle;

  final bool isRest;

  /// Leading widget that starts a drag. Null hides the handle.
  final Widget? dragHandle;

  final VoidCallback? onSwap;
  final VoidCallback? onEdit;
  final VoidCallback? onAssign;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = context.s;
    final radius = BorderRadius.circular(AppRadius.tile);
    final content = Padding(
      padding: EdgeInsets.fromLTRB(dragHandle == null ? 16 : 4, 8, 4, 8),
      child: Row(
        children: [
          ?dragHandle,
          if (number != null) ...[
            const SizedBox(width: 4),
            CircleAvatar(
              radius: 18,
              backgroundColor: isRest
                  ? scheme.surfaceContainerHighest
                  : scheme.primary,
              foregroundColor: isRest
                  ? scheme.onSurfaceVariant
                  : scheme.onPrimary,
              child: Text(
                '$number',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 12),
          ] else if (dragHandle != null)
            const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (label != null)
                  Text(
                    label!.toUpperCase(),
                    style: theme.textTheme.labelMedium?.copyWith(
                      letterSpacing: 0.4,
                      fontWeight: FontWeight.w600,
                      color: isRest ? scheme.onSurfaceVariant : scheme.primary,
                    ),
                  ),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: isRest ? FontWeight.w500 : FontWeight.w600,
                    color: isRest ? scheme.onSurfaceVariant : scheme.onSurface,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (onSwap != null)
            IconButton(
              tooltip: s.text('Change workout'),
              icon: const Icon(Icons.swap_horiz),
              onPressed: onSwap,
            ),
          if (onEdit != null)
            IconButton(
              tooltip: s.text('Edit workout'),
              icon: const Icon(Icons.edit_outlined),
              onPressed: onEdit,
            ),
          if (onAssign != null)
            IconButton(
              tooltip: s.text('Choose a workout'),
              color: scheme.primary,
              icon: const Icon(Icons.add),
              onPressed: onAssign,
            ),
          if (onRemove != null)
            IconButton(
              tooltip: s.text('Remove day'),
              color: scheme.error,
              icon: const Icon(Icons.delete_outline),
              onPressed: onRemove,
            ),
        ],
      ),
    );
    if (isRest) {
      return CustomPaint(
        foregroundPainter: DashedBorderPainter(
          color: scheme.outlineVariant,
          radius: AppRadius.tile,
        ),
        child: Material(
          color: scheme.surfaceContainerLow,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Center(child: content),
          ),
        ),
      );
    }
    return Material(
      color: scheme.surfaceContainerLowest,
      elevation: 1,
      shadowColor: scheme.shadow.withValues(alpha: 0.4),
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Center(child: content),
      ),
    );
  }
}

/// The outline of a rest day.
class DashedBorderPainter extends CustomPainter {
  const DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    ).deflate(0.75);
    final path = Path()..addRRect(rect);
    const dash = 6.0;
    const gap = 4.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + dash), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
