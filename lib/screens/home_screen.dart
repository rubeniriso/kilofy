import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/autopilot/autopilot_controller.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/routine_kind.dart';
import 'package:gym_app/domain/schedule.dart';
import 'package:gym_app/domain/skipped.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/screens/session_summary_screen.dart';
import 'package:gym_app/domain/session_score.dart';
import 'package:gym_app/l10n/home_strings.dart';
import 'package:gym_app/l10n/start_strings.dart';
import 'package:gym_app/widgets/database_view.dart';
import 'package:gym_app/widgets/home_empty.dart';
import 'package:gym_app/widgets/home_live.dart';
import 'package:gym_app/widgets/home_results.dart';
import 'package:gym_app/widgets/home_summary.dart';
import 'package:gym_app/widgets/home_tips.dart';
import 'package:gym_app/widgets/home_today.dart';
import 'package:gym_app/widgets/move_day.dart';
import 'package:gym_app/widgets/prescription_lines.dart';
import 'package:gym_app/widgets/routine_guide.dart';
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

  final _scroll = ScrollController();
  final _trainTip = GlobalKey();
  final _weekTip = GlobalKey();
  final _shortcutsTip = GlobalKey();
  var _tipsOpen = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Opens the first tips when the first routine has something to show.
  void _offerTips(HomeData data) {
    final tips = ref.read(homeTipsProvider);
    // A routine without workouts yet has nothing to point at.
    final ready = data.today is TodayWorkout || data.nextWorkout != null;
    if (_tipsOpen || !tips.pending || !ready) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Home also rebuilds under the screens opened over it.
      if (!mounted ||
          _tipsOpen ||
          !(ModalRoute.of(context)?.isCurrent ?? false)) {
        return;
      }
      _tipsOpen = true;
      await showHomeTips(
        context,
        targets: [_trainTip, _weekTip, _shortcutsTip],
        scroll: _scroll,
      );
      tips.finish();
      if (mounted && _scroll.hasClients) {
        await _scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final home = ref.watch(homeProvider);
    return DatabaseView(
      value: home,
      builder: (context, data) {
        final s = context.s;
        if (data.routineName == null) {
          return const HomeEmpty();
        }
        _offerTips(data);
        // A routine made from scratch that can't be followed yet.
        final setup = data.routineId == null || data.nextWorkout != null
            ? null
            : ref.watch(routineSetupProvider(data.routineId!)).value;
        if (setup != null && !setup.finished && data.today is! TodayWorkout) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              PageHeading(eyebrow: data.routineName, title: s.finishRoutine()),
              const SizedBox(height: 16),
              RoutineGuide(routineId: data.routineId!),
            ],
          );
        }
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
        return ListView(
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: PageHeading(
                    eyebrow: s.longDate(data.day),
                    title: _title(s, data, live),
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
            if (data.routineId != null) ...[
              const SizedBox(height: 16),
              HomeWeek(
                key: _weekTip,
                routineId: data.routineId!,
                routineName: week == null
                    ? data.routineName!
                    : '${data.routineName!} · ${s.weekNumber(week)}',
                selected: _selected,
                missed: data.missed,
                fixedDays: data.kind != RoutineKind.dynamicDay,
                onSelect: (day) =>
                    setState(() => _selected = day == data.day ? null : day),
              ),
            ],
            if (data.routineId != null &&
                data.missed.isNotEmpty &&
                other == null) ...[
              const SizedBox(height: 16),
              MissedWorkoutsCard(
                routineId: data.routineId!,
                day: data.day,
                missed: data.missed,
                weekly: data.kind != RoutineKind.dynamicDay,
              ),
            ],
            const SizedBox(height: 16),
            if (other != null && data.routineId != null)
              _OtherDay(
                routineId: data.routineId!,
                day: other,
                onBack: () => setState(() => _selected = null),
              )
            else
              ..._today(context, data, live),
          ],
        );
      },
    );
  }

  /// What today holds, as the title of the screen.
  String _title(AppStrings s, HomeData data, AutopilotSession? live) {
    final today = data.today;
    if (live != null) {
      return s.workoutRunning(s.workoutName(live.form.workoutName));
    }
    return switch (today) {
      TodayWorkout() when today.logged => s.workoutDone(
        s.workoutName(today.workoutName),
      ),
      TodayWorkout() when data.skippedToday => s.workoutName(today.workoutName),
      TodayWorkout() => s.todayIs(s.workoutName(today.workoutName)),
      TodayRest() => s.restToday(),
      _ => s.text('Today'),
    };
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
    AutopilotSession? live,
  ) {
    final today = data.today;
    final theme = Theme.of(context);
    final s = context.s;
    return switch (today) {
      TodayNone() => [_Message(s.text('No current routine.'))],
      TodayRest() => [
        if (data.nextWorkout != null && data.routineId != null)
          RestDayHero(
            routineId: data.routineId!,
            day: data.day,
            next: data.nextWorkout!,
            action: PullNextWorkoutButton(
              routineId: data.routineId!,
              day: data.day,
              next: data.nextWorkout!,
              weekly: data.kind != RoutineKind.dynamicDay,
              showNext: false,
            ),
          )
        else
          HeroCard(
            child: Row(
              children: [
                const Icon(Icons.bedtime_outlined, size: 28),
                const SizedBox(width: 14),
                Text(s.text('Rest'), style: theme.textTheme.headlineSmall),
              ],
            ),
          ),
        if (data.routineId != null) ...[
          const SizedBox(height: 12),
          WeekSummaryCard(routineId: data.routineId!),
          const SizedBox(height: 12),
          LastSessionCard(routineId: data.routineId!, day: data.day),
          const SizedBox(height: 12),
          HomeShortcuts(key: _shortcutsTip, routineId: data.routineId!),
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
      TodayWorkout() when live != null => [
        LiveSessionView(session: live, onLog: () => context.push('/log')),
        const SizedBox(height: 12),
        if (data.routineId != null)
          HomeShortcuts(key: _shortcutsTip, routineId: data.routineId!),
      ],
      TodayWorkout() => [
        _TodayCard(data: data, today: today, trainTip: _trainTip),
        if (data.routineId != null) ...[
          if (data.nextWorkout case final next?) ...[
            const SizedBox(height: 12),
            NextWorkoutCard(
              routineId: data.routineId!,
              day: data.day,
              next: next,
              below:
                  today.logged ||
                      data.skippedToday ||
                      data.kind == RoutineKind.dynamicDay
                  ? null
                  : SkipToNextWorkoutButton(
                      key: const Key('pull-next-instead'),
                      routineId: data.routineId!,
                      day: data.day,
                      confirm: next,
                      weekly: true,
                    ),
            ),
          ],
          const SizedBox(height: 12),
          HomeShortcuts(key: _shortcutsTip, routineId: data.routineId!),
          if (!today.logged) ...[
            const SizedBox(height: 12),
            LastSessionCard(routineId: data.routineId!, day: data.day),
          ],
        ],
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
  var _more = false;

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
    Future<void> answer(SkippedChoice choice, int days) {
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
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.notLogged(missed, widget.day),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 2),
            Text(s.missedHint(), style: theme.textTheme.bodySmall),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    key: const Key('missed-today'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    onPressed: () => answer(SkippedChoice.shift, needed),
                    child: Text(s.doItToday()),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    key: const Key('missed-skip'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    onPressed: () => answer(SkippedChoice.skip, needed),
                    child: Text(s.skipIt(missed.length)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              s.text('Did you train that day? Tap it to log it.'),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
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
                TextButton.icon(
                  key: const Key('missed-more'),
                  onPressed: () => setState(() => _more = !_more),
                  icon: Icon(_more ? Icons.expand_less : Icons.expand_more),
                  label: Text(_more ? s.fewerOptions() : s.moreOptions()),
                ),
              ],
            ),
            if (_more) ...[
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
                  FilledButton.tonal(
                    key: const Key('missed-shift'),
                    onPressed: () => answer(SkippedChoice.shift, days),
                    child: Text(s.text('Shift the plan')),
                  ),
                  if (widget.weekly)
                    OutlinedButton(
                      key: const Key('missed-move'),
                      onPressed: _move,
                      child: Text(s.text('Move to another day')),
                    ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

/// Today's workout in one card: how long it takes, its exercises and the
/// buttons to do it. Once logged, its figures and results.
class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.data,
    required this.today,
    required this.trainTip,
  });

  final HomeData data;
  final TodayWorkout today;

  /// Marks the Train button for the first tip.
  final GlobalKey trainTip;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final routineId = data.routineId;
    final cardio = [
      for (final exercise in today.exercises)
        if (exercise.exercise.kind != ExerciseKind.strength) exercise,
    ];
    return HeroCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (today.logged) ...[
            if (routineId != null)
              LoggedSessionView(routineId: routineId, day: data.day),
            if (cardio.isNotEmpty) ...[
              const SizedBox(height: 12),
              HomeExerciseList(exercises: cardio, day: data.day),
            ],
          ] else ...[
            _header(context),
            if (today.choices.length > 1 && routineId != null) ...[
              const SizedBox(height: 12),
              WorkoutPick(
                routineId: routineId,
                day: data.day,
                workouts: today.choices,
                selectedId: today.workoutId,
              ),
            ],
            if (today.exercises.isNotEmpty) ...[
              const SizedBox(height: 12),
              HomeExerciseList(exercises: today.exercises, day: data.day),
            ],
          ],
          const SizedBox(height: 12),
          if (data.skippedToday && !today.logged && routineId != null)
            SkippedTodayBar(routineId: routineId, day: data.day)
          else if (today.logged)
            _LinkRow(
              children: [
                if (routineId != null)
                  _HeroLink(
                    key: const Key('home-summary'),
                    label: s.seeSummary(),
                    onPressed: () =>
                        context.push(summaryPath(routineId, data.day)),
                  ),
                _HeroLink(
                  label: s.text('Edit log'),
                  onPressed: () => context.push('/log'),
                ),
                if (today.hasStrength)
                  _HeroLink(
                    label: s.text('Train'),
                    onPressed: () => context.push('/autopilot'),
                  ),
              ],
            )
          else ...[
            // Cardio alone has nothing for Train to run.
            if (today.hasStrength)
              KeyedSubtree(
                key: trainTip,
                child: FilledButton.icon(
                  key: const Key('home-train'),
                  onPressed: () => context.push('/autopilot'),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(s.text('Train')),
                ),
              )
            else
              FilledButton.icon(
                onPressed: () => context.push('/log'),
                icon: const Icon(Icons.add),
                label: Text(s.logByHand()),
              ),
            const SizedBox(height: 4),
            _LinkRow(
              children: [
                if (today.hasStrength)
                  _HeroLink(
                    label: s.logByHand(),
                    onPressed: () => context.push('/log'),
                  ),
                if (routineId != null && data.kind != RoutineKind.dynamicDay)
                  CantTrainButton(
                    routineId: routineId,
                    day: data.day,
                    weekly: true,
                    compact: true,
                  ),
              ],
            ),
            if (routineId != null && data.kind == RoutineKind.dynamicDay)
              DynamicTodayOptions(
                routineId: routineId,
                day: data.day,
                workoutName: today.workoutName,
              ),
          ],
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final color = theme.colorScheme.onPrimaryContainer;
    final minutes = estimateMinutes(today.exercises);
    final sets = today.exercises
        .where((exercise) => exercise.exercise.kind == ExerciseKind.strength)
        .fold<int>(0, (total, exercise) => total + exercise.sets);
    final up = goingUpCount(today.exercises);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (minutes > 0)
                Text(
                  s.aboutMinutes(minutes),
                  style: theme.textTheme.titleLarge?.copyWith(color: color),
                ),
              Text(
                [
                  s.exerciseCount(today.exercises.length),
                  if (sets > 0) s.setCount(sets),
                ].join(' · '),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        if (data.skippedToday)
          InfoPill(s.text('Skipped'))
        else if (up > 0)
          InfoPill(s.goingUp(up), tone: PillTone.positive),
      ],
    );
  }
}

/// Secondary actions under the hero, sharing the width.
class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [for (final child in children) Expanded(child: child)],
    );
  }
}

class _HeroLink extends StatelessWidget {
  const _HeroLink({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: heroLinkStyle(context),
      onPressed: onPressed,
      child: Text(label, textAlign: TextAlign.center),
    );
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
