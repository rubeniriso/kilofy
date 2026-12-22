import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/progression.dart';
import 'package:gym_app/domain/routine_kind.dart';
import 'package:gym_app/widgets/routine_offset.dart';
import 'package:gym_app/widgets/routine_guide.dart';
import 'package:gym_app/widgets/routine_kind_picker.dart';
import 'package:gym_app/domain/schedule.dart';
import 'package:gym_app/domain/sprint.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/theme.dart';
import 'package:gym_app/screens/progress_screen.dart';
import 'package:gym_app/widgets/activity_calendar.dart';
import 'package:gym_app/screens/stats_tabs.dart';
import 'package:gym_app/widgets/bottom_sheet.dart';
import 'package:gym_app/widgets/database_view.dart';
import 'package:gym_app/widgets/plan_day_card.dart';
import 'package:gym_app/widgets/plan_summary.dart';
import 'package:gym_app/widgets/prescription_lines.dart';
import 'package:gym_app/widgets/session_actions.dart';
import 'package:gym_app/widgets/skip_today.dart';
import 'package:gym_app/widgets/upcoming_workouts.dart';
import 'package:gym_app/widgets/week_adjust.dart';
import 'package:gym_app/widgets/ui.dart';
import 'package:gym_app/widgets/next_adjustments_list.dart';
import 'package:gym_app/widgets/rpe_settings_dialog.dart';
import 'package:gym_app/widgets/volume_settings_dialog.dart';
import 'package:gym_app/widgets/duration_picker.dart';
import 'package:gym_app/widgets/gym_icons.dart';
import 'package:gym_app/widgets/increment_picker.dart';
import 'package:gym_app/widgets/workout_pick.dart';

class RoutineEditorScreen extends ConsumerStatefulWidget {
  const RoutineEditorScreen({
    super.key,
    required this.routineId,
    this.initialTab = 0,
    this.initialCalendar = false,
  });

  final int routineId;

  /// Tab to open first: 0 summary, 1 progress, 2 plan, 3 workouts.
  final int initialTab;

  /// Opens the progress tab on its calendar instead of the charts.
  final bool initialCalendar;

  @override
  ConsumerState<RoutineEditorScreen> createState() =>
      _RoutineEditorScreenState();
}

class _RoutineEditorScreenState extends ConsumerState<RoutineEditorScreen> {
  late var _tab = widget.initialTab;

  /// Progress view: 0 charts, 1 records, 2 volume, 3 calendar.
  late var _progressView = widget.initialCalendar ? 3 : 0;

