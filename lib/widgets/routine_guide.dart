import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/l10n/start_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/bottom_sheet.dart';
import 'package:gym_app/widgets/home_empty.dart';

/// What a routine made from scratch still needs before it can be followed.
class RoutineSetup {
  const RoutineSetup({
    required this.routine,
    required this.hasExercises,
    required this.firstEmpty,
    required this.firstReady,
  });

  final RoutineDetails routine;

  /// Whether some workout has at least one exercise.
  final bool hasExercises;

  /// First workout without exercises, to fill in next.
  final WorkoutSummary? firstEmpty;

  /// First workout with exercises, to put on the week next.
  final WorkoutSummary? firstReady;

  bool get hasWorkout => routine.workouts.isNotEmpty;

  /// Dynamic routines pick the workout each day, so they have no week.
  bool get needsDays => !routine.isDynamic;

  bool get hasDays =>
      routine.isTemplate ||
      routine.days.any((day) => !day.isRest && day.workoutId != null) ||
      routine.pattern.any((day) => !day.isRest);

  bool get finished => hasWorkout && hasExercises && (hasDays || !needsDays);
}

final routineSetupProvider = FutureProvider.family<RoutineSetup, int>((
  ref,
  id,
) async {
  final routine = await ref.watch(routineDetailsProvider(id).future);
  WorkoutSummary? empty;
  WorkoutSummary? ready;
  for (final workout in routine.workouts) {
    final details = await ref.watch(workoutDetailsProvider(workout.id).future);
    if (details.exercises.isEmpty) {
      empty ??= workout;
    } else {
      ready ??= workout;
    }
  }
  return RoutineSetup(
    routine: routine,
    hasExercises: ready != null,
    firstEmpty: empty,
    firstReady: ready,
  );
});

/// The steps left to finish a routine made from scratch, with a button for
/// the next one. Takes no room once the routine can be followed.
class RoutineGuide extends ConsumerWidget {
  const RoutineGuide({super.key, required this.routineId});

  final int routineId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setup = ref.watch(routineSetupProvider(routineId)).value;
    if (setup == null || setup.finished) {
      return const SizedBox.shrink();
    }
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final steps = s.guideSteps(pattern: setup.routine.isPattern);
    final done = [
      setup.hasWorkout,
      setup.hasExercises,
      if (setup.needsDays) setup.hasDays,
    ];
    final next = done.indexOf(false);
    return Container(
      key: const Key('routine-guide'),
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.guideTitle(done.length), style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          for (final (index, isDone) in done.indexed)
            NumberedStep(
              number: index + 1,
              title: steps[index].$1,
              detail: steps[index].$2,
              done: isDone,
            ),
          const SizedBox(height: 8),
          FilledButton(
            key: const Key('routine-guide-next'),
            onPressed: () => _next(context, ref, setup, next),
            child: Text(steps[next].$3, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }

  Future<void> _next(
    BuildContext context,
    WidgetRef ref,
    RoutineSetup setup,
    int step,
  ) async {
    switch (step) {
      case 0:
        final id = await ref.mutate(
          (repository) => repository.createWorkout(
            routineId: routineId,
            name: context.s.defaultWorkoutName(0),
          ),
        );
        if (context.mounted) {
          unawaited(context.push('/routines/$routineId/workouts/$id'));
        }
      case 1:
        unawaited(
          context.push('/routines/$routineId/workouts/${setup.firstEmpty!.id}'),
        );
      default:
        if (setup.routine.isPattern) {
          unawaited(context.push('/routines/$routineId?tab=2'));
        } else {
          await pickWorkoutDays(context, ref, setup.routine, setup.firstReady!);
        }
    }
  }
}

/// Asks which weekdays [workout] is done on and saves them. Returns whether
/// it was put on some day.
Future<bool> pickWorkoutDays(
  BuildContext context,
  WidgetRef ref,
  RoutineDetails routine,
  WorkoutSummary workout,
) async {
  final picked = await showAppBottomSheet<Set<int>>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _DaysSheet(routine: routine, workout: workout),
  );
  if (picked == null || picked.isEmpty || !context.mounted) {
    return false;
  }
  await ref.mutate((repository) async {
    for (final weekday in picked) {
      await repository.setWeekday(
        routineId: routine.id,
        weekday: weekday,
        isRest: false,
        workoutId: workout.id,
      );
    }
  });
  return true;
}

class _DaysSheet extends StatefulWidget {
  const _DaysSheet({required this.routine, required this.workout});

  final RoutineDetails routine;
  final WorkoutSummary workout;

  @override
  State<_DaysSheet> createState() => _DaysSheetState();
}

class _DaysSheetState extends State<_DaysSheet> {
  final _picked = <int>{};

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.whichDays(s.workoutName(widget.workout.name)),
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final day in widget.routine.days)
                  FilterChip(
                    key: Key('guide-day-${day.weekday}'),
                    label: Text(
                      day.workoutName == null
                          ? s.weekday(day.weekday)
                          // Picking it replaces what the day holds now.
                          : '${s.weekday(day.weekday)} · '
                                '${s.workoutName(day.workoutName!)}',
                    ),
                    selected: _picked.contains(day.weekday),
                    onSelected: (selected) => setState(
                      () => selected
                          ? _picked.add(day.weekday)
                          : _picked.remove(day.weekday),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('guide-days-save'),
              onPressed: _picked.isEmpty
                  ? null
                  : () => Navigator.pop(context, _picked),
              child: Text(s.text('Save')),
            ),
          ],
        ),
      ),
    );
  }
}
