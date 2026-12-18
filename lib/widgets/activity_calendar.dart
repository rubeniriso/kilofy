import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/l10n/calendar_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/calendar_drag.dart';
import 'package:gym_app/widgets/database_view.dart';
import 'package:gym_app/widgets/month_pager.dart';
import 'package:gym_app/widgets/session_actions.dart';
import 'package:gym_app/widgets/ui.dart';

/// Progress › Calendar: logged and planned workouts month by month, with
/// the chosen day below to log or edit it.
class ActivityCalendar extends ConsumerStatefulWidget {
  const ActivityCalendar({super.key, required this.routineId});

  final int routineId;

  @override
  ConsumerState<ActivityCalendar> createState() => _ActivityCalendarState();
}

class _ActivityCalendarState extends ConsumerState<ActivityCalendar> {
  DateTime? _selected;

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(ref.watch(clockProvider)());
    final selected = _selected ?? today;
    return LayoutBuilder(
      builder: (context, constraints) {
        // Six rows always fit, so the grid doesn't jump between months. Rows
        // grow on tall screens and the view scrolls on short ones.
        final room = constraints.maxHeight - _cardHeight - _monthHeader - 24;
        final rowHeight = ((room - _gridHeader - _gridFooter) / 6).clamp(
          40.0,
          56.0,
        );
        return ListView(
          key: const Key('activity-calendar'),
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
          children: [
            SelectedDayCard(
              routineId: widget.routineId,
              day: selected,
              today: today,
            ),
            const SizedBox(height: 4),
            MonthPager(
              height: _gridHeader + 6 * rowHeight + _gridFooter,
              monthBuilder: (context, month) =>
                  _month(context, month, rowHeight),
            ),
          ],
        );
      },
    );
  }

  static const _cardHeight = 118.0;
  static const _monthHeader = 48.0;
  static const _gridHeader = 22.0;
  static const _gridFooter = 30.0;

  Widget _month(BuildContext context, DateTime month, double rowHeight) {
    final days = ref.watch(
      activityMonthProvider((
        routineId: widget.routineId,
        year: month.year,
        month: month.month,
      )),
    );
    final routine = ref.watch(routineDetailsProvider(widget.routineId)).value;
    // The plan of each day, so workouts can be dragged to another day.
    final plan = routine == null || routine.isDynamic
        ? const <String, PlanDay>{}
        : {
            for (final day
                in ref
                        .watch(
                          planMonthProvider((
                            routineId: widget.routineId,
                            year: month.year,
                            month: month.month,
                          )),
                        )
                        .value ??
                    const <PlanDay>[])
              formatIsoDate(day.date): day,
          };
    final today = dateOnly(ref.watch(clockProvider)());
    final selected = _selected ?? today;
    return DatabaseView(
      value: days,
      builder: (context, items) {
        final weeks = weeksOf(items);
        final theme = Theme.of(context);
        final s = context.s;
        final logged = items
            .where((day) => day.date.month == month.month && day.logged)
            .length;
        const header = _gridHeader;
        const footer = _gridFooter;
        // The month pages scroll vertically, so the month itself does not.
        return ListView(
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: header,
              child: Row(
                children: [
                  for (final (index, label) in s.weekdayInitials.indexed)
                    Expanded(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: index >= 5
                              ? theme.colorScheme.outline
                              : theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            for (final week in weeks)
              SizedBox(
                height: rowHeight,
                child: Row(
                  children: [
                    for (final day in week)
                      Expanded(
                        child: day.date.month == month.month
                            ? _cell(
                                context,
                                day,
                                selected,
                                today,
                                plan[formatIsoDate(day.date)],
                              )
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
              ),
            SizedBox(
              height: footer,
              child: Row(
                children: [
                  _Legend(
                    color: theme.colorScheme.primary,
                    label: s.calendarLoggedPill(),
                  ),
                  const SizedBox(width: 12),
                  _Legend(
                    color: theme.colorScheme.secondaryContainer,
                    label: s.calendarPlanned(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      s.monthLogged(logged),
                      key: const Key('calendar-month-count'),
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _cell(
    BuildContext context,
    ActivityDay day,
    DateTime selected,
    DateTime today,
    PlanDay? plan,
  ) {
    final cell = _CalendarCell(
      day: day,
      plan: plan,
      selected: selected == day.date,
      future: day.date.isAfter(today),
      onTap: () => setState(() => _selected = day.date),
    );
    if (plan == null) {
      return cell;
    }
    return DraggableDayCell(
      routineId: widget.routineId,
      day: plan,
      radius: 12,
      child: cell,
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _CalendarCell extends StatelessWidget {
  const _CalendarCell({
    required this.day,
    required this.plan,
    required this.selected,
    required this.future,
    required this.onTap,
  });

  final ActivityDay day;
  final PlanDay? plan;
  final bool selected;
  final bool future;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = context.s;
    // What the day holds: the logged workout, else the planned one.
    final plan = this.plan;
    final String? label;
    if (day.logged) {
      label = day.workoutName == null
          ? null
          : patternCalendarLabel(
              isRest: false,
              needsWorkout: false,
              workoutName: s.workoutName(day.workoutName!),
            );
    } else if (day.showsPlan) {
      label = day.planRest
          ? null
          : patternCalendarLabel(
              isRest: false,
              needsWorkout: day.planNeedsWorkout,
              workoutName: day.planName == null
                  ? null
                  : s.workoutName(day.planName!),
            );
    } else if (plan != null && !plan.isRest && plan.workoutName != null) {
      label = patternCalendarLabel(
        isRest: false,
        needsWorkout: false,
        workoutName: s.workoutName(plan.workoutName!),
      );
    } else {
      label = null;
    }
    final planned = !day.logged && label != null;
    final missed = planned && !future && !day.isToday;
    final (Color background, Color foreground) = day.logged
        ? (scheme.primary, scheme.onPrimary)
        : missed
        ? (Colors.transparent, scheme.onSurfaceVariant)
        : planned
        ? (scheme.secondaryContainer, scheme.onSecondaryContainer)
        : (Colors.transparent, scheme.onSurface);
    final BorderSide side;
    if (selected && !day.isToday) {
      side = BorderSide(color: scheme.onSurface, width: 2);
    } else if (day.isToday) {
      side = BorderSide(color: scheme.primary, width: 2);
    } else if (missed) {
      side = BorderSide(color: scheme.outlineVariant);
    } else {
      side = BorderSide.none;
    }
    final number = theme.textTheme.labelLarge?.copyWith(
      color: day.isToday && !day.logged ? scheme.primary : foreground,
      fontWeight: day.isToday || day.logged ? FontWeight.w700 : FontWeight.w500,
    );
    return Padding(
      padding: const EdgeInsets.all(2),
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: side,
        ),
        child: InkWell(
          key: Key('activity-day-${formatIsoDate(day.date)}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('${day.date.day}', style: number),
              if (label != null)
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    height: 1.1,
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The chosen day of the calendar: its workout and the button to log it,
/// edit its log or open it.
class SelectedDayCard extends ConsumerWidget {
  const SelectedDayCard({
    super.key,
    required this.routineId,
    required this.day,
    required this.today,
  });

  final int routineId;
  final DateTime day;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = context.s;
    final iso = formatIsoDate(day);
    final view = ref.watch(dayProvider((routineId: routineId, iso: iso))).value;
    final future = day.isAfter(today);
    final workout = view is TodayWorkout ? view : null;
    final logged = workout?.logged ?? false;
    final title = switch (view) {
      TodayWorkout(:final workoutName) => s.workoutName(workoutName),
      TodayRest() => s.restDayTitle(),
      TodayNeedsWorkout() => s.text('Choose a workout'),
      _ => s.noPlanTitle(),
    };
    final detail = [
      s.longDate(day),
      if (workout != null && workout.exercises.isNotEmpty)
        s.exerciseCount(workout.exercises.length),
    ].join(' · ');
    final pill = workout == null
        ? null
        : logged
        ? InfoPill(s.calendarLoggedPill(), tone: PillTone.positive)
        : future || day == today
        ? InfoPill(s.calendarPlanned())
        : InfoPill(s.calendarMissed());
    final canLog = workout != null && !future;
    final onBadge = logged ? scheme.onPrimary : scheme.onPrimaryContainer;
    return Material(
      key: const Key('calendar-selected-day'),
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: logged ? scheme.primary : scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        s.weekdayShort(day.weekday),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: onBadge,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.6,
                        ),
                      ),
                      Text(
                        '${day.day}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: onBadge,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        key: const Key('calendar-selected-title'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        detail,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (pill != null) ...[const SizedBox(width: 8), pill],
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: Key('calendar-open-$iso'),
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () =>
                        context.push('/routines/$routineId/days/$iso'),
                    icon: const Icon(Icons.event_note_outlined, size: 18),
                    label: Text(s.openDay()),
                  ),
                ),
                if (canLog) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      key: Key('calendar-log-$iso'),
                      style: FilledButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: () => pushDayLog(context, routineId, day),
                      icon: Icon(
                        logged ? Icons.edit_outlined : Icons.add,
                        size: 18,
                      ),
                      label: Text(
                        logged ? s.text('Edit log') : s.text('Log session'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
}