  @override
  Widget build(BuildContext context) {
    final details = ref.watch(routineDetailsProvider(widget.routineId));
    return DatabaseView(
      value: details,
      builder: (context, routine) {
        final theme = Theme.of(context);
        return SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            routine.name,
                            style: theme.textTheme.headlineSmall,
                          ),
                        ),
                        IconButton(
                          tooltip: context.s.text('Share'),
                          onPressed: () => _export(routine),
                          icon: const Icon(Icons.ios_share),
                        ),
                        IconButton(
                          onPressed: routine.isCurrent
                              ? null
                              : () {
                                  ref.mutate(
                                    (repository) => repository
                                        .setCurrentRoutine(routine.id),
                                  );
                                },
                          style: IconButton.styleFrom(
                            disabledForegroundColor: theme.colorScheme.primary,
                          ),
                          icon: Icon(
                            routine.isCurrent ? Icons.star : Icons.star_border,
                          ),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        TextButton(
                          key: const Key('change-type'),
                          onPressed: () => _changeType(routine),
                          child: Text(context.s.text('Change type')),
                        ),
                        TextButton.icon(
                          key: const Key('change-progression'),
                          onPressed: () => _changeProgression(routine),
                          icon: const Icon(Icons.trending_up, size: 18),
                          label: Text(
                            '${context.s.text('Progression')}: '
                            '${context.s.progressionMode(routine.progressionMode)}',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: switch (_tab) {
                  0 => _SummaryTab(routine: routine),
                  1 => switch (_progressView) {
                    1 => const RecordsTab(),
                    2 => const VolumeTab(),
                    3 => ActivityCalendar(routineId: routine.id),
                    _ => ProgressScreen(routineId: routine.id),
                  },
                  2 => _PlanTab(routine: routine),
                  _ => _WorkoutsTab(routine: routine),
                },
              ),
              if (_tab == 1)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: SegmentedButton<int>(
                    showSelectedIcon: false,
                    style: const ButtonStyle(
                      visualDensity: VisualDensity.compact,
                      padding: WidgetStatePropertyAll(
                        EdgeInsets.symmetric(horizontal: 4),
                      ),
                    ),
                    segments: [
                      for (final (index, label) in const [
                        (0, 'Charts'),
                        (1, 'Records'),
                        (2, 'Volume'),
                        (3, 'Calendar'),
                      ])
                        ButtonSegment(
                          value: index,
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              context.s.text(label),
                              key: Key('progress-view-$index'),
                              maxLines: 1,
                            ),
                          ),
                        ),
                    ],
                    selected: {_progressView},
                    onSelectionChanged: (selection) {
                      setState(() => _progressView = selection.first);
                    },
                  ),
                ),
              NavigationBar(
                selectedIndex: _tab,
                onDestinationSelected: (index) => setState(() => _tab = index),
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.today_outlined),
                    selectedIcon: const Icon(Icons.today),
                    label: context.s.text('Summary'),
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.show_chart_outlined),
                    selectedIcon: const Icon(Icons.show_chart),
                    label: context.s.text('Progress'),
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.calendar_month_outlined),
                    selectedIcon: const Icon(Icons.calendar_month),
                    label: context.s.text('Plan'),
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.fitness_center_outlined),
                    selectedIcon: const Icon(Icons.fitness_center),
                    label: context.s.text('Workouts'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _changeType(RoutineDetails routine) async {
    final picked = await showDialog<RoutineKind>(
      context: context,
      builder: (context) => _ChangeTypeDialog(initial: routine.kind),
    );
    if (picked == null || picked == routine.kind || !mounted) {
      return;
    }
    await ref.mutate(
      (repository) => repository.setRoutineKind(routine.id, picked),
    );
  }

  Future<void> _changeProgression(RoutineDetails routine) async {
    final picked = await showDialog<ProgressionMode>(
      context: context,
      builder: (context) => _ProgressionDialog(
        initial: routine.progressionMode,
        advanced: ref.read(advancedModeProvider).value ?? false,
      ),
    );
    if (picked == null || picked == routine.progressionMode || !mounted) {
      return;
    }
    await ref.mutate(
      (repository) => repository.setProgressionMode(routine.id, picked),
    );
  }

  Future<void> _export(RoutineDetails routine) async {
    final withLogs = await showDialog<bool>(
      context: context,
      builder: (context) {
        final s = context.s;
        return SimpleDialog(
          title: Text(s.text('Export')),
          children: [
            ListTile(
              key: const Key('export-routine-only'),
              leading: const Icon(Icons.description_outlined),
              title: Text(s.text('Routine only')),
              subtitle: Text(s.text('The plan, without your logged workouts.')),
              onTap: () => Navigator.pop(context, false),
            ),
            ListTile(
              key: const Key('export-routine-logs'),
              leading: const Icon(Icons.history),
              title: Text(s.text('Routine and logs')),
              subtitle: Text(
                s.text(
                  'The plan plus every logged workout, skip and adjustment.',
                ),
              ),
              onTap: () => Navigator.pop(context, true),
            ),
          ],
        );
      },
    );
    if (withLogs == null || !mounted) {
      return;
    }
    final repository = await ref.read(repositoryProvider.future);
    final json = await repository.exportRoutine(routine.id, withLogs: withLogs);
    await Clipboard.setData(ClipboardData(text: json));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.s.text(
            withLogs ? 'Routine and logs copied.' : 'Template copied.',
          ),
        ),
      ),
    );
  }
}

class _ChangeTypeDialog extends StatefulWidget {
  const _ChangeTypeDialog({required this.initial});

  final RoutineKind initial;

  @override
  State<_ChangeTypeDialog> createState() => _ChangeTypeDialogState();
}

class _ChangeTypeDialogState extends State<_ChangeTypeDialog> {
  late RoutineKind _kind;

  @override
  void initState() {
    super.initState();
    _kind = widget.initial;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return AlertDialog(
      title: Text(s.text('Change type')),
      content: SingleChildScrollView(
        child: RoutineKindPicker(
          selected: _kind,
          onChanged: (kind) => setState(() => _kind = kind),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.text('Cancel')),
        ),
        TextButton(
          key: const Key('change-type-save'),
          onPressed: () => Navigator.pop(context, _kind),
          child: Text(s.text('Save')),
        ),
      ],
    );
  }
}

