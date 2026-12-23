import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/schedule.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/l10n/home_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/theme.dart';
import 'package:gym_app/widgets/database_view.dart';
import 'package:gym_app/widgets/plan_day_card.dart';
import 'package:gym_app/widgets/skip_today.dart';
import 'package:gym_app/widgets/swap_workout.dart';

/// The 7 dated plan days of one week of a routine.
final planWeekProvider =
    FutureProvider.family<List<PlanDay>, ({int routineId, String iso})>((
      ref,
      key,
    ) async {
      ref.watch(dataRevisionProvider);
      final repository = await ref.watch(repositoryProvider.future);
      return repository.planWeek(
        key.routineId,
        parseIsoDate(key.iso),
        ref.watch(clockProvider)(),
      );
    });

/// "This week" of a weekly or pattern routine: dated day cards that can be dragged to
/// move workouts on those dates only. Arrows change the week.
class WeekAdjustView extends ConsumerStatefulWidget {
  const WeekAdjustView({
    super.key,
    required this.routineId,
    required this.weekStart,
  });

  final int routineId;

  /// Weekday the routine's week starts on (1 = Monday).
  final int weekStart;

  @override
  ConsumerState<WeekAdjustView> createState() => _WeekAdjustViewState();
}

class _WeekAdjustViewState extends ConsumerState<WeekAdjustView> {
  int _offset = 0;

