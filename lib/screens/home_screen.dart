import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/autopilot/autopilot_controller.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/progression.dart';
import 'package:gym_app/domain/routine_kind.dart';
import 'package:gym_app/domain/schedule.dart';
import 'package:gym_app/domain/skipped.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/screens/routines_screen.dart';
import 'package:gym_app/domain/session_score.dart';
import 'package:gym_app/l10n/home_strings.dart';
import 'package:gym_app/widgets/database_view.dart';
import 'package:gym_app/widgets/home_live.dart';
import 'package:gym_app/widgets/home_results.dart';
import 'package:gym_app/widgets/home_summary.dart';
import 'package:gym_app/widgets/move_day.dart';
import 'package:gym_app/widgets/prescription_lines.dart';
import 'package:gym_app/widgets/session_actions.dart';
import 'package:gym_app/widgets/skip_today.dart';
import 'package:gym_app/widgets/upcoming_workouts.dart';
import 'package:gym_app/widgets/ui.dart';
import 'package:gym_app/widgets/workout_pick.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  /// Day picked in the week strip. Null shows today.
  DateTime? _selected;

  @override
  Widget build(BuildContext context) {
    final home = ref.watch(homeProvider);
    return DatabaseView(
      value: home,
      builder: (context, data) {
        final s = context.s;
        if (data.routineName == null) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              _Message(s.text('No current routine.')),
              const SizedBox(height: 16),
              const NewRoutineButton(),
            ],
          );
        }
        final today = data.today;
        final week = _week(ref, data);
        final live = data.routineId == null
            ? null
            : liveSessionFor(
                ref.watch(autopilotProvider),
                data.routineId!,
                data.day,
              );
        final picked = _selected;
        final other = picked != null && picked != data.day ? picked : null;
        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: PageHeading(
                          eyebrow: s.longDate(data.day),
                          title: data.routineName!,
                        ),
                      ),
                      if (data.routineId != null)
                        IconButton(
                          key: const Key('home-calendar'),
                          tooltip: s.text('Open calendar'),
                          onPressed: () => context.push(
                            '/routines/${data.routineId}?tab=1&view=calendar',
                          ),
                          icon: const Icon(Icons.calendar_month_outlined),
                        ),
                    ],
                  ),
                  if (data.routineId != null && data.missed.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    MissedWorkoutsCard(
                      routineId: data.routineId!,
                      day: data.day,
                      missed: data.missed,
                      weekly: data.kind != RoutineKind.dynamicDay,
                    ),
                  ],
                  if (data.routineId != null) ...[
                    const SizedBox(height: 20),
                    WeekStrip(
                      routineId: data.routineId!,
                      selected: _selected,
                      onSelect: (day) => setState(
                        () => _selected = day == data.day ? null : day,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  if (other != null && data.routineId != null)
                    _OtherDay(
                      routineId: data.routineId!,
                      day: other,
                      onBack: () => setState(() => _selected = null),
                    )
                  else
                    ..._today(context, data, week, live),
                ],
              ),
            ),
            if (other != null)
              const SizedBox.shrink()
            else if (today is TodayWorkout && data.skippedToday)
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: SkippedTodayBar(
                    routineId: data.routineId!,
                    day: data.day,
                  ),
                ),
              )
            else if (today is TodayWorkout)
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: SessionActions(
                    logged: today.logged,
                    autopilot: today.hasStrength,
                    onLog: () => context.push('/log'),
                    onAutopilot: () => context.push('/autopilot'),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  int? _week(WidgetRef ref, HomeData data) {
    final id = data.routineId;
    if (id == null) {
      return null;
    }
    final anchor = ref.watch(routineDetailsProvider(id)).value?.anchorMonday;
    return anchor == null ? null : templateWeekOf(anchor, data.day);
  }

  List<Widget> _today(
    BuildContext context,
    HomeData data,
    int? week,
    AutopilotSession? live,
  ) {
    final today = data.today;
    final theme = Theme.of(context);
    final s = context.s;
    return switch (today) {
      TodayNone() => [_Message(s.text('No current routine.'))],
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
        if (data.nextWorkout != null && data.routineId != null) ...[
          const SizedBox(height: 8),
          PullNextWorkoutButton(
            routineId: data.routineId!,
            day: data.day,
            next: data.nextWorkout!,
            weekly: data.kind != RoutineKind.dynamicDay,
          ),
        ],
        if (data.routineId != null) ...[
          const SizedBox(height: 16),
          WeekSummaryCard(routineId: data.routineId!),
          const SizedBox(height: 12),
          LastSessionCard(routineId: data.routineId!, day: data.day),
        ],
      ],
      TodayNoSession() => [_Message(s.text('This plan has no session today.'))],
      TodayNeedsWorkout() => [
        HeroCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.text('Choose a workout for today.'),
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.push('/routines/${data.routineId}'),
                child: Text(
                  data.kind == RoutineKind.dynamicDay
                      ? s.text('Open routine')
                      : data.kind == RoutineKind.customPattern
                      ? s.text('Edit pattern')
                      : s.text('Edit week'),
                ),
              ),
            ],
          ),
        ),
      ],
      TodayWorkout() when live != null => [LiveSessionView(session: live)],
      TodayWorkout() => [
        _TodayCard(data: data, today: today, week: week),
        if (!today.logged &&
            !data.skippedToday &&
            data.kind != RoutineKind.dynamicDay &&
            data.routineId != null)
          Align(
            alignment: Alignment.centerLeft,
            child: CantTrainTodayButton(
              routineId: data.routineId!,
              day: data.day,
              next: data.nextWorkout,
              weekly: data.kind != RoutineKind.dynamicDay,
            ),
          ),
        if (!today.logged &&
            data.kind == RoutineKind.dynamicDay &&
            data.routineId != null)
          Align(
            alignment: Alignment.centerLeft,
            child: DynamicTodayOptions(
              routineId: data.routineId!,
              day: data.day,
              workoutName: today.workoutName,
            ),
          ),
        const SizedBox(height: 16),
        if (today.logged && data.routineId != null) ...[
          LoggedSessionView(routineId: data.routineId!, day: data.day),
          const SizedBox(height: 8),
        ],
        for (final exercise in today.exercises)
          if (!today.logged ||
              exercise.exercise.kind != ExerciseKind.strength) ...[
            ExerciseCard(
              kind: exercise.exercise.kind,
              title: s.exerciseName(exercise.exercise),
              subtitle: today.logged
                  ? PrescriptionLines(exercise: exercise)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PrescriptionLines(exercise: exercise),
                        PreviousSetsLine(exercise: exercise, day: data.day),
                      ],
                    ),
              trailing: _ProgressPill(exercise: exercise),
            ),
            const SizedBox(height: 10),
          ],
        if (!today.logged && data.routineId != null)
          LastSessionCard(routineId: data.routineId!, day: data.day),
      ],
    };
  }
}