String _progressionHint(ProgressionMode mode) {
  return switch (mode) {
    ProgressionMode.none => 'Keeps the last weight. You change it by hand.',
    ProgressionMode.linearWeight => 'Adds the increment after a full session.',
    ProgressionMode.linearVolume =>
      'Adds reps or sets. Weight goes up at the top of the rep range.',
    ProgressionMode.rpe => 'Suggests weight or reps from the RPE you log.',
    ProgressionMode.wave => 'Percentages of a training max in 4-week cycles. The max goes up each cycle.',
  };
}

class _ProgressionDialog extends StatefulWidget {
  const _ProgressionDialog({required this.initial, required this.advanced});

  final ProgressionMode initial;

  /// RPE progression is offered only in advanced mode.
  final bool advanced;

  @override
  State<_ProgressionDialog> createState() => _ProgressionDialogState();
}

class _ProgressionDialogState extends State<_ProgressionDialog> {
  late ProgressionMode _mode;

  @override
  void initState() {
    super.initState();
    _mode = widget.initial;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return AlertDialog(
      title: Text(s.text('Progression')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final mode in ProgressionMode.values)
            if ((mode != ProgressionMode.rpe ||
                    widget.advanced ||
                    widget.initial == ProgressionMode.rpe) &&
                (mode != ProgressionMode.wave ||
                    widget.initial == ProgressionMode.wave))
              ListTile(
                key: Key('progression-${mode.name}'),
                contentPadding: EdgeInsets.zero,
                dense: true,
                visualDensity: VisualDensity.compact,
                leading: Icon(
                  _mode == mode
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                ),
                title: Text(s.progressionMode(mode)),
                subtitle: Text(s.text(_progressionHint(mode))),
                onTap: () => setState(() => _mode = mode),
              ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.text('Cancel')),
        ),
        TextButton(
          key: const Key('progression-save'),
          onPressed: () => Navigator.pop(context, _mode),
          child: Text(s.text('Save')),
        ),
      ],
    );
  }
}

class _SummaryTab extends ConsumerWidget {
  const _SummaryTab({required this.routine});

  final RoutineDetails routine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(routineHomeProvider(routine.id));
    return DatabaseView(
      value: home,
      builder: (context, data) {
        final theme = Theme.of(context);
        final s = context.s;
        final today = data.today;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          children: [
            Text(
              s.longDate(data.day),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            ...switch (today) {
              TodayNone() || TodayNoSession() => [
                Text(s.text('This plan has no session today.')),
              ],
              TodayRest() => [
                Text(s.text('Rest'), style: theme.textTheme.headlineMedium),
                if (data.nextWorkout != null) ...[
                  const SizedBox(height: 8),
                  PullNextWorkoutButton(
                    routineId: routine.id,
                    day: data.day,
                    next: data.nextWorkout!,
                    weekly: routine.kind == RoutineKind.staticWeek,
                  ),
                ],
              ],
              TodayNeedsWorkout() => [
                Text(s.text('Add a workout, then choose it for today.')),
              ],
              TodayWorkout() => [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.workoutName(today.workoutName),
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                    if (data.skippedToday) InfoPill(s.text('Skipped')),
                  ],
                ),
                if (!today.logged && !data.skippedToday && !routine.isDynamic)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: CantTrainTodayButton(
                      routineId: routine.id,
                      day: data.day,
                      next: data.nextWorkout,
                      weekly: routine.kind == RoutineKind.staticWeek,
                    ),
                  ),
                if (today.choices.length > 1 && !today.logged) ...[
                  const SizedBox(height: 12),
                  WorkoutPick(
                    routineId: routine.id,
                    day: data.day,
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
                const SizedBox(height: 14),
                if (data.skippedToday)
                  SkippedTodayBar(routineId: routine.id, day: data.day)
                else
                  SessionActions(
                    logged: today.logged,
                    autopilot: today.hasStrength,
                    onLog: () => context.push('/routines/${routine.id}/log'),
                    onAutopilot: () =>
                        context.push('/routines/${routine.id}/autopilot'),
                  ),
              ],
            },
          ],
        );
      },
    );
  }
}

class _PlanTab extends ConsumerWidget {
  const _PlanTab({required this.routine});

