import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/database_view.dart';
import 'package:gym_app/widgets/move_day.dart';
import 'package:gym_app/widgets/prescription_lines.dart';
import 'package:gym_app/widgets/session_actions.dart';
import 'package:gym_app/widgets/swap_workout.dart';
import 'package:gym_app/widgets/ui.dart';
import 'package:gym_app/widgets/workout_pick.dart';

class DayScreen extends ConsumerWidget {
  const DayScreen({super.key, required this.routineId, required this.iso});

  final int routineId;
  final String iso;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(dayProvider((routineId: routineId, iso: iso)));
    return DatabaseView(
      value: day,
      builder: (context, today) {
        final date = parseIsoDate(iso);
        final clock = dateOnly(ref.watch(clockProvider)());
        final isToday = dateOnly(date) == clock;
        final isPast = dateOnly(date).isBefore(clock);
        final theme = Theme.of(context);
        final s = context.s;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text(
              s.longDate(date),
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            ..._body(context, today, isToday, isPast),
          ],
        );
      },
    );
  }

  List<Widget> _body(
    BuildContext context,
    TodayView today,
    bool isToday,
    bool isPast,
  ) {
    final theme = Theme.of(context);
    final s = context.s;
    return switch (today) {
      TodayNone() ||
      TodayNoSession() => [Text(s.text('This plan has no session today.'))],
      TodayRest() => [
        HeroCard(
          child: Row(
            children: [
              const Icon(Icons.bedtime_outlined, size: 28),
              const SizedBox(width: 14),
              Text(s.text('Rest'), style: theme.textTheme.headlineSmall),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: SwapWorkoutButton(
            routineId: routineId,
            day: parseIsoDate(iso),
          ),
        ),
      ],
      TodayNeedsWorkout() => [Text(s.text('Choose a workout.'))],
      TodayWorkout() => [
        Text(
          s.workoutName(today.workoutName),
          style: theme.textTheme.headlineSmall,
        ),
        Wrap(
          children: [
            SwapWorkoutButton(routineId: routineId, day: parseIsoDate(iso)),
            if (!today.logged)
              MoveDayButton(routineId: routineId, day: parseIsoDate(iso)),
          ],
        ),
        if ((isToday || isPast) &&
            today.choices.length > 1 &&
            !today.logged) ...[
          const SizedBox(height: 12),
          WorkoutPick(
            routineId: routineId,
            day: parseIsoDate(iso),
            workouts: today.choices,
            selectedId: today.workoutId,
          ),
        ],
        const SizedBox(height: 16),
        for (final exercise in today.exercises) ...[
          ExerciseCard(
            kind: exercise.exercise.kind,
            title: s.exerciseName(exercise.exercise),
            subtitle: PrescriptionLines(exercise: exercise),
          ),
          const SizedBox(height: 10),
        ],
        if (isToday) ...[
          const SizedBox(height: 14),
          SessionActions(
            logged: today.logged,
            autopilot: today.hasStrength,
            onLog: () => context.push('/routines/$routineId/log'),
            onAutopilot: () => context.push('/routines/$routineId/autopilot'),
          ),
        ],
        if (isPast) ...[
          const SizedBox(height: 14),
          PastDayLogButton(
            routineId: routineId,
            day: parseIsoDate(iso),
            logged: today.logged,
            train: today.hasStrength,
          ),
        ],
      ],
    };
  }
}
