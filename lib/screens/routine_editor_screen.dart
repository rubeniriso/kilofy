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
import 'package:gym_app/screens/plan_tab_screen.dart';
import 'package:gym_app/widgets/bottom_sheet.dart';
import 'package:gym_app/widgets/screen_bar.dart';
import 'package:gym_app/widgets/database_view.dart';
import 'package:gym_app/widgets/list_card.dart';
import 'package:gym_app/widgets/plan_month.dart';
import 'package:gym_app/widgets/upcoming_workouts.dart';
import 'package:gym_app/widgets/week_adjust.dart';
import 'package:gym_app/widgets/next_adjustments_list.dart';
import 'package:gym_app/widgets/rpe_settings_dialog.dart';
import 'package:gym_app/widgets/volume_settings_dialog.dart';
import 'package:gym_app/widgets/duration_picker.dart';
import 'package:gym_app/widgets/increment_picker.dart';

class RoutineEditorScreen extends ConsumerStatefulWidget {
  const RoutineEditorScreen({
    super.key,
    required this.routineId,
    this.initialTab = 0,
    this.inTab = false,
  });

  final int routineId;

  /// View to open first: 0 this week, 1 month, 2 routine.
  final int initialTab;

  /// The current routine on the Plan tab, not a routine opened from the list.
  final bool inTab;

  @override
  ConsumerState<RoutineEditorScreen> createState() =>
      _RoutineEditorScreenState();
}