  final RoutineDetails routine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (routine.isDynamic) {
      return _DynamicPlan(routine: routine);
    }
    if (routine.isPattern) {
      return _PatternPlan(routine: routine);
    }
    final plan = ref.watch(planDaysProvider(routine.id));
    final thisWeek = ref.watch(_planThisWeekProvider);
    final s = context.s;
    return DatabaseView(
      value: plan,
      builder: (context, days) {
        return ListView(
          key: const Key('plan-list'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          children: [
            TodayOptions(routineId: routine.id),
            RoutineOffsetButton(routineId: routine.id),
            SegmentedButton<bool>(
              key: const Key('plan-view'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: true,
                  label: Text(
                    s.text('This week'),
                    key: const Key('plan-view-week'),
                  ),
                ),
                ButtonSegment(
                  value: false,
                  label: Text(
                    s.text('All weeks'),
                    key: const Key('plan-view-all'),
                  ),
                ),
              ],
              selected: {thisWeek},
              onSelectionChanged: (value) =>
                  ref.read(_planThisWeekProvider.notifier).set(value.first),
            ),
            const SizedBox(height: 16),
            if (thisWeek)
              WeekAdjustView(
                routineId: routine.id,
                weekStart: routine.weekStart,
              )
            else ...[
              if (routine.isTemplate) ...[
                Text(s.weekOneStarts(routine.anchorMonday!)),
                const SizedBox(height: 12),
              ],
              PlanSummary(routineId: routine.id, days: days),
            ],
          ],
        );
      },
    );
  }
}

/// Which view the weekly Plan tab shows: "This week" or "All weeks".
final _planThisWeekProvider = NotifierProvider<_PlanThisWeek, bool>(
  _PlanThisWeek.new,
);

class _PlanThisWeek extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

class _DynamicPlan extends ConsumerWidget {
  const _DynamicPlan({required this.routine});

  final RoutineDetails routine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(routineHomeProvider(routine.id));
    return DatabaseView(
      value: home,
      builder: (context, data) {
        final today = data.today;
        final selected = today is TodayWorkout ? today.workoutId : null;
        final logged = today is TodayWorkout && today.logged;
        final theme = Theme.of(context);
        final s = context.s;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          children: [
            Text(
              s.text(
                'Choose any workout for today. The next one is only a suggestion.',
              ),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            if (routine.workouts.isEmpty)
              Text(s.text('Add a workout in Workouts.'))
            else
              for (final workout in routine.workouts)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(s.workoutName(workout.name)),
                  subtitle: workout.id == selected
                      ? Text(s.text('Today'))
                      : null,
                  trailing: logged || workout.id == selected
                      ? null
                      : TextButton(
                          onPressed: () {
                            ref.mutate(
                              (repository) => repository.pickWorkout(
                                routineId: routine.id,
                                day: data.day,
                                workoutId: workout.id,
                              ),
                            );
                          },
                          child: Text(s.text('Do today')),
                        ),
                ),
            if (routine.workouts.isNotEmpty) ...[
              const SizedBox(height: 16),
              UpcomingWorkoutsList(routineId: routine.id),
            ],
          ],
        );
      },
    );
  }
}

class _WorkoutsTab extends ConsumerWidget {
  const _WorkoutsTab({required this.routine});

  final RoutineDetails routine;

