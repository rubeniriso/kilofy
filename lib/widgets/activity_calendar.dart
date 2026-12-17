import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/calendar_drag.dart';
import 'package:gym_app/widgets/database_view.dart';
import 'package:gym_app/widgets/month_pager.dart';
import 'package:gym_app/widgets/session_actions.dart';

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
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: MonthPager(monthBuilder: _month),
    );
  }

  Widget _month(BuildContext context, DateTime month) {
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
    return DatabaseView(
      value: days,
      builder: (context, items) {
        final inMonth = [
          for (final day in items)
            if (day.date.month == month.month) day,
        ];
        final selected = _selectedDay(inMonth);
        final weeks = weeksOf(items);
        final theme = Theme.of(context);
        final s = context.s;
        // The month pages scroll vertically, so the month itself does not.
        return ListView(
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    selected == null
                        ? s.text('Logged workouts')
                        : _caption(s, selected),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                if (selected != null) _logAction(context, selected),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final label in s.weekdayInitials)
                  Expanded(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            for (final week in weeks)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    for (final day in week)
                      Expanded(
                        child: day.date.month == month.month
                            ? _cell(
                                context,
                                day,
                                selected,
                                plan[formatIsoDate(day.date)],
                              )
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  ActivityDay? _selectedDay(List<ActivityDay> days) {
    if (days.isEmpty) {
      return null;
    }
    final chosen = _selected;
    if (chosen != null) {
      for (final day in days) {
        if (day.date == chosen) {
          return day;
        }
      }
    }
    for (final day in days) {
      if (day.isToday) {
        return day;
      }
    }
    return null;
  }

  /// Log or edit the selected day, when it is today or before and has a
  /// workout to log.
  Widget _logAction(BuildContext context, ActivityDay day) {
    final today = dateOnly(ref.watch(clockProvider)());
    if (day.date.isAfter(today)) {
      return const SizedBox.shrink();
    }
    final view = ref
        .watch(
          dayProvider((
            routineId: widget.routineId,
            iso: formatIsoDate(day.date),
          )),
        )
        .value;
    if (view is! TodayWorkout) {
      return const SizedBox.shrink();
    }
    final s = context.s;
    return TextButton.icon(
      key: Key('calendar-log-${formatIsoDate(day.date)}'),
      style: TextButton.styleFrom(
        visualDensity: VisualDensity.compact,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      onPressed: () => pushDayLog(context, widget.routineId, day.date),
      icon: Icon(view.logged ? Icons.edit_outlined : Icons.add, size: 18),
      label: Text(view.logged ? s.text('Edit log') : s.text('Log session')),
    );
  }

  String _caption(AppStrings s, ActivityDay day) {
    final date = s.longDate(day.date);
    if (day.logged && day.workoutName != null) {
      return '$date · ${s.workoutName(day.workoutName!)}';
    }
    if (day.planRest) {
      return '$date · ${s.text('Rest')}';
    }
    if (day.planNeedsWorkout) {
      return '$date · ${s.text('Choose a workout')}';
    }
    if (day.planName != null) {
      return '$date · ${s.workoutName(day.planName!)}';
    }
    return '$date · ${s.text('No workout logged')}';
  }

  Widget _cell(
    BuildContext context,
    ActivityDay day,
    ActivityDay? selected,
    PlanDay? plan,
  ) {
    final cell = _cellBody(context, day, selected, plan);
    if (plan == null) {
      return cell;
    }
    return DraggableDayCell(
      routineId: widget.routineId,
      day: plan,
      radius: 4,
      child: cell,
    );
  }

  Widget _cellBody(
    BuildContext context,
    ActivityDay day,
    ActivityDay? selected,
    PlanDay? plan,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final isSelected = selected != null && selected.date == day.date;
    // A weekly plan shows its workouts too, so a missed one can be found
    // and dragged.
    final planned =
        !day.showsPlan &&
            !day.logged &&
            plan != null &&
            !plan.isRest &&
            plan.workoutName != null
        ? context.s.workoutName(plan.workoutName!)
        : null;
    final showsPlan = day.showsPlan || planned != null;
    final labelStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: day.logged ? scheme.onPrimary : scheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.all(2),
      child: Material(
        color: day.logged ? scheme.primary : scheme.surfaceContainerHighest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: day.isToday || isSelected
              ? BorderSide(
                  color: day.logged ? scheme.onPrimary : scheme.primary,
                  width: 2,
                )
              : BorderSide.none,
        ),
        child: InkWell(
          key: Key('activity-day-${formatIsoDate(day.date)}'),
          onTap: () => setState(() => _selected = day.date),
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            height: showsPlan ? 40 : 28,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('${day.date.day}', style: labelStyle),
                if (planned != null)
                  Text(
                    planned,
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: labelStyle?.copyWith(fontSize: 10),
                  )
                else if (showsPlan)
                  Text(
                    patternCalendarLabel(
                      isRest: day.planRest,
                      needsWorkout: day.planNeedsWorkout,
                      workoutName: day.planName == null
                          ? null
                          : context.s.workoutName(day.planName!),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: labelStyle?.copyWith(fontSize: 10),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