class _RoutineEditorScreenState extends ConsumerState<RoutineEditorScreen> {
  late var _tab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    final details = ref.watch(routineDetailsProvider(widget.routineId));
    // Kept loaded for the label in the menu.
    ref.watch(routineOffsetsProvider(widget.routineId));
    return DatabaseView(
      value: details,
      builder: (context, routine) {
        // A dynamic routine has no month.
        final tab = routine.isDynamic && _tab == 1 ? 0 : _tab;
        return SafeArea(
          top: false,
          child: Column(
            children: [
              if (widget.inTab) ...[
                TabHeading(context.s.text('Plan'), actions: _actions(routine)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: CurrentRoutineButton(name: routine.name),
                ),
              ] else
                ScreenBar(title: routine.name, actions: _actions(routine)),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: [
                    for (final (index, label) in [
                      if (routine.isDynamic)
                        (0, 'Upcoming')
                      else ...[
                        (0, 'This week'),
                        (1, 'Month'),
                      ],
                      (2, 'Routine'),
                    ])
                      ButtonSegment(
                        value: index,
                        label: Text(
                          context.s.text(label),
                          key: Key('routine-view-$index'),
                          maxLines: 1,
                        ),
                      ),
                  ],
                  selected: {tab},
                  onSelectionChanged: (selection) =>
                      setState(() => _tab = selection.first),
                ),
              ),
              Expanded(
                child: switch (tab) {
                  0 when routine.isDynamic => _DynamicPlan(routine: routine),
                  0 => _WeekView(routine: routine),
                  1 => _MonthView(routine: routine),
                  _ => _RoutineView(routine: routine),
                },
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _actions(RoutineDetails routine) {
    final s = context.s;
    PopupMenuItem<VoidCallback> item(
      String key,
      IconData icon,
      String label,
      VoidCallback action, {
      bool enabled = true,
    }) => PopupMenuItem(
      key: Key(key),
      value: action,
      enabled: enabled,
      child: ListTile(
        enabled: enabled,
        leading: Icon(icon),
        title: Text(label),
      ),
    );
    return [
      PopupMenuButton<VoidCallback>(
        key: const Key('routine-more'),
        tooltip: s.text('More'),
        onSelected: (action) => action(),
        itemBuilder: (context) => [
          if (!widget.inTab) ...[
            item(
              'routine-make-current',
              routine.isCurrent ? Icons.star : Icons.star_border,
              s.text(routine.isCurrent ? 'Current routine' : 'Make current'),
              () => ref.mutate(
                (repository) => repository.setCurrentRoutine(routine.id),
              ),
              enabled: !routine.isCurrent,
            ),
            item(
              'routine-progress',
              Icons.show_chart,
              s.text('Progress'),
              () => this.context.push('/routines/${routine.id}/progress'),
            ),
          ],
          item(
            'change-type',
            Icons.category_outlined,
            s.text('Change type'),
            () => _changeType(routine),
          ),
          if (!routine.isDynamic)
            item(
              'routine-offset',
              Icons.swap_horiz,
              offsetLabel(s, ref, routine.id),
              () => showRoutineOffset(this.context, routine.id),
            ),
          item(
            'routine-share',
            Icons.ios_share,
            s.text('Share'),
            () => _export(routine),
          ),
        ],
      ),
    ];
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

/// The dated days of a week, today first in reach.
class _WeekView extends StatelessWidget {
  const _WeekView({required this.routine});

  final RoutineDetails routine;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const Key('plan-list'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        WeekAdjustView(routineId: routine.id, weekStart: routine.weekStart),
      ],
    );
  }
}

class _MonthView extends StatelessWidget {
  const _MonthView({required this.routine});

  final RoutineDetails routine;

  @override
  Widget build(BuildContext context) {
    final anchor = routine.anchorMonday;
    return ListView(
      key: const Key('plan-list'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        if (anchor != null) Text(context.s.weekOneStarts(anchor)),
        PlanMonthView(routineId: routine.id),
      ],
    );
  }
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
              Text(s.text('Add a workout in Routine.'))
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

/// The routine itself: the days it repeats, its workouts and its settings.
class _RoutineView extends ConsumerWidget {
  const _RoutineView({required this.routine});

  final RoutineDetails routine;

  List<Widget> _settings(BuildContext context, WidgetRef ref) {
    final s = context.s;
    return [
      SectionLabel(s.text('Routine settings')),
      ListCard(
        children: [
          ListRow(
            key: const Key('change-progression'),
            title: s.text('Progression'),
            value: s.progressionMode(routine.progressionMode),
            onTap: () => _changeProgression(context, ref),
          ),
          if (routine.progressionMode != ProgressionMode.none)
            ListRow(
              key: const Key('routine-increment'),
              title: s.text('Weight increments'),
              value: s.increment(routine.increment),
              onTap: () => _editIncrement(context, ref),
            ),
          if (routine.progressionMode == ProgressionMode.linearVolume)
            ListRow(
              key: const Key('volume-settings'),
              title: s.text('Volume step'),
              value: s.volumeSummary(routine.volume),
              onTap: () => _editVolume(context, ref),
            ),
          if (routine.progressionMode == ProgressionMode.rpe)
            ListRow(
              key: const Key('rpe-settings'),
              title: 'RPE',
              value: s.rpeSummary(routine.rpe),
              onTap: () => _editRpe(context, ref),
            ),
          ListRow(
            key: const Key('routine-set-rest'),
            title: s.text('Rest between sets'),
            value: formatDuration(routine.restSeconds),
            onTap: () => _editRest(context, ref),
          ),
          ListRow(
            key: const Key('routine-exercise-rest'),
            title: s.text('Rest between exercises'),
            value: formatDuration(routine.exerciseRestSeconds),
            onTap: () => _editRest(context, ref, betweenExercises: true),
          ),
          if (routine.isStatic && !routine.isTemplate)
            ListRow(
              key: const Key('week-start'),
              title: s.text('The week starts on'),
              value: s.weekday(routine.weekStart),
              onTap: () => _pickWeekStart(context, ref),
            ),
          if (routine.isPattern)
            ListRow(
              key: const Key('pattern-start'),
              title: s.text('Start date'),
              value: routine.patternStart == null
                  ? s.text('Choose a start date')
                  : s.dayAndMonth(routine.patternStart!),
              onTap: () => _pickStart(context, ref),
            ),
        ],
      ),
      NextAdjustmentsList(routineId: routine.id),
    ];
  }

  Future<void> _changeProgression(BuildContext context, WidgetRef ref) async {
    final picked = await showDialog<ProgressionMode>(
      context: context,
      builder: (context) => _ProgressionDialog(
        initial: routine.progressionMode,
        advanced: ref.read(advancedModeProvider).value ?? false,
      ),
    );
    if (picked == null ||
        picked == routine.progressionMode ||
        !context.mounted) {
      return;
    }
    await ref.mutate(
      (repository) => repository.setProgressionMode(routine.id, picked),
    );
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return ListView(
      key: const Key('routine-list'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        RoutineGuide(routineId: routine.id),
        if (routine.isPattern) ...[
          SectionLabel(s.text('Pattern')),
          if (routine.pattern.isEmpty)
            Text(s.text('Add a day to build the sequence.'), style: muted)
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
            child: TextButton.icon(
              onPressed: () => ref.mutate(
                (repository) => repository.addPatternDay(routine.id),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: Text(s.text('Add day')),
            ),
          ),
          Text(
            s.text(
              'Numbered days repeat from the start date. After the last day, the sequence starts again.',
            ),
            style: muted,
          ),
        ] else if (!routine.isDynamic) ...[
          SectionLabel(s.text('Typical week')),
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
        // On a plain week every workout is on its day.
        if (!routine.isStatic || routine.isTemplate) ...[
          SectionLabel(s.text('Workouts')),
          if (routine.workouts.isNotEmpty)
            ListCard(
              children: [
                for (final workout in routine.workouts)
                  ListRow(
                    title: s.workoutName(workout.name),
                    subtitle: _exerciseCount(context, ref, workout.id),
                    onTap: () => context.push(
                      '/routines/${routine.id}/workouts/${workout.id}',
                    ),
                  ),
              ],
            ),
          if (!routine.isTemplate)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => _createWorkout(context, ref),
                icon: const Icon(Icons.add, size: 18),
                label: Text(s.text('New workout')),
              ),
            ),
        ],
        if (routine.isTemplate) ...[
          const SizedBox(height: 12),
          ..._startingWeights(context, theme),
        ],
        ..._settings(context, ref),
      ],
    );
  }
}

/// "5 exercises", once the workout is loaded.
String? _exerciseCount(BuildContext context, WidgetRef ref, int workoutId) {
  final details = ref.watch(workoutDetailsProvider(workoutId)).value;
  return details == null
      ? null
      : context.s.exerciseCount(details.exercises.length);
}

/// Weekly or pattern days as rows of a card that can be dragged into a new order.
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

  /// False shows the rows without drag handles.
  final bool enabled;

  final Widget Function(BuildContext context, int index, Widget? handle)
  itemBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget row(BuildContext context, int index, Widget? handle) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (index > 0) const Divider(height: 1, indent: 16),
        itemBuilder(context, index, handle),
      ],
    );
    if (!enabled) {
      return Card(
        margin: EdgeInsets.zero,
        child: Column(
          children: [
            for (var index = 0; index < positions.length; index++)
              row(context, index, null),
          ],
        ),
      );
    }
    final list = ReorderableListView.builder(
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
                color: Theme.of(context).colorScheme.surfaceContainerLowest,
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
            padding: const EdgeInsets.all(12),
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
          child: row(context, index, handle),
        );
      },
    );
    return Card(margin: EdgeInsets.zero, child: list);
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