  List<Widget> _settings(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final muted = Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    Widget labelled(String label, Widget child) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: muted),
        child,
      ],
    );
    return [
      Wrap(
        spacing: 16,
        runSpacing: 8,
        children: [
          labelled(
            s.text('Rest between sets'),
            IconValueButton(
              key: const Key('routine-set-rest'),
              icon: const StopwatchIcon(),
              value: formatDuration(routine.restSeconds),
              onPressed: () => _editRest(context, ref),
            ),
          ),
          labelled(
            s.text('Rest between exercises'),
            IconValueButton(
              key: const Key('routine-exercise-rest'),
              icon: const StopwatchIcon(),
              value: formatDuration(routine.exerciseRestSeconds),
              onPressed: () => _editRest(context, ref, betweenExercises: true),
            ),
          ),
          if (routine.progressionMode != ProgressionMode.none)
            labelled(
              s.text('Weight increments'),
              IconValueButton(
                icon: const PlateUpIcon(),
                value: context.s.increment(routine.increment),
                onPressed: () => _editIncrement(context, ref),
              ),
            ),
          if (routine.progressionMode == ProgressionMode.linearVolume)
            labelled(
              s.text('Volume step'),
              IconValueButton(
                key: const Key('volume-settings'),
                icon: const Icon(Icons.stacked_bar_chart, size: 20),
                value: context.s.volumeSummary(routine.volume),
                onPressed: () => _editVolume(context, ref),
              ),
            ),
          if (routine.progressionMode == ProgressionMode.rpe)
            labelled(
              'RPE',
              IconValueButton(
                key: const Key('rpe-settings'),
                icon: const Icon(Icons.speed, size: 20),
                value: context.s.rpeSummary(routine.rpe),
                onPressed: () => _editRpe(context, ref),
              ),
            ),
        ],
      ),
      NextAdjustmentsList(routineId: routine.id),
    ];
  }

  Future<void> _pickWeekStart(BuildContext context, WidgetRef ref) async {
    final picked = await showAppBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Text(
                  context.s.text('The week starts on'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              for (var weekday = 1; weekday <= 7; weekday++)
                ListTile(
                  key: Key('week-start-$weekday'),
                  leading: Icon(
                    weekday == routine.weekStart
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                  ),
                  title: Text(context.s.weekday(weekday)),
                  onTap: () => Navigator.pop(context, weekday),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || picked == routine.weekStart || !context.mounted) {
      return;
    }
    await ref.mutate(
      (repository) => repository.setWeekStart(routine.id, picked),
    );
  }

  Future<void> _editRpe(BuildContext context, WidgetRef ref) async {
    final picked = await showDialog<RpeSettings>(
      context: context,
      builder: (context) => RpeSettingsDialog(initial: routine.rpe),
    );
    if (picked == null || !context.mounted) {
      return;
    }
    await ref.mutate(
      (repository) => repository.setRpeSettings(routine.id, picked),
    );
  }

  Future<void> _editVolume(BuildContext context, WidgetRef ref) async {
    final picked = await showDialog<VolumeSettings>(
      context: context,
      builder: (context) => VolumeSettingsDialog(initial: routine.volume),
    );
    if (picked == null || !context.mounted) {
      return;
    }
    await ref.mutate(
      (repository) => repository.setVolumeSettings(routine.id, picked),
    );
  }

  Future<void> _editRest(
    BuildContext context,
    WidgetRef ref, {
    bool betweenExercises = false,
  }) async {
    final picked = await showDurationPicker(
      context,
      initialSeconds: betweenExercises
          ? routine.exerciseRestSeconds
          : routine.restSeconds,
      maxMinutes: restMaxMinutes,
    );
    final seconds = picked?.seconds;
    if (picked == null ||
        picked.cleared ||
        seconds == null ||
        !context.mounted) {
      return;
    }
    await ref.mutate(
      (repository) => betweenExercises
          ? repository.setExerciseRestSeconds(routine.id, seconds)
          : repository.setRestSeconds(routine.id, seconds),
    );
  }

  Future<void> _editIncrement(BuildContext context, WidgetRef ref) async {
    final picked = await showIncrementPicker(
      context,
      initial: routine.increment,
    );
    final increment = picked?.increment;
    if (picked == null ||
        picked.cleared ||
        increment == null ||
        !context.mounted) {
      return;
    }
    await ref.mutate(
      (repository) => repository.setIncrement(routine.id, increment),
    );
  }

  List<Widget> _startingWeights(BuildContext context, ThemeData theme) {
    final s = context.s;
    return [
      Text(s.text('Starting weights'), style: theme.textTheme.titleSmall),
      const SizedBox(height: 8),
      for (final exercise in Exercise.strongLifts)
        if (routine.startWeightsKg.containsKey(exercise))
          Text(
            '${s.exerciseName(exercise)} ${s.weightWithUnit(routine.startWeightsKg[exercise]!)}',
          ),
      const SizedBox(height: 8),
    ];
  }

  Future<void> _createWorkout(BuildContext context, WidgetRef ref) async {
    final id = await ref.mutate(
      (repository) => repository.createWorkout(
        routineId: routine.id,
        name: context.s.defaultWorkoutName(routine.workouts.length),
      ),
    );
    if (!context.mounted) {
      return;
    }
    context.push('/routines/${routine.id}/workouts/$id');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    if (routine.isDynamic) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          RoutineGuide(routineId: routine.id),
          ..._settings(context, ref),
          Text(
            context.s.text(
              'This routine is dynamic. Pick the workout each day.',
            ),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          if (routine.isTemplate) ..._startingWeights(context, theme),
          for (final workout in routine.workouts)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.s.workoutName(workout.name)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(
                '/routines/${routine.id}/workouts/${workout.id}',
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => _createWorkout(context, ref),
              child: Text(context.s.text('New workout')),
            ),
          ),
        ],
      );
    }
    if (routine.isPattern) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          RoutineGuide(routineId: routine.id),
          ..._settings(context, ref),
          Text(
            context.s.text('Assign these workouts to numbered days on Plan.'),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          for (final workout in routine.workouts)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.s.workoutName(workout.name)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(
                '/routines/${routine.id}/workouts/${workout.id}',
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => _createWorkout(context, ref),
              child: Text(context.s.text('New workout')),
            ),
          ),
        ],
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        RoutineGuide(routineId: routine.id),
        ..._settings(context, ref),
        if (routine.isTemplate) ...[
          ..._startingWeights(context, theme),
          for (final workout in routine.workouts)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.s.workoutName(workout.name)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(
                '/routines/${routine.id}/workouts/${workout.id}',
              ),
            ),
          const SizedBox(height: 8),
        ],
        Row(
          children: [
            Expanded(
              child: Text(
                context.s.text('Week'),
                style: theme.textTheme.titleMedium,
              ),
            ),
            if (!routine.isTemplate)
              TextButton.icon(
                key: const Key('week-start'),
                onPressed: () => _pickWeekStart(context, ref),
                icon: const Icon(Icons.first_page, size: 18),
                label: Text(context.s.weekStartsOn(routine.weekStart)),
              ),
          ],
        ),
        const SizedBox(height: 8),
        _ReorderableDays(
          routineId: routine.id,
          positions: [for (final day in routine.days) day.weekday],
          enabled: !routine.isTemplate,
          itemBuilder: (context, index, handle) => _DayEditor(
            routine: routine,
            day: routine.days[index],
            handle: handle,
          ),
        ),
      ],
    );
  }
}

