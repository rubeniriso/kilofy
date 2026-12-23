import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/l10n/calendar_strings.dart';
import 'package:gym_app/l10n/home_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/theme.dart';
import 'package:gym_app/widgets/calendar_drag.dart';
import 'package:gym_app/widgets/database_view.dart';
import 'package:gym_app/widgets/month_pager.dart';
import 'package:gym_app/widgets/move_day.dart';
import 'package:gym_app/widgets/swap_workout.dart';

/// The plan one month at a time, with the day picked on it below.
class PlanMonthView extends ConsumerStatefulWidget {
  const PlanMonthView({super.key, required this.routineId});

  final int routineId;

  /// Weekday labels plus six weeks of cells.
  static const _height = 20.0 + 6 * _rowHeight;
  static const _rowHeight = 50.0;

  @override
  ConsumerState<PlanMonthView> createState() => _PlanMonthViewState();
}

class _PlanMonthViewState extends ConsumerState<PlanMonthView> {
  late var _selected = dateOnly(ref.read(clockProvider)());

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MonthPager(
          height: PlanMonthView._height,
          monthBuilder: (context, month) => _PlanMonth(
            routineId: widget.routineId,
            month: month,
            rowHeight: PlanMonthView._rowHeight,
            selected: _selected,
            onSelect: (day) => setState(() => _selected = day),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 16,
          runSpacing: 4,
          children: [
            _Legend(s.text('Done'), fill: scheme.primaryContainer),
            _Legend(s.calendarPlanned(), border: scheme.outline),
            Text(
              s.text('Hold and drag a day to move it.'),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _SelectedDay(routineId: widget.routineId, date: _selected),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend(this.label, {this.fill, this.border});

  final String label;
  final Color? fill;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final border = this.border;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: fill,
            border: border == null ? null : Border.all(color: border),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// What the picked day holds, and what can be done with it.
class _SelectedDay extends ConsumerWidget {
  const _SelectedDay({required this.routineId, required this.date});

  final int routineId;
  final DateTime date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(
      planMonthProvider((
        routineId: routineId,
        year: date.year,
        month: date.month,
      )),
    );
    final day = month.value
        ?.where((item) => dateOnly(item.date) == date)
        .firstOrNull;
    if (day == null) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    final s = context.s;
    final iso = formatIsoDate(date);
    final view = day.isRest || day.logged
        ? null
        : ref.watch(dayProvider((routineId: routineId, iso: iso))).value;
    final detail = switch (view) {
      TodayWorkout(:final exercises) => s.workoutSize(exercises),
      _ => day.logged ? s.text('Logged') : null,
    };
    return Card(
      key: const Key('plan-selected-day'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.longDate(date),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              day.isRest
                  ? s.text('Rest')
                  : day.needsWorkout
                  ? s.text('Choose a workout')
                  : s.workoutName(day.workoutName ?? 'Workout'),
              style: theme.textTheme.titleLarge,
            ),
            if (detail != null)
              Text(
                detail,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: day.isRest
                      ? FilledButton.tonal(
                          key: const Key('plan-assign-day'),
                          style: _compact,
                          onPressed: () => swapWorkout(
                            context,
                            ref,
                            routineId: routineId,
                            day: date,
                          ),
                          child: Text(s.text('Choose a workout')),
                        )
                      : FilledButton.tonal(
                          key: const Key('plan-open-day'),
                          style: _compact,
                          onPressed: () =>
                              context.push('/routines/$routineId/days/$iso'),
                          child: Text(
                            s.text('View workout'),
                            textAlign: TextAlign.center,
                          ),
                        ),
                ),
                if (!day.isRest && !day.logged && !day.needsWorkout) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.tonal(
                      key: const Key('plan-move-day'),
                      style: _compact,
                      onPressed: () => moveDay(
                        context,
                        ref,
                        routineId: routineId,
                        day: date,
                      ),
                      child: Text(
                        s.text('Move this day'),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  static final _compact = FilledButton.styleFrom(
    minimumSize: const Size(0, 48),
    padding: const EdgeInsets.symmetric(horizontal: 8),
  );
}

class _PlanMonth extends ConsumerWidget {
  const _PlanMonth({
    required this.routineId,
    required this.month,
    required this.rowHeight,
    required this.selected,
    required this.onSelect,
  });

  final int routineId;
  final DateTime month;
  final double rowHeight;
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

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
                              child: DraggableDayCell(
                                routineId: routineId,
                                day: day,
                                radius: AppRadius.tile,
                                child: _GridCell(
                                  day: day,
                                  selected: dateOnly(day.date) == selected,
                                  onTap: () => onSelect(dateOnly(day.date)),
                                ),
                              ),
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

/// A day of the month: filled when done, outlined when planned, plain when
/// it is rest.
class _GridCell extends StatelessWidget {
  const _GridCell({
    required this.day,
    required this.selected,
    required this.onTap,
  });

  final PlanDay day;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = context.s;
    final color = day.logged
        ? scheme.onPrimaryContainer
        : day.isRest
        ? scheme.onSurfaceVariant
        : scheme.onSurface;
    final style = Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: color, fontWeight: FontWeight.w600);
    final number = Text(
      '${day.date.day}',
      style: style?.copyWith(
        fontSize: 13,
        fontWeight: day.isRest ? FontWeight.w400 : FontWeight.w600,
        color: day.isToday ? scheme.onPrimary : color,
      ),
    );
    return Semantics(
      selected: selected,
      child: Material(
        color: day.logged
            ? scheme.primaryContainer
            : day.isRest
            ? Colors.transparent
            : scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.tile),
          side: selected
              ? BorderSide(color: scheme.primary, width: 2)
              : day.isRest || day.logged
              ? BorderSide.none
              : BorderSide(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('plan-grid-${formatIsoDate(day.date)}'),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (day.isToday)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: number,
                )
              else
                number,
              if (day.logged)
                Icon(
                  Icons.check,
                  size: 14,
                  color: color,
                  semanticLabel: s.text('Logged'),
                )
              else if (!day.isRest)
                Text(
                  day.shortLabel,
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  style: style,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
