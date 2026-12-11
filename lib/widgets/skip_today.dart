import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/routine_kind.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/bottom_sheet.dart';
import 'package:gym_app/widgets/database_view.dart';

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
  });

  final int routineId;
  final DateTime day;

  /// Next planned workout, offered instead of today's.
  final MissedWorkout? next;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 4,
      children: [
        _CantTrainButton(routineId: routineId, day: day),
        if (next != null)
          SkipToNextWorkoutButton(
            key: const Key('pull-next-instead'),
            routineId: routineId,
            day: day,
            confirm: next,
          ),
      ],
    );
  }
}

/// Opens the choice to postpone or skip today's workout.
class _CantTrainButton extends StatelessWidget {
  const _CantTrainButton({required this.routineId, required this.day});

  final int routineId;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      key: const Key('cant-train-today'),
      onPressed: () => showAppBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (context) => _CantTrainSheet(routineId: routineId, day: day),
      ),
      icon: const Icon(Icons.event_repeat_outlined),
      label: Text(context.s.text("Can't train today")),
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
  });

  final int routineId;
  final DateTime day;
  final MissedWorkout next;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkipToNextWorkoutButton(
          key: const Key('pull-next-workout'),
          routineId: routineId,
          day: day,
        ),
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
          );
        } else if (today is TodayRest && data.nextWorkout != null) {
          child = PullNextWorkoutButton(
            routineId: routineId,
            day: data.day,
            next: data.nextWorkout!,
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
  });

  final int routineId;
  final DateTime day;
  final MissedWorkout? confirm;

  Future<void> _pull(BuildContext context, WidgetRef ref) async {
    final s = context.s;
    final next = confirm;
    if (next != null) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(s.text('Do the next workout today')),
          content: Text(s.pullNextHint(next)),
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
    await ref.mutate(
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
            (repository) =>
                repository.undoPullNextWorkout(routineId: routineId, now: day),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextButton.icon(
      onPressed: () => _pull(context, ref),
      icon: const Icon(Icons.fast_forward_outlined),
      label: Text(context.s.text('Skip to next workout')),
    );
  }
}