/// Weekly or pattern days as capsules that can be dragged into a new order.
///
/// Day labels stay put and the content moves, so the item at [positions]
/// index `from` lands on index `to` and the days in between shift one place.
class _ReorderableDays extends ConsumerWidget {
  const _ReorderableDays({
    required this.routineId,
    required this.positions,
    required this.enabled,
    required this.itemBuilder,
  });

  final int routineId;

  /// Weekday or pattern position of each item, in order.
  final List<int> positions;

  /// False shows the capsules without drag handles.
  final bool enabled;

  final Widget Function(BuildContext context, int index, Widget? handle)
  itemBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!enabled) {
      return Column(
        children: [
          for (var index = 0; index < positions.length; index++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: itemBuilder(context, index, null),
            ),
        ],
      );
    }
    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      itemCount: positions.length,
      onReorderStart: (_) => HapticFeedback.selectionClick(),
      proxyDecorator: (child, index, animation) {
        return AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            final t = Curves.easeOut.transform(animation.value);
            return Transform.scale(
              scale: 1 + 0.03 * t,
              child: Material(
                color: Colors.transparent,
                elevation: 6 * t,
                borderRadius: BorderRadius.circular(AppRadius.tile),
                child: child,
              ),
            );
          },
          child: child,
        );
      },
      onReorder: (oldIndex, newIndex) {
        if (newIndex > oldIndex) {
          newIndex -= 1;
        }
        if (newIndex == oldIndex) {
          return;
        }
        _move(context, ref, positions[oldIndex], positions[newIndex]);
      },
      itemBuilder: (context, index) {
        final handle = ReorderableDragStartListener(
          index: index,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            child: Icon(
              Icons.drag_indicator,
              semanticLabel: context.s.text('Move day'),
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
        );
        return ReorderableDelayedDragStartListener(
          key: ValueKey('plan-day-${positions[index]}'),
          index: index,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: itemBuilder(context, index, handle),
          ),
        );
      },
    );
  }

  Future<void> _move(
    BuildContext context,
    WidgetRef ref,
    int from,
    int to,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final s = context.s;
    await ref.mutate(
      (repository) =>
          repository.moveDay(routineId: routineId, from: from, to: to),
    );
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(s.text('Day moved')),
          persist: false,
          action: SnackBarAction(
            label: s.text('Undo'),
            onPressed: () {
              ref.mutate(
                (repository) => repository.moveDay(
                  routineId: routineId,
                  from: to,
                  to: from,
                ),
              );
            },
          ),
        ),
      );
  }
}

