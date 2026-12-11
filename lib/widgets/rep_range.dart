import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/l10n/app_strings.dart';

/// A small bar with one segment per rep of [range]. Segments up to [reps]
/// are filled, so a glance shows where the set landed in the range.
class RepRangeBar extends StatelessWidget {
  const RepRangeBar({
    super.key,
    required this.range,
    this.reps,
    this.color,
    this.width = 44,
  });

  final RepRange range;

  /// Reps done. Null leaves every segment empty.
  final int? reps;
  final Color? color;
  final double width;

  /// Above this many reps the bar is one track filled in proportion.
  static const _maxSegments = 8;

  @override
  Widget build(BuildContext context) {
    final paint = color ?? Theme.of(context).colorScheme.primary;
    final span = range.max - range.min + 1;
    final filled = reps == null ? 0 : (reps! - range.min + 1).clamp(0, span);
    final Widget bar;
    if (span > _maxSegments) {
      bar = ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: SizedBox(
          height: 5,
          child: LinearProgressIndicator(
            value: filled / span,
            color: paint,
            backgroundColor: paint.withValues(alpha: 0.3),
          ),
        ),
      );
    } else {
      bar = Row(
        children: [
          for (var index = 0; index < span; index++) ...[
            if (index > 0) const SizedBox(width: 2),
            Expanded(
              child: Container(
                height: 5,
                decoration: BoxDecoration(
                  color: index < filled ? paint : paint.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ],
      );
    }
    return ExcludeSemantics(
      child: SizedBox(width: width, child: bar),
    );
  }
}

/// A row of rep counts around [range], with the range shaded. Tap or drag
/// to pick the reps done.
class RepRangeRuler extends StatelessWidget {
  const RepRangeRuler({
    super.key,
    required this.range,
    required this.value,
    required this.onChanged,
  });

  final RepRange range;
  final int value;
  final ValueChanged<int> onChanged;

  /// Narrowest a count can be and still take a thumb.
  static const _minTick = 44.0;
  static const _height = 60.0;

  /// The counts shown: two under the range and one over it, and always
  /// [value] too.
  List<int> get _counts {
    final first = math.max(1, math.min(range.min - 2, value));
    final last = math.max(range.max + 1, value);
    return [for (var count = first; count <= last; count++) count];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = context.s;
    final counts = _counts;
    return LayoutBuilder(
      builder: (context, constraints) {
        final tick = math.max(_minTick, constraints.maxWidth / counts.length);
        final width = tick * counts.length;
        void pick(double dx) {
          final index = (dx / tick).floor().clamp(0, counts.length - 1);
          if (counts[index] != value) {
            onChanged(counts[index]);
          }
        }

        final ruler = GestureDetector(
          key: const Key('rep-ruler'),
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) => pick(details.localPosition.dx),
          onHorizontalDragStart: (details) => pick(details.localPosition.dx),
          onHorizontalDragUpdate: (details) => pick(details.localPosition.dx),
          child: Container(
            width: width,
            height: _height,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Stack(
              children: [
                Positioned(
                  left: tick * counts.indexOf(range.min),
                  width: tick * (range.max - range.min + 1),
                  top: 0,
                  bottom: 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final count in counts)
                      Semantics(
                        key: Key('rep-ruler-$count'),
                        button: true,
                        selected: count == value,
                        label: s.repsText(count, null),
                        onTap: () => onChanged(count),
                        excludeSemantics: true,
                        child: SizedBox(
                          width: tick,
                          height: _height,
                          child: Center(
                            child: count == value
                                ? Container(
                                    width: 48,
                                    height: 48,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: scheme.primary,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      '$count',
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            color: scheme.onPrimary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  )
                                : Text(
                                    '$count',
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      color: range.contains(count)
                                          ? scheme.onPrimaryContainer
                                          : scheme.onSurfaceVariant,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
        final row = width > constraints.maxWidth
            ? SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ruler,
              )
            : ruler;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            row,
            const SizedBox(height: 6),
            Text(
              s.repRange(range),
              textAlign: TextAlign.center,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.primary,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Asks how many reps a set with a [range] took, on a ruler that starts on
/// [reps]. Returns the reps, or null if dismissed.
Future<int?> pickRangeReps(
  BuildContext context, {
  required String title,
  required RepRange range,
  required int reps,
  required String Function(int reps) saveLabel,
}) {
  return showModalBottomSheet<int>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    builder: (context) {
      var picked = reps;
      final s = context.s;
      return StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                s.text('Slide to the reps you did.'),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              RepRangeRuler(
                range: range,
                value: picked,
                onChanged: (value) => setState(() => picked = value),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('rep-range-save'),
                onPressed: () => Navigator.of(context).pop(picked),
                child: Text(saveLabel(picked)),
              ),
            ],
          ),
        ),
      );
    },
  );
}
