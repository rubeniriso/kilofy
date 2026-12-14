import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/schedule.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/database_view.dart';
import 'package:gym_app/widgets/plan_day_card.dart';
import 'package:gym_app/widgets/skip_today.dart';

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

/// "This week" of a weekly routine: dated day cards that can be dragged to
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
        Text(
          s.text('Drag a day to move it. Only these dates change.'),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        DatabaseView(
          value: week,
          builder: (context, days) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _WeekList(
                days: days,
                today: today,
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
    required this.days,
    required this.today,
    required this.onMove,
  });

  final List<PlanDay> days;
  final DateTime today;
  final void Function(List<DateTime> sources) onMove;

  bool _movable(PlanDay day) =>
      !day.logged && !day.needsWorkout && !day.date.isBefore(today);

  @override
  Widget build(BuildContext context) {
    final s = context.s;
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
      itemBuilder: (context, index) {
        final day = days[index];
        final iso = formatIsoDate(day.date);
        final notes = [
          if (day.isToday) s.text('Today'),
          if (day.logged) s.text('Logged'),
          if (day.movedFrom != null) s.fromDay(day.movedFrom!),
          if (day.movedTo != null) s.movedToDay(day.movedTo!),
        ];
        return Padding(
          key: ValueKey(iso),
          padding: const EdgeInsets.only(bottom: 8),
          child: PlanDayCard(
            key: Key('week-day-$iso'),
            label: s.shortDay(day.date),
            title: day.isRest
                ? s.text('Rest')
                : day.needsWorkout
                ? s.text('Choose a workout')
                : s.workoutName(day.workoutName ?? 'Workout'),
            subtitle: notes.isEmpty ? null : notes.join(' · '),
            isRest: day.isRest,
            dragHandle: _movable(day)
                ? ReorderableDragStartListener(
                    key: Key('week-drag-$iso'),
                    index: index,
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(Icons.drag_indicator),
                    ),
                  )
                : const SizedBox(width: 40),
          ),
        );
      },
    );
  }
}