/// Bottom sheet result: a workout id, a new workout, or a rest day.
const _pickNewWorkout = -1;
const _pickRest = -2;

Future<int?> _pickDayWorkout(
  BuildContext context,
  RoutineDetails routine, {
  required bool offerRest,
}) {
  return showAppBottomSheet<int>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (offerRest)
                ListTile(
                  key: const Key('pick-rest'),
                  leading: const Icon(Icons.bedtime_outlined),
                  title: Text(context.s.text('Rest')),
                  onTap: () => Navigator.pop(context, _pickRest),
                ),
              ListTile(
                leading: const Icon(Icons.add),
                title: Text(context.s.text('New workout')),
                onTap: () => Navigator.pop(context, _pickNewWorkout),
              ),
              for (final workout in routine.workouts)
                ListTile(
                  leading: const Icon(Icons.fitness_center_outlined),
                  title: Text(context.s.workoutName(workout.name)),
                  onTap: () => Navigator.pop(context, workout.id),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _DayEditor extends ConsumerWidget {
  const _DayEditor({required this.routine, required this.day, this.handle});

  final RoutineDetails routine;
  final WeekdayRow day;
  final Widget? handle;

  bool get _slotDay =>
      routine.isTemplate && isTemplateTrainingWeekday(day.weekday);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final String title;
    if (day.isRest) {
      title = s.text('Rest');
    } else if (day.workoutId != null) {
      title = s.workoutName(day.workoutName ?? 'Workout');
    } else if (_slotDay) {
      title = s.text('12-week plan');
    } else {
      title = s.text('Workout');
    }
    final hasWorkout = !day.isRest && day.workoutId != null;
    return PlanDayCard(
      key: Key('day-${day.weekday}'),
      label: s.weekday(day.weekday),
      title: title,
      isRest: day.isRest,
      dragHandle: handle,
      onAssign: day.isRest || (!_slotDay && day.workoutId == null)
          ? () => _assign(context, ref)
          : null,
      onSwap: day.isRest || (!_slotDay && day.workoutId == null)
          ? null
          : () => _chooseWorkout(context, ref),
      onEdit: hasWorkout
          ? () => context.push(
              '/routines/${routine.id}/workouts/${day.workoutId}',
            )
          : null,
    );
  }

  Future<void> _assign(BuildContext context, WidgetRef ref) async {
    if (day.isRest && _slotDay) {
      await ref.mutate(
        (repository) => repository.setWeekday(
          routineId: routine.id,
          weekday: day.weekday,
          isRest: false,
        ),
      );
      return;
    }
    await _chooseWorkout(context, ref);
  }

  Future<void> _chooseWorkout(BuildContext context, WidgetRef ref) async {
    final selected = await _pickDayWorkout(
      context,
      routine,
      offerRest: !day.isRest,
    );
    if (selected == null || !context.mounted) {
      return;
    }
    if (selected == _pickRest) {
      await ref.mutate(
        (repository) => repository.setWeekday(
          routineId: routine.id,
          weekday: day.weekday,
          isRest: true,
        ),
      );
      return;
    }
    if (selected == _pickNewWorkout) {
      final id = await ref.mutate(
        (repository) => repository.createWorkout(
          routineId: routine.id,
          name: context.s.defaultWorkoutName(routine.workouts.length),
          linkWeekday: day.weekday,
        ),
      );
      if (!context.mounted) {
        return;
      }
      context.push('/routines/${routine.id}/workouts/$id');
      return;
    }
    await ref.mutate(
      (repository) => repository.setWeekday(
        routineId: routine.id,
        weekday: day.weekday,
        isRest: false,
        workoutId: selected,
      ),
    );
  }
}

class _PatternPlan extends ConsumerWidget {
  const _PatternPlan({required this.routine});

  final RoutineDetails routine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(planDaysProvider(routine.id));
    final theme = Theme.of(context);
    final s = context.s;
    return DatabaseView(
      value: plan,
      builder: (context, days) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          children: [
            TodayOptions(routineId: routine.id),
            RoutineOffsetButton(routineId: routine.id),
            Text(s.text('Pattern'), style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              s.text(
                'Numbered days repeat from the start date. After the last day, the sequence starts again.',
              ),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => _pickStart(context, ref),
                child: Text(
                  routine.patternStart == null
                      ? s.text('Choose a start date')
                      : s.startsOn(routine.patternStart!),
                ),
              ),
            ),
            if (routine.pattern.isEmpty)
              Text(s.text('Add a day to build the sequence.'))
            else
              _ReorderableDays(
                routineId: routine.id,
                positions: [for (final day in routine.pattern) day.position],
                enabled: true,
                itemBuilder: (context, index, handle) => _PatternDayEditor(
                  routine: routine,
                  day: routine.pattern[index],
                  handle: handle,
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () {
                  ref.mutate(
                    (repository) => repository.addPatternDay(routine.id),
                  );
                },
                child: Text(s.text('Add day')),
              ),
            ),
            if (routine.pattern.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(s.text('Calendar'), style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              PlanSummary(routineId: routine.id, days: days),
            ],
          ],
        );
      },
    );
  }

  Future<void> _pickStart(BuildContext context, WidgetRef ref) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: routine.patternStart ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !context.mounted) {
      return;
    }
    await ref.mutate(
      (repository) =>
          repository.setPatternStart(routineId: routine.id, start: picked),
    );
  }
}

