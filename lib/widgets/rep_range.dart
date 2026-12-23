import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/widgets/bottom_sheet.dart';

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

/// A row of rep counts to pick the reps done. With a [range] the counts
/// sit around it and the range is shaded; tap a count or drag along the row.
/// Without one (a fixed rep count) the row is a window around [value]
/// that slides: drag left/right or up/down to step the reps.
///
/// Each step gives a light haptic tick. [steppers] adds − / + buttons at
/// the ends for anyone who would rather tap.
class RepRangeRuler extends StatefulWidget {
  const RepRangeRuler({
    super.key,
    required this.range,
    required this.value,
    required this.onChanged,
    this.steppers = false,
    this.caption = true,
  });

  final RepRange? range;
  final int value;
  final ValueChanged<int> onChanged;
  final bool steppers;

  /// Names the range under the row.
  final bool caption;

  @override
  State<RepRangeRuler> createState() => _RepRangeRulerState();
}

class _RepRangeRulerState extends State<RepRangeRuler> {
  /// Narrowest a count can be and still take a thumb.
  static const _minTick = 44.0;
  static const _height = 60.0;

  /// Most counts on a fixed-reps row; fewer when the row is narrow.
  static const _window = 7;

  /// Drag left over since the last step, for the sliding row and for
  /// vertical drags.
  double _carry = 0;

  /// The value the last drag step sent; the widget may not have rebuilt
  /// with it yet.
  int? _dragValue;

  RepRange? get _range => widget.range;

  /// The counts shown: with a range, two under it and one over it, and
  /// always the value too. Without one, a window of [slots] counts around
  /// the value.
  List<int> _counts(int value, int slots) {
    final range = _range;
    if (range == null) {
      final first = math.max(0, value - slots ~/ 2);
      return [for (var count = first; count < first + slots; count++) count];
    }
    final first = math.max(1, math.min(range.min - 2, value));
    final last = math.max(range.max + 1, value);
    return [for (var count = first; count <= last; count++) count];
  }

  void _set(int next) {
    if (next < 0 || next == (_dragValue ?? widget.value)) {
      return;
    }
    _dragValue = next;
    HapticFeedback.selectionClick();
    widget.onChanged(next);
  }

  /// Moves [delta] pixels along the drag; every [tick] steps one rep.
  /// Positive deltas add reps.
  void _slide(double delta, double tick) {
    _carry += delta;
    while (_carry.abs() >= tick) {
      final sign = _carry.sign.toInt();
      _carry -= sign * tick;
      _set((_dragValue ?? widget.value) + sign);
    }
  }

  /// A tap on a count or a stepper: always measured from [value].
  void _tap(int next) {
    _dragValue = null;
    _set(next);
  }

  void _endDrag() {
    _carry = 0;
    _dragValue = null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = context.s;
    final range = _range;
    final value = widget.value;
    return LayoutBuilder(
      builder: (context, constraints) {
        final stepperWidth = widget.steppers ? 2 * 52.0 : 0.0;
        final room = constraints.maxWidth - stepperWidth;
        // An odd count that fits keeps the value in the middle.
        var slots = math.min(_window, math.max(3, room ~/ _minTick));
        if (slots.isEven) {
          slots--;
        }
        final counts = _counts(value, slots);
        final tick = math.max(_minTick, room / counts.length);
        final width = tick * counts.length;
        void pick(double dx) {
          final index = (dx / tick).floor().clamp(0, counts.length - 1);
          _set(counts[index]);
        }

        final ruler = GestureDetector(
          key: const Key('rep-ruler'),
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) {
            _dragValue = null;
            pick(details.localPosition.dx);
          },
          onTapUp: (_) => _endDrag(),
          onHorizontalDragStart: (details) {
            _endDrag();
            if (range != null) {
              pick(details.localPosition.dx);
            }
          },
          onHorizontalDragUpdate: (details) => range != null
              ? pick(details.localPosition.dx)
              // Dragging the row left brings higher counts under the
              // middle, as on a wheel.
              : _slide(-details.delta.dx, tick),
          onHorizontalDragEnd: (_) => _endDrag(),
          onVerticalDragStart: (_) => _endDrag(),
          onVerticalDragUpdate: (details) => _slide(-details.delta.dy, tick),
          onVerticalDragEnd: (_) => _endDrag(),
          child: Container(
            width: width,
            height: _height,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Stack(
              children: [
                if (range != null)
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
                        onTap: () => _tap(count),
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
                                      color: range?.contains(count) ?? false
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
        Widget row = width > room
            ? SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ruler,
              )
            : ruler;
        if (widget.steppers) {
          row = Row(
            children: [
              IconButton.filledTonal(
                key: const Key('rep-ruler-minus'),
                tooltip: s.text('Fewer reps'),
                onPressed: value > 0 ? () => _tap(value - 1) : null,
                icon: const Icon(Icons.remove),
              ),
              Expanded(child: Center(child: row)),
              IconButton.filledTonal(
                key: const Key('rep-ruler-plus'),
                tooltip: s.text('More reps'),
                onPressed: () => _tap(value + 1),
                icon: const Icon(Icons.add),
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            row,
            if (range != null && widget.caption) ...[
              const SizedBox(height: 6),
              Text(
                s.repRange(range),
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.primary,
                ),
              ),
            ],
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
  return showAppBottomSheet<int>(
    context: context,
    isScrollControlled: true,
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