  DateTime _start(DateTime today) =>
      addCalendarDays(startOfWeek(today, widget.weekStart), _offset * 7);

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final today = dateOnly(ref.watch(clockProvider)());
    final start = _start(today);
    final end = addCalendarDays(start, 6);
    final week = ref.watch(
      planWeekProvider((
        routineId: widget.routineId,
        iso: formatIsoDate(start),
      )),
    );
    final messenger = ScaffoldMessenger.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              key: const Key('week-prev'),
              tooltip: s.text('Previous week'),
              onPressed: () => setState(() => _offset--),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                '${s.shortDay(start)} – ${s.shortDay(end)}',
                key: const Key('week-range'),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall,
              ),
            ),
            IconButton(
              key: const Key('week-next'),
              tooltip: s.text('Next week'),
              onPressed: () => setState(() => _offset++),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 4),
        DatabaseView(
          value: week,
          builder: (context, days) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _WeekList(
                routineId: widget.routineId,
                days: days,
                onMove: (sources) => adjustDays(
                  ref,
                  messenger,
                  message: s.text('Day moved.'),
                  undoLabel: s.text('Undo'),
                  action: (repository) => repository.rearrangeDays(
                    routineId: widget.routineId,
                    days: [for (final day in days) day.date],
                    sources: sources,
                  ),
                ),
              ),
              Text(
                s.text('Drag a day to move it. Only these dates change.'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (days.any(
                (day) =>
                    !day.logged &&
                    (day.swapped ||
                        day.movedFrom != null ||
                        day.movedTo != null),
              ))
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    key: const Key('reset-week'),
                    onPressed: () => adjustDays(
                      ref,
                      messenger,
                      message: s.text('Week reset.'),
                      undoLabel: s.text('Undo'),
                      action: (repository) => repository.resetWeek(
                        routineId: widget.routineId,
                        weekStart: start,
                      ),
                    ),
                    icon: const Icon(Icons.restart_alt),
                    label: Text(s.text('Reset week')),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WeekList extends StatelessWidget {
  const _WeekList({
    required this.routineId,
    required this.days,
    required this.onMove,
  });

  final int routineId;
  final List<PlanDay> days;
  final void Function(List<DateTime> sources) onMove;

  @override
  Widget build(BuildContext context) {
    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      itemCount: days.length,
      onReorder: (from, to) {
        if (to > from) {
          to -= 1;
        }
        if (from == to) {
          return;
        }
        final sources = [for (final day in days) day.date];
        final moved = sources.removeAt(from);
        sources.insert(to, moved);
        onMove(sources);
      },
      itemBuilder: (context, index) => Padding(
        key: ValueKey(formatIsoDate(days[index].date)),
        padding: const EdgeInsets.only(bottom: 8),
        child: _WeekDay(routineId: routineId, day: days[index], index: index),
      ),
    );
  }
}

/// A day of the week: done, planned or rest. Today also has what can be
/// done with it.
class _WeekDay extends ConsumerWidget {
  const _WeekDay({
    required this.routineId,
    required this.day,
    required this.index,
  });

  final int routineId;
  final PlanDay day;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final iso = formatIsoDate(day.date);
    final planned = !day.isRest && !day.needsWorkout && !day.logged;
    final view = planned
        ? ref.watch(dayProvider((routineId: routineId, iso: iso))).value
        : null;
    final home = day.isToday
        ? ref.watch(routineHomeProvider(routineId)).value
        : null;
    final color = day.isToday ? scheme.onPrimaryContainer : scheme.onSurface;
    final muted = day.isToday
        ? scheme.onPrimaryContainer
        : scheme.onSurfaceVariant;
    final notes = [
      if (day.isToday) s.text('Today'),
      if (day.logged) s.text('Logged'),
      if (day.movedFrom != null) s.fromDay(day.movedFrom!),
      if (day.movedTo != null) s.movedToDay(day.movedTo!),
      if (view is TodayWorkout) s.workoutSize(view.exercises),
    ];
    final drag = ReorderableDragStartListener(
      key: Key('week-drag-$iso'),
      index: index,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Icon(
          Icons.drag_indicator,
          color: muted,
          semanticLabel: s.text('Move day'),
        ),
      ),
    );
    final trailing = day.logged
        ? Padding(
            padding: const EdgeInsets.all(12),
            child: Icon(Icons.check_circle, color: scheme.primary),
          )
        : day.isRest
        ? IconButton(
            tooltip: s.text('Choose a workout'),
            onPressed: () =>
                swapWorkout(context, ref, routineId: routineId, day: day.date),
            icon: Icon(Icons.add, color: muted),
          )
        : day.needsWorkout
        ? const SizedBox(width: 48)
        : drag;
    final trains = day.isToday && planned && home != null && !home.skippedToday;
    final row = InkWell(
      onTap: () => context.push('/routines/$routineId/days/$iso'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 10, 4, 10),
        child: Row(
          children: [
            SizedBox(
              width: 52,
              child: Column(
                children: [
                  Text(
                    s.weekdayInitials[day.date.weekday - 1],
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                  Text(
                    '${day.date.day}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: day.isRest ? muted : color,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    day.isRest
                        ? s.text('Rest')
                        : day.needsWorkout
                        ? s.text('Choose a workout')
                        : s.workoutName(day.workoutName ?? 'Workout'),
                    style: day.isRest
                        ? theme.textTheme.bodyLarge?.copyWith(color: muted)
                        : theme.textTheme.titleMedium?.copyWith(color: color),
                  ),
                  if (notes.isNotEmpty)
                    Text(
                      notes.join(' · '),
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                ],
              ),
            ),
            if (trains)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: FilledButton(
                  key: const Key('plan-train'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onPressed: () => context.push(
                    view is TodayWorkout && !view.hasStrength
                        ? '/routines/$routineId/log'
                        : '/routines/$routineId/autopilot',
                  ),
                  child: Text(s.text('Train')),
                ),
              ),
            trailing,
          ],
        ),
      ),
    );
    final radius = BorderRadius.circular(AppRadius.card);
    final body = day.isToday
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              row,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: TodayOptions(routineId: routineId),
              ),
            ],
          )
        : row;
    final key = Key('week-day-$iso');
    if (day.isRest && !day.isToday) {
      return CustomPaint(
        key: key,
        foregroundPainter: DashedBorderPainter(
          color: scheme.outlineVariant,
          radius: AppRadius.card,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: body,
        ),
      );
    }
    return Material(
      key: key,
      color: day.isToday
          ? scheme.primaryContainer
          : scheme.surfaceContainerLowest,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: day.isToday
            ? BorderSide.none
            : BorderSide(color: scheme.outlineVariant),
      ),
      child: body,
    );
  }
}
