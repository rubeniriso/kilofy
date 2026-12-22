import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/routine_kind.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/bottom_sheet.dart';
import 'package:gym_app/widgets/database_view.dart';
import 'package:gym_app/widgets/ui.dart';

/// Picks how many days to push the plan.
class DayStepper extends StatelessWidget {
  const DayStepper({
    super.key,
    required this.days,
    required this.min,
    required this.onChanged,
    this.max = 30,
  });

  final int days;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.outlined(
          key: const Key('days-less'),
          tooltip: s.text('Fewer days'),
          onPressed: days > min ? () => onChanged(days - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        SizedBox(
          width: 96,
          child: Text(
            s.dayCount(days),
            key: const Key('days-value'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton.outlined(
          key: const Key('days-more'),
          tooltip: s.text('More days'),
          onPressed: days < max ? () => onChanged(days + 1) : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

/// Options for an open training day: postpone or skip it, and, as its own
/// button, do the next planned workout today instead.
class CantTrainTodayButton extends StatelessWidget {
  const CantTrainTodayButton({
    super.key,
    required this.routineId,
    required this.day,
    this.next,
    this.weekly = false,
  });

  final int routineId;
  final DateTime day;

  /// Next planned workout, offered instead of today's.
  final MissedWorkout? next;

  /// A weekly routine: changes touch single dates, never the whole plan.
  final bool weekly;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 4,
      children: [
        CantTrainButton(routineId: routineId, day: day, weekly: weekly),
        if (next != null)
          SkipToNextWorkoutButton(
            key: const Key('pull-next-instead'),
            routineId: routineId,
            day: day,
            confirm: next,
            weekly: weekly,
          ),
      ],
    );
  }
}

/// Opens the choice to postpone or skip today's workout.
class CantTrainButton extends StatelessWidget {
  const CantTrainButton({
    super.key,
    required this.routineId,
    required this.day,
    required this.weekly,
    this.compact = false,
  });

  /// Text alone, to share a row in the Home hero.
  final bool compact;

  final int routineId;
  final DateTime day;
  final bool weekly;

  @override
  Widget build(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    void open() => showAppBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => weekly
          ? _MoveDaySheet(routineId: routineId, day: day, messenger: messenger)
          : _CantTrainSheet(routineId: routineId, day: day),
    );
    final label = Text(
      context.s.text("Can't train today"),
      textAlign: TextAlign.center,
    );
    if (compact) {
      return TextButton(
        key: const Key('cant-train-today'),
        style: heroLinkStyle(context),
        onPressed: open,
        child: label,
      );
    }
    return TextButton.icon(
      key: const Key('cant-train-today'),
      onPressed: open,
      icon: const Icon(Icons.event_repeat_outlined),
      label: label,
    );
  }
}

/// Free days from [from] on, for a moved workout.
final freeDaysProvider =
    FutureProvider.family<List<DateTime>, ({int routineId, String iso})>((
      ref,
      key,
    ) async {
      ref.watch(dataRevisionProvider);
      final repository = await ref.watch(repositoryProvider.future);
      return repository.freeDays(key.routineId, parseIsoDate(key.iso));
    });

/// Workout days from [iso] on, with moves laid over the plan.
final plannedWorkoutsProvider =
    FutureProvider.family<List<MissedWorkout>, ({int routineId, String iso})>((
      ref,
      key,
    ) async {
      ref.watch(dataRevisionProvider);
      final repository = await ref.watch(repositoryProvider.future);
      return repository.plannedWorkouts(
        key.routineId,
        parseIsoDate(key.iso),
        days: 7,
      );
    });

/// Runs a day adjustment and offers to undo it.
Future<void> adjustDays(
  WidgetRef ref,
  ScaffoldMessengerState messenger, {
  required String message,
  required String undoLabel,
  required Future<DayAdjustment> Function(GymRepository repository) action,
}) async {
  final container = ProviderScope.containerOf(ref.context, listen: false);
  final DayAdjustment adjustment;
  try {
    adjustment = await ref.mutate(action);
  } on ArgumentError catch (error) {
    messenger.showSnackBar(SnackBar(content: Text('${error.message}')));
    return;
  }
  // Undo is for the latest change: don't queue it behind an older one.
  messenger.clearSnackBars();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      persist: false,
      action: SnackBarAction(
        label: undoLabel,
        onPressed: () => container.mutate(
          (repository) => repository.undoDayAdjustment(adjustment),
        ),
      ),
    ),
  );
}

/// Can't train today, in a weekly routine: move today's workout to a free
/// day (also next week), push the workouts to the next rest day, or skip
/// it. Only those dates change.
class _MoveDaySheet extends ConsumerStatefulWidget {
  const _MoveDaySheet({
    required this.routineId,
    required this.day,
    required this.messenger,
  });

  final int routineId;
  final DateTime day;
  final ScaffoldMessengerState messenger;

  @override
  ConsumerState<_MoveDaySheet> createState() => _MoveDaySheetState();
}

class _MoveDaySheetState extends ConsumerState<_MoveDaySheet> {
  var _busy = false;

  Future<void> _adjust(
    String message,
    Future<DayAdjustment> Function(GymRepository repository) action,
  ) async {
    setState(() => _busy = true);
    final s = context.s;
    Navigator.of(context).pop();
    await adjustDays(
      ref,
      widget.messenger,
      message: message,
      undoLabel: s.text('Undo'),
      action: action,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final tomorrow = addCalendarDays(dateOnly(widget.day), 1);
    final free =
        ref
            .watch(
              freeDaysProvider((
                routineId: widget.routineId,
                iso: formatIsoDate(tomorrow),
              )),
            )
            .value ??
        const <DateTime>[];
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.text("Can't train today"),
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            Text(
              s.text('Move to another day'),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              s.text(
                'Today becomes rest. The rest of the week stays as it is.',
              ),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            if (free.isEmpty)
              Text(s.text('No free days in the next two weeks.'))
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final day in free)
                    ActionChip(
                      key: Key('move-to-${formatIsoDate(day)}'),
                      label: Text(s.shortDay(day)),
                      onPressed: _busy
                          ? null
                          : () => _adjust(
                              s.movedTo(day),
                              (repository) => repository.moveWorkoutTo(
                                routineId: widget.routineId,
                                from: widget.day,
                                to: day,
                              ),
                            ),
                    ),
                ],
              ),
            const Divider(height: 40),
            Text(
              s.text('Push to the next rest day'),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              s.text(
                "Today's workout and the next ones move one day later, up to "
                'the first rest day.',
              ),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('push-until-rest'),
                onPressed: _busy
                    ? null
                    : () => _adjust(
                        s.text('Workouts pushed one day.'),
                        (repository) => repository.pushUntilRest(
                          routineId: widget.routineId,
                          from: widget.day,
                        ),
                      ),
                child: Text(s.text('Push to the next rest day')),
              ),
            ),
            const Divider(height: 40),
            Text(s.text('Skip today'), style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              s.text(
                'The calendar stays as it is. Weights follow your last '
                'logged session.',
              ),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                key: const Key('skip-today'),
                onPressed: _busy
                    ? null
                    : () async {
                        setState(() => _busy = true);
                        await ref.mutate(
                          (repository) => repository.skipToday(
                            routineId: widget.routineId,
                            now: widget.day,
                          ),
                        );
                        if (context.mounted) {
                          Navigator.of(context).pop();
                        }
                      },
                child: Text(s.text('Skip today')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CantTrainSheet extends ConsumerStatefulWidget {
  const _CantTrainSheet({required this.routineId, required this.day});

  final int routineId;
  final DateTime day;

  @override
  ConsumerState<_CantTrainSheet> createState() => _CantTrainSheetState();
}

class _CantTrainSheetState extends ConsumerState<_CantTrainSheet> {
  var _days = 1;
  var _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    await action();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.text("Can't train today"),
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            Text(s.text('Postpone'), style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              s.text(
                "Today's workout and the rest of the plan move later. The "
                'days in between are rest.',
              ),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            DayStepper(
              days: _days,
              min: 1,
              onChanged: (days) => setState(() => _days = days),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('postpone-today'),
                onPressed: _busy
                    ? null
                    : () => _run(
                        () => ref.mutate(
                          (repository) => repository.postponeToday(
                            routineId: widget.routineId,
                            now: widget.day,
                            days: _days,
                          ),
                        ),
                      ),
                child: Text('${s.text('Postpone')} · ${s.dayCount(_days)}'),
              ),
            ),
            const Divider(height: 40),
            Text(s.text('Skip today'), style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              s.text(
                'The calendar stays as it is. Weights follow your last '
                'logged session.',
              ),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                key: const Key('skip-today'),
                onPressed: _busy
                    ? null
                    : () => _run(
                        () => ref.mutate(
                          (repository) => repository.skipToday(
                            routineId: widget.routineId,
                            now: widget.day,
                          ),
                        ),
                      ),
                child: Text(s.text('Skip today')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown instead of the session buttons once today is skipped.
class SkippedTodayBar extends ConsumerWidget {
  const SkippedTodayBar({
    super.key,
    required this.routineId,
    required this.day,
  });

  final int routineId;
  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    return Row(
      children: [
        const Icon(Icons.event_busy_outlined),
        const SizedBox(width: 12),
        Expanded(child: Text(s.text('You skipped today.'))),
        TextButton(
          key: const Key('undo-skip-today'),
          onPressed: () => ref.mutate(
            (repository) =>
                repository.undoSkipToday(routineId: routineId, now: day),
          ),
          child: Text(s.text('Undo')),
        ),
      ],
    );
  }
}

/// On a rest day, brings the next workout to today.
class PullNextWorkoutButton extends ConsumerWidget {
  const PullNextWorkoutButton({
    super.key,
    required this.routineId,
    required this.day,
    required this.next,
    this.weekly = false,
    this.showNext = true,
  });

  final int routineId;
  final DateTime day;
  final MissedWorkout next;

  /// Say which workout is next. Off where the screen already does.
  final bool showNext;

  /// Weekly routine: bring one workout to today; its day becomes rest.
  final bool weekly;

  Future<void> _other(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final s = context.s;
    final chosen = await showAppBottomSheet<MissedWorkout>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _WorkoutDaySheet(
        routineId: routineId,
        from: addCalendarDays(dateOnly(day), 1),
      ),
    );
    if (chosen == null) {
      return;
    }
    await adjustDays(
      ref,
      messenger,
      message: s.text('Next workout moved to today.'),
      undoLabel: s.text('Undo'),
      action: (repository) =>
          repository.pullDay(routineId: routineId, from: chosen.date, to: day),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 4,
          children: [
            SkipToNextWorkoutButton(
              key: const Key('pull-next-workout'),
              routineId: routineId,
              day: day,
              next: next,
              weekly: weekly,
            ),
            if (weekly)
              TextButton.icon(
                key: const Key('pull-other-day'),
                onPressed: () => _other(context, ref),
                icon: const Icon(Icons.date_range_outlined),
                label: Text(s.text('Choose another day')),
              ),
          ],
        ),
        if (showNext)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              s.nextWorkoutLine(next),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}

/// Today's calendar options for a routine, for screens that show its plan:
/// postpone or skip an open workout, bring the next one forward on a rest
/// day, or undo a skip. Shows nothing when none applies.
class TodayOptions extends ConsumerWidget {
  const TodayOptions({super.key, required this.routineId});

  final int routineId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(routineHomeProvider(routineId));
    return DatabaseView(
      value: home,
      builder: (context, data) {
        final today = data.today;
        final Widget child;
        if (data.kind == null || data.kind == RoutineKind.dynamicDay) {
          return const SizedBox.shrink();
        } else if (today is TodayWorkout && data.skippedToday) {
          child = SkippedTodayBar(routineId: routineId, day: data.day);
        } else if (today is TodayWorkout && !today.logged) {
          child = CantTrainTodayButton(
            routineId: routineId,
            day: data.day,
            next: data.nextWorkout,
            weekly: data.kind == RoutineKind.staticWeek,
          );
        } else if (today is TodayRest && data.nextWorkout != null) {
          child = PullNextWorkoutButton(
            routineId: routineId,
            day: data.day,
            next: data.nextWorkout!,
            weekly: data.kind == RoutineKind.staticWeek,
          );
        } else {
          return const SizedBox.shrink();
        }
        return Padding(
          key: const Key('today-options'),
          padding: const EdgeInsets.only(bottom: 12),
          child: Align(alignment: Alignment.centerLeft, child: child),
        );
      },
    );
  }
}

/// Brings the next planned workout to today, with an undo. With [confirm]
/// (a training day), asks first, since today's workout is dropped.
class SkipToNextWorkoutButton extends ConsumerWidget {
  const SkipToNextWorkoutButton({
    super.key,
    required this.routineId,
    required this.day,
    this.confirm,
    this.next,
    this.weekly = false,
  });

  final int routineId;
  final DateTime day;
  final MissedWorkout? confirm;

  /// The workout brought to today. Needed for [weekly].
  final MissedWorkout? next;

  /// Weekly routine: only today and the workout's own day change.
  final bool weekly;

  Future<void> _pull(BuildContext context, WidgetRef ref) async {
    final s = context.s;
    final next = confirm;
    final coming = confirm ?? this.next;
    if (next != null) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(s.text('Do the next workout today')),
          content: Text(weekly ? s.pullDayHint(next) : s.pullNextHint(next)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(s.text('Cancel')),
            ),
            TextButton(
              key: const Key('pull-next-confirm'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(s.text('Skip to next workout')),
            ),
          ],
        ),
      );
      if (ok != true || !context.mounted) {
        return;
      }
    }
    final messenger = ScaffoldMessenger.of(context);
    final undo = s.text('Undo');
    final done = s.text('Next workout moved to today.');
    if (weekly && coming != null) {
      await adjustDays(
        ref,
        messenger,
        message: done,
        undoLabel: undo,
        action: (repository) => repository.pullDay(
          routineId: routineId,
          from: coming.date,
          to: day,
          replace: confirm != null,
        ),
      );
      return;
    }
    final picks = await ref.mutate(
      (repository) =>
          repository.pullNextWorkout(routineId: routineId, now: day),
    );
    messenger.showSnackBar(
      SnackBar(
        content: Text(done),
        persist: false,
        action: SnackBarAction(
          label: undo,
          onPressed: () => ref.mutate(
            (repository) => repository.undoPullNextWorkout(
              routineId: routineId,
              now: day,
              picks: picks,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coming = next;
    return TextButton.icon(
      onPressed: () => _pull(context, ref),
      icon: const Icon(Icons.fast_forward_outlined),
      label: Text(
        weekly && coming != null && confirm == null
            ? context.s.doTodayFrom(coming.date)
            : context.s.text('Skip to next workout'),
      ),
    );
  }
}

/// The workout days coming up, to bring one of them to today.
class _WorkoutDaySheet extends ConsumerWidget {
  const _WorkoutDaySheet({required this.routineId, required this.from});

  final int routineId;
  final DateTime from;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final days =
        ref
            .watch(
              plannedWorkoutsProvider((
                routineId: routineId,
                iso: formatIsoDate(from),
              )),
            )
            .value ??
        const <MissedWorkout>[];
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              s.text('Which workout today?'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          for (final day in days)
            ListTile(
              key: Key('workout-day-${formatIsoDate(day.date)}'),
              title: Text(s.workoutName(day.workoutName ?? '')),
              subtitle: Text(s.text('Its day becomes rest.')),
              trailing: Text(s.shortDay(day.date)),
              onTap: () => Navigator.pop(context, day),
            ),
        ],
      ),
    );
  }
}

/// Picks a free day from [from] on, to move a workout to. Null when
/// cancelled.
Future<DateTime?> pickFreeDay(
  BuildContext context, {
  required int routineId,
  required DateTime from,
}) {
  return showAppBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _FreeDaySheet(routineId: routineId, from: from),
  );
}

class _FreeDaySheet extends ConsumerWidget {
  const _FreeDaySheet({required this.routineId, required this.from});

  final int routineId;
  final DateTime from;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final free =
        ref
            .watch(
              freeDaysProvider((
                routineId: routineId,
                iso: formatIsoDate(from),
              )),
            )
            .value ??
        const <DateTime>[];
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.text('Move to another day'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (free.isEmpty)
              Text(s.text('No free days in the next two weeks.'))
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final day in free)
                    ActionChip(
                      key: Key('free-day-${formatIsoDate(day)}'),
                      label: Text(s.shortDay(day)),
                      onPressed: () => Navigator.pop(context, day),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