/// What the plan holds on a day of this week other than today.
class _OtherDay extends ConsumerWidget {
  const _OtherDay({
    required this.routineId,
    required this.day,
    required this.onBack,
  });

  final int routineId;
  final DateTime day;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(
      dayProvider((routineId: routineId, iso: formatIsoDate(day))),
    );
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return DatabaseView(
      value: view,
      builder: (context, today) {
        final label = s.longDate(day);
        final isPast = dateOnly(day)
            .isBefore(dateOnly(ref.watch(clockProvider)()));
        return Column(
          key: const Key('other-day'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...switch (today) {
              TodayNone() || TodayNoSession() => [
                _Message(s.text('This plan has no session today.')),
              ],
              TodayRest() => [
                HeroCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: theme.textTheme.labelLarge),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.bedtime_outlined, size: 28),
                          const SizedBox(width: 14),
                          Text(
                            s.text('Rest'),
                            style: theme.textTheme.headlineSmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              TodayNeedsWorkout() => [
                _Message(s.text('Choose the workout on that day.')),
              ],
              TodayWorkout() => [
                HeroCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              label,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: scheme.onPrimaryContainer.withValues(
                                  alpha: 0.8,
                                ),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              s.workoutName(today.workoutName),
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(height: 12),
                            InfoPill(
                              s.exerciseCount(today.exercises.length),
                              tone: PillTone.onHero,
                            ),
                          ],
                        ),
                      ),
                      if (today.logged)
                        InfoPill(s.text('Logged'), tone: PillTone.primary),
                    ],
                  ),
                ),
                if (isPast) ...[
                  const SizedBox(height: 12),
                  PastDayLogButton(
                    routineId: routineId,
                    day: day,
                    logged: today.logged,
                    train: today.hasStrength,
                  ),
                ],
                if (!today.logged)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: MoveDayButton(routineId: routineId, day: day),
                  ),
                const SizedBox(height: 16),
                for (final exercise in today.exercises) ...[
                  ExerciseCard(
                    kind: exercise.exercise.kind,
                    title: s.exerciseName(exercise.exercise),
                    subtitle: PrescriptionLines(exercise: exercise),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            },
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const Key('back-to-today'),
                onPressed: onBack,
                icon: const Icon(Icons.today_outlined, size: 18),
                label: Text(s.text('Back to today')),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Asks how to handle planned workouts that passed without a session.
class MissedWorkoutsCard extends ConsumerStatefulWidget {
  const MissedWorkoutsCard({
    super.key,
    required this.routineId,
    required this.day,
    required this.missed,
    this.weekly = false,
  });

  final int routineId;
  final DateTime day;
  final List<MissedWorkout> missed;

  /// A weekly routine also offers moving the first missed workout to a free
  /// day, leaving the rest of the plan as it is.
  final bool weekly;

  @override
  ConsumerState<MissedWorkoutsCard> createState() => _MissedWorkoutsCardState();
}

class _MissedWorkoutsCardState extends ConsumerState<MissedWorkoutsCard> {
  int? _days;

  /// Days that put the first missed workout on today.
  int get _needed => shiftDaysFor([
    for (final workout in widget.missed) workout.date,
  ], widget.day);

  Future<void> _move() async {
    final s = context.s;
    final messenger = ScaffoldMessenger.of(context);
    final from = widget.missed.first.date;
    final to = await pickFreeDay(
      context,
      routineId: widget.routineId,
      from: widget.day,
    );
    if (to == null || !mounted) {
      return;
    }
    await adjustDays(
      ref,
      messenger,
      message: s.movedTo(to),
      undoLabel: s.text('Undo'),
      action: (repository) => repository.moveWorkoutTo(
        routineId: widget.routineId,
        from: from,
        to: to,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final missed = widget.missed;
    final needed = _needed;
    final days = (_days ?? needed) < needed ? needed : (_days ?? needed);
    Future<void> answer(SkippedChoice choice) {
      return ref.mutate(
        (repository) => repository.answerMissedWorkouts(
          routineId: widget.routineId,
          now: widget.day,
          choice: choice,
          days: days,
        ),
      );
    }

    return Card(
      key: const Key('missed-workouts'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.event_busy_outlined),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    s.missedCount(missed.length),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final workout in missed)
                  ActionChip(
                    key: Key('missed-${formatIsoDate(workout.date)}'),
                    avatar: const Icon(Icons.add, size: 18),
                    tooltip: s.text('Log session'),
                    onPressed: () =>
                        pushDayLog(context, widget.routineId, workout.date),
                    label: Text(
                      workout.workoutName == null
                          ? s.shortDay(workout.date)
                          : '${s.shortDay(workout.date)} · '
                                '${s.workoutName(workout.workoutName!)}',
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              s.text('Did you train that day? Tap it to log it.'),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Text(
              s.text(
                'Shift moves the rest of the plan forward so today picks up '
                'the first missed workout. Skip keeps the calendar as it is. '
                'Weights follow your last logged session either way.',
              ),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            DayStepper(
              days: days,
              min: needed,
              max: needed + 30,
              onChanged: (value) => setState(() => _days = value),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  onPressed: () => answer(SkippedChoice.shift),
                  child: Text(s.text('Shift the plan')),
                ),
                OutlinedButton(
                  onPressed: () => answer(SkippedChoice.skip),
                  child: Text(s.text('Skip them')),
                ),
                if (widget.weekly)
                  OutlinedButton(
                    key: const Key('missed-move'),
                    onPressed: _move,
                    child: Text(s.text('Move to another day')),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.data,
    required this.today,
    required this.week,
  });

  final HomeData data;
  final TodayWorkout today;
  final int? week;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sets = today.exercises
        .where((exercise) => exercise.exercise.kind == ExerciseKind.strength)
        .fold<int>(0, (total, exercise) => total + exercise.sets);
    final up = goingUpCount(today.exercises);
    final minutes = estimateMinutes(today.exercises);
    final label = week == null
        ? s.text('Today')
        : '${s.text('Today')} · ${s.weekNumber(week!)}';
    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s.workoutName(today.workoutName),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              if (today.logged)
                InfoPill(s.text('Logged'), tone: PillTone.primary)
              else if (data.skippedToday)
                InfoPill(s.text('Skipped')),
            ],
          ),
          if (today.choices.length > 1 &&
              !today.logged &&
              data.routineId != null) ...[
            const SizedBox(height: 12),
            WorkoutPick(
              routineId: data.routineId!,
              day: data.day,
              workouts: today.choices,
              selectedId: today.workoutId,
            ),
          ],
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              InfoPill(
                s.exerciseCount(today.exercises.length),
                tone: PillTone.onHero,
              ),
              if (sets > 0) InfoPill(s.setCount(sets), tone: PillTone.onHero),
              if (!today.logged && up > 0)
                InfoPill(s.goingUp(up), tone: PillTone.onHero),
              if (!today.logged && minutes > 0)
                InfoPill(s.aboutMinutes(minutes), tone: PillTone.onHero),
            ],
          ),
        ],
      ),
    );
  }
}

/// How today's weight compares with the previous session of the lift.
class _ProgressPill extends StatelessWidget {
  const _ProgressPill({required this.exercise});

  final PrescribedExercise exercise;

  @override
  Widget build(BuildContext context) {
    final now = exercise.weightKg;
    final before = exercise.previousKg;
    if (now == null || before == null) {
      return const SizedBox.shrink();
    }
    final change = roundKg(now - before);
    if (change == 0) {
      return InfoPill(context.s.text('Same'));
    }
    if (change > 0) {
      return InfoPill(
        '+${context.s.weightWithUnit(change)}',
        tone: PillTone.positive,
      );
    }
    return InfoPill('−${context.s.weightWithUnit(-change)}');
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(padding: const EdgeInsets.all(20), child: Text(text)),
    );
  }
}