/// One day of the typical week or of the pattern. A tap edits its workout,
/// or chooses one when it has none.
class _DayRow extends StatelessWidget {
  const _DayRow({
    super.key,
    required this.label,
    required this.title,
    required this.isRest,
    this.count,
    this.handle,
    this.onEdit,
    this.onSwap,
    this.onAssign,
    this.onRemove,
  });

  /// "Mon", or the number of a pattern day.
  final String label;
  final String title;
  final bool isRest;

  /// "5 exercises".
  final String? count;
  final Widget? handle;
  final VoidCallback? onEdit;
  final VoidCallback? onSwap;
  final VoidCallback? onAssign;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = context.s;
    final actions = [
      if (onEdit != null) ('day-edit', 'Edit workout', onEdit!),
      if (onSwap != null) ('day-swap', 'Change workout', onSwap!),
      if (onRemove != null) ('day-remove', 'Remove day', onRemove!),
    ];
    return InkWell(
      onTap: onEdit ?? onAssign ?? onSwap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Row(
          children: [
            handle ?? const SizedBox(width: 16),
            SizedBox(
              width: 38,
              child: Text(
                label,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: isRest ? scheme.onSurfaceVariant : scheme.primary,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: isRest
                          ? theme.textTheme.bodyLarge?.copyWith(
                              color: scheme.onSurfaceVariant,
                            )
                          : theme.textTheme.titleMedium,
                    ),
                    if (count != null)
                      Text(
                        count!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (onAssign != null)
              IconButton(
                tooltip: s.text('Choose a workout'),
                onPressed: onAssign,
                icon: const Icon(Icons.add),
              ),
            if (actions.isNotEmpty)
              PopupMenuButton<VoidCallback>(
                tooltip: s.text('More'),
                onSelected: (action) => action(),
                itemBuilder: (context) => [
                  for (final (key, label, action) in actions)
                    PopupMenuItem(
                      key: Key(key),
                      value: action,
                      child: Text(s.text(label)),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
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
    final open = day.isRest || (!_slotDay && day.workoutId == null);
    return _DayRow(
      key: Key('day-${day.weekday}'),
      label: s.weekday(day.weekday).substring(0, 3),
      title: title,
      isRest: day.isRest,
      count: hasWorkout ? _exerciseCount(context, ref, day.workoutId!) : null,
      handle: handle,
      onAssign: open ? () => _assign(context, ref) : null,
      onSwap: open ? null : () => _chooseWorkout(context, ref),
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
    return _DayRow(
      key: Key('pattern-day-${day.position}'),
      label: '${day.position}',
      title: title,
      isRest: day.isRest,
      count: hasWorkout ? _exerciseCount(context, ref, day.workoutId!) : null,
      handle: handle,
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
