import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/database_view.dart';
import 'package:gym_app/widgets/month_pager.dart';
import 'package:gym_app/widgets/skip_today.dart';

class PlanSummary extends StatelessWidget {
  const PlanSummary({super.key, required this.routineId, required this.days});

  final int routineId;
  final List<PlanDay> days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = context.s;
    final today = days.where((day) => day.isToday).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.planCaption(today),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        if (days.length <= 7)
          for (final day in days) _WeekRow(routineId: routineId, day: day)
        else if (today != null) ...[
          Text(s.text('This week'), style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          for (final day in _weekOf(days, today))
            _WeekRow(routineId: routineId, day: day),
        ],
        const SizedBox(height: 12),
        PlanMonthCalendar(routineId: routineId),
      ],
    );
  }
}

List<PlanDay> _weekOf(List<PlanDay> days, PlanDay today) {
  final index = days.indexOf(today);
  final start = index < 0 ? 0 : (index ~/ 7) * 7;
  final end = start + 7 > days.length ? days.length : start + 7;
  return days.sublist(start, end);
}

class _WeekRow extends StatelessWidget {
  const _WeekRow({required this.routineId, required this.day});

  final int routineId;
  final PlanDay day;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = context.s;
    final title = s.weekday(day.date.weekday);
    final detail = day.isRest
        ? s.text('Rest')
        : (day.needsWorkout
              ? s.text('Choose a workout')
              : s.workoutName(day.workoutName ?? 'Workout'));
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: day.logged
            ? scheme.primaryContainer
            : scheme.surfaceContainerHighest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: day.isToday
              ? BorderSide(color: scheme.primary, width: 2)
              : BorderSide.none,
        ),
        child: InkWell(
          key: Key('plan-${formatIsoDate(day.date)}'),
          borderRadius: BorderRadius.circular(12),
          onTap: () => context.push(
            '/routines/$routineId/days/${formatIsoDate(day.date)}',
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleSmall),
                      Text(
                        detail,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  day.canLog
                      ? (day.logged
                            ? s.text('Edit log')
                            : s.text('Log session'))
                      : s.text('View'),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The plan one month at a time. Swipe up or down to see other months.
class PlanMonthCalendar extends ConsumerWidget {
  const PlanMonthCalendar({super.key, required this.routineId});

  final int routineId;

  /// Weekday labels plus six weeks of cells.
  static const _height = 20.0 + 6 * _rowHeight;
  static const _rowHeight = 46.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MonthPager(
      height: _height,
      monthBuilder: (context, month) =>
          _PlanMonth(routineId: routineId, month: month, rowHeight: _rowHeight),
    );
  }
}

class _PlanMonth extends ConsumerWidget {
  const _PlanMonth({
    required this.routineId,
    required this.month,
    required this.rowHeight,
  });

  final int routineId;
  final DateTime month;
  final double rowHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = ref.watch(
      planMonthProvider((
        routineId: routineId,
        year: month.year,
        month: month.month,
      )),
    );
    final style = Theme.of(context).textTheme.labelSmall;
    return DatabaseView(
      value: days,
      builder: (context, items) => Column(
        children: [
          SizedBox(
            height: 20,
            child: Row(
              children: [
                for (final label in context.s.weekdayInitials)
                  Expanded(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: style,
                    ),
                  ),
              ],
            ),
          ),
          for (final week in weeksOf(items))
            SizedBox(
              height: rowHeight,
              child: Row(
                children: [
                  for (final day in week)
                    Expanded(
                      child: day.date.month == month.month
                          ? Padding(
                              padding: const EdgeInsets.all(2),
                              child: _GridCell(routineId: routineId, day: day),
                            )
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _GridCell extends ConsumerWidget {
  const _GridCell({required this.routineId, required this.day});

  final int routineId;
  final PlanDay day;

  /// A day whose workout can still be dragged, or that can take one.
  bool _open(DateTime today) => !day.logged && !day.date.isBefore(today);

  Future<void> _drop(BuildContext context, WidgetRef ref, PlanDay from) async {
    final s = context.s;
    final messenger = ScaffoldMessenger.of(context);
    await adjustDays(
      ref,
      messenger,
      message: s.movedTo(day.date),
      undoLabel: s.text('Undo'),
      action: (repository) => day.isRest
          ? repository.moveWorkoutTo(
              routineId: routineId,
              from: from.date,
              to: day.date,
            )
          : repository.rearrangeDays(
              routineId: routineId,
              days: [from.date, day.date],
              sources: [day.date, from.date],
            ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = dateOnly(ref.watch(clockProvider)());
    final cell = _cell(context);
    if (!_open(today) || day.needsWorkout) {
      return cell;
    }
    return DragTarget<PlanDay>(
      onWillAcceptWithDetails: (details) => details.data.date != day.date,
      onAcceptWithDetails: (details) => _drop(context, ref, details.data),
      builder: (context, candidates, rejected) {
        final target = candidates.isEmpty
            ? cell
            : DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary,
                    width: 2,
                  ),
                ),
                child: cell,
              );
        if (day.isRest) {
          return target;
        }
        return LayoutBuilder(
          builder: (context, constraints) => LongPressDraggable<PlanDay>(
            key: Key('plan-drag-${formatIsoDate(day.date)}'),
            data: day,
            hapticFeedbackOnStart: true,
            feedback: SizedBox(
              width: constraints.maxWidth,
              height: constraints.maxHeight,
              child: Material(
                elevation: 6,
                color: Colors.transparent,
                child: cell,
              ),
            ),
            childWhenDragging: Opacity(opacity: 0.3, child: cell),
            child: target,
          ),
        );
      },
    );
  }

  Widget _cell(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = day.isRest
        ? scheme.surfaceContainerHighest
        : (day.logged ? scheme.primaryContainer : scheme.secondaryContainer);
    final s = context.s;
    final textStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: day.isRest
          ? scheme.onSurfaceVariant
          : day.logged
          ? scheme.onPrimaryContainer
          : scheme.onSecondaryContainer,
    );
    return Tooltip(
      // Long press drags the day; the tip shows on hover.
      triggerMode: TooltipTriggerMode.manual,
      message: day.canLog
          ? (day.logged ? s.text('Edit log') : s.text('Log session'))
          : s.text('View'),
      child: Material(
        color: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: day.isToday
              ? BorderSide(color: scheme.primary, width: 2)
              : BorderSide.none,
        ),
        child: InkWell(
          key: Key('plan-grid-${formatIsoDate(day.date)}'),
          borderRadius: BorderRadius.circular(8),
          onTap: () => context.push(
            '/routines/$routineId/days/${formatIsoDate(day.date)}',
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('${day.date.day}', style: textStyle),
              Text(
                day.shortLabel,
                maxLines: 1,
                overflow: TextOverflow.clip,
                style: textStyle?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