class _PatternDayEditor extends ConsumerWidget {
  const _PatternDayEditor({
    required this.routine,
    required this.day,
    this.handle,
  });

  final RoutineDetails routine;
  final PatternDayRow day;
  final Widget? handle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final hasWorkout = !day.isRest && day.workoutId != null;
    final String title;
    if (day.isRest) {
      title = s.text('Rest');
    } else {
      title = s.workoutName(day.workoutName ?? 'Workout');
    }
    return PlanDayCard(
      key: Key('pattern-day-${day.position}'),
      number: day.position,
      title: title,
      subtitle: '${s.text('Day')} ${day.position}',
      isRest: day.isRest,
      dragHandle: handle,
      onSwap: hasWorkout ? () => _chooseWorkout(context, ref) : null,
      onEdit: hasWorkout
          ? () => context.push(
              '/routines/${routine.id}/workouts/${day.workoutId}',
            )
          : null,
      onAssign: hasWorkout ? null : () => _chooseWorkout(context, ref),
      onRemove: () => _remove(context, ref),
    );
  }

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final s = context.s;
    final position = day.position;
    final isRest = day.isRest;
    final workoutId = day.workoutId;
    await ref.mutate(
      (repository) => repository.removePatternDay(
        routineId: routine.id,
        position: position,
      ),
    );
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(s.text('Day removed')),
          persist: false,
          action: SnackBarAction(
            label: s.text('Undo'),
            onPressed: () {
              ref.mutate((repository) async {
                final added = await repository.addPatternDay(routine.id);
                await repository.setPatternDay(
                  routineId: routine.id,
                  position: added,
                  isRest: isRest,
                  workoutId: workoutId,
                );
                if (added != position) {
                  await repository.moveDay(
                    routineId: routine.id,
                    from: added,
                    to: position,
                  );
                }
              });
            },
          ),
        ),
      );
  }

  Future<void> _chooseWorkout(BuildContext context, WidgetRef ref) async {
    final selected = await _pickDayWorkout(
      context,
      routine,
      offerRest: !day.isRest,
    );
    if (selected == null || !context.mounted) {
      return;
    }
    if (selected == _pickRest) {
      await ref.mutate(
        (repository) => repository.setPatternDay(
          routineId: routine.id,
          position: day.position,
          isRest: true,
        ),
      );
      return;
    }
    if (selected == _pickNewWorkout) {
      final id = await ref.mutate(
        (repository) => repository.createWorkout(
          routineId: routine.id,
          name: context.s.defaultWorkoutName(routine.workouts.length),
          linkPatternPosition: day.position,
        ),
      );
      if (!context.mounted) {
        return;
      }
      context.push('/routines/${routine.id}/workouts/$id');
      return;
    }
    await ref.mutate(
      (repository) => repository.setPatternDay(
        routineId: routine.id,
        position: day.position,
        isRest: false,
        workoutId: selected,
      ),
    );
  }
}
