import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/autopilot/autopilot_controller.dart';
import 'package:gym_app/autopilot/autopilot_summary.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/duration_estimate.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/progression.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/l10n/train_strings.dart';
import 'package:gym_app/screens/session_summary_screen.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/widgets/equipment_picker.dart';
import 'package:gym_app/widgets/exercise_aids.dart';
import 'package:gym_app/widgets/exercise_picker.dart';
import 'package:gym_app/theme.dart';
import 'package:gym_app/widgets/adjust_next_sheet.dart';
import 'package:gym_app/widgets/extra_rest_icon.dart';
import 'package:gym_app/widgets/gym_crowd_sheet.dart';
import 'package:gym_app/widgets/superset_header.dart';
import 'package:gym_app/widgets/rep_range.dart';
import 'package:gym_app/widgets/screen_bar.dart';
import 'package:gym_app/widgets/strength_set_row.dart';
import 'package:gym_app/widgets/plate_view.dart';
import 'package:gym_app/widgets/workout_changes.dart';

/// Fling speed, in logical pixels per second, that turns the set.
const _swipeVelocity = 250.0;

class AutopilotScreen extends ConsumerStatefulWidget {
  const AutopilotScreen({super.key, this.routineId, this.day});

  final int? routineId;

  /// A day before today to train, or null for today. Sets go on that day.
  final DateTime? day;

  @override
  ConsumerState<AutopilotScreen> createState() => _AutopilotScreenState();
}

class _AutopilotScreenState extends ConsumerState<AutopilotScreen> {
  TodayView? _unavailable;
  LogFormData? _preview;

  /// The sets of the preview, in the order the lifter dragged them into.
  List<AutopilotStep>? _previewSteps;
  var _empty = false;
  var _loading = true;

  /// How long past workouts took, for the expected length on the preview.
  DurationHistory? _durations;

  @override
  void initState() {
    super.initState();
    if (ref.read(autopilotProvider) != null) {
      _loading = false;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    final repository = await ref.read(repositoryProvider.future);
    final now = ref.read(clockProvider)();
    final day = widget.day;
    final routineId = widget.routineId;
    final TodayView today;
    if (day != null && routineId != null) {
      today = await repository.loadDay(routineId, day);
    } else {
      today = (await repository.loadHome(now, routineId: routineId)).today;
    }
    final form = await repository.loadLogForm(
      now,
      routineId: routineId,
      day: day,
    );
    if (!mounted) {
      return;
    }
    final empty = form != null && AutopilotSession.stepsFor(form).isEmpty;
    final history = form == null || empty
        ? null
        : await repository.durationHistory(
            routineId: form.routineId,
            workoutId: form.workoutId,
            day: form.day,
          );
    if (!mounted) {
      return;
    }
    setState(() {
      _durations = history;
      _preview = form != null && !empty ? form : null;
      _unavailable = form == null ? today : null;
      _empty = empty;
      _loading = false;
    });
  }

  AutopilotController get _controller => ref.read(autopilotProvider.notifier);

  void _start() {
    final form = _preview;
    if (form == null) {
      return;
    }
    _controller.begin(form, routineId: widget.routineId, steps: _previewSteps);
    setState(() {
      _preview = null;
      _previewSteps = null;
    });
  }

  Widget _overview(LogFormData form) {
    final theme = Theme.of(context);
    final s = context.s;
    final steps = _previewSteps ??= AutopilotSession.stepsFor(form);
    final groups = summaryGroups(steps);
    final exercises = groups.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              if (widget.day != null)
                Text(
                  s.longDate(form.day),
                  key: const Key('overview-day'),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              Text(
                s.workoutName(form.workoutName),
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              Text(
                [
                  s.workoutOverview(exercises, steps.length),
                  if (_durations?.expected(steps.length) case final expected?)
                    s.usuallyTakes(expected),
                ].join(' · '),
                key: const Key('overview-summary'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (groups.length > 1)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    s.text(
                      'Drag the exercises left to do them in another order today.',
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              ReorderableListView(
                key: const Key('overview-order'),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                onReorderItem: (from, to) => setState(() {
                  groups.insert(to, groups.removeAt(from));
                  _previewSteps = [for (final group in groups) ...group.steps];
                }),
                children: [
                  for (final (index, group) in groups.indexed)
                    Padding(
                      key: ValueKey(
                        'overview-${group.first.exercise.storageKey}',
                      ),
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SummaryCapsule(
                        group: group,
                        statusOf: (_) => StepStatus.pending,
                        trailing: groups.length > 1
                            ? ReorderableDragStartListener(
                                index: index,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 8),
                                  child: Icon(
                                    Icons.drag_handle,
                                    key: Key('overview-drag-$index'),
                                  ),
                                ),
                              )
                            : null,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: FilledButton.icon(
              key: const Key('autopilot-start'),
              onPressed: _start,
              icon: const Icon(Icons.play_arrow),
              label: Text(s.text('Start')),
            ),
          ),
        ),
      ],
    );
  }

  /// A timed set ended: keep the seconds held, then rest.
  Future<void> _edit(AutopilotStep step) async {
    final following = _controller.followingSets(step);
    final edited = await editStrengthSet(
      context,
      weightKg: step.displayKg,
      reps: step.displayReps,
      rpe: step.rpe,
      askRpe: ref.read(advancedModeProvider).value ?? false,
      following: following.length,
      showPlates: step.exercise.equipment == Equipment.barbell,
      exercise: step.exercise,
    );
    if (!mounted || edited == null) {
      return;
    }
    if (edited.applyToFollowing) {
      _controller.setLoad(following, edited.weightKg, edited.reps);
    }
    await _controller.editSet(
      step,
      edited.weightKg,
      edited.reps,
      rpe: edited.rpe,
    );
  }

  /// Asks for a warm-up's weight and reps, starting from half the work
  /// weight, and puts it before the work sets.
  Future<void> _addWarmup(AutopilotStep step) async {
    final edited = await editStrengthSet(
      context,
      weightKg: (step.displayKg / 2 / 2.5).round() * 2.5,
      reps: step.displayReps,
      title: 'Add warm-up',
    );
    if (!mounted || edited == null) {
      return;
    }
    _controller.addWarmup(edited.weightKg, edited.reps);
  }

  /// Opens the exercise list on the current exercise's muscle group to pick
  /// another one for the sets left.
  Future<void> _swap(AutopilotStep step) async {
    final session = ref.read(autopilotProvider);
    if (session == null) {
      return;
    }
    final catalog = await ref.read(exerciseCatalogProvider.future);
    if (!mounted) {
      return;
    }
    final taken = {for (final other in session.steps) other.exercise}
      ..remove(step.exercise);
    final options = [
      for (final exercise in catalog)
        if (exercise.kind == ExerciseKind.strength && !taken.contains(exercise))
          exercise,
    ];
    final picked = await showExercisePicker(
      context,
      options,
      title: context.s.text('Swap exercise'),
      initialGroup: step.exercise.muscleGroup,
    );
    if (!mounted || picked == null) {
      return;
    }
    final toRoutine = await confirmSwap(context, step.exercise, picked);
    if (!mounted || toRoutine == null) {
      return;
    }
    await _controller.swapExercise(picked, toRoutine: toRoutine);
  }

  /// The set on screen: the one looked at, or else the live one.
  AutopilotStep? _shownStep(AutopilotSession session) {
    if (session.steps.isEmpty) {
      return null;
    }
    final viewing = session.viewIndex;
    return viewing != null ? session.steps[viewing] : session.current;
  }

  Widget _moreMenu(AutopilotSession session) {
    final s = context.s;
    final shown = _shownStep(session);
    return PopupMenuButton<String>(
      key: const Key('autopilot-more'),
      tooltip: s.text('More'),
      onSelected: (value) => switch (value) {
        'add-set' => _addSet(shown!),
        'remove-set' => _removeSet(shown!),
        'add-exercise' => _addExercise(),
        'autopilot' => _controller.setAutopilot(!session.autopilot),
        'end' => _end(),
        'history' => _history(),
        // The rest changes the row leaves out: rest-minus-30…
        _ => _controller.addRest(int.parse(value)),
      },
      itemBuilder: (context) => [
        if (shown != null) ...[
          PopupMenuItem(
            key: const Key('autopilot-add-set'),
            value: 'add-set',
            child: ListTile(
              leading: const Icon(Icons.add),
              title: Text(s.text('Add set')),
            ),
          ),
          PopupMenuItem(
            key: const Key('autopilot-remove-set'),
            value: 'remove-set',
            child: ListTile(
              leading: const Icon(Icons.remove),
              title: Text(s.text('Remove set')),
            ),
          ),
        ],
        PopupMenuItem(
          key: const Key('autopilot-add-exercise'),
          value: 'add-exercise',
          child: ListTile(
            leading: const Icon(Icons.playlist_add),
            title: Text(s.text('Add exercise')),
          ),
        ),
        PopupMenuItem(
          key: const Key('autopilot-history'),
          value: 'history',
          child: ListTile(
            leading: const Icon(Icons.history),
            title: Text(s.text('Changes today')),
          ),
        ),
        if (session.phase == AutopilotPhase.rest)
          for (final (seconds, key) in const [
            (-30, 'rest-minus-30'),
            (-5, 'rest-minus-5'),
            (5, 'rest-plus-5'),
          ])
            PopupMenuItem(
              key: Key(key),
              value: '$seconds',
              child: ListTile(
                leading: const Icon(Icons.timer_outlined),
                title: Text(s.restChange(seconds)),
              ),
            ),
        if (session.phase != AutopilotPhase.finished)
          CheckedPopupMenuItem(
            key: const Key('autopilot-toggle'),
            value: 'autopilot',
            checked: session.autopilot,
            child: Tooltip(
              message: s.text('Timed sets follow each other on their own.'),
              child: Text(s.text('Autopilot')),
            ),
          ),
        const PopupMenuDivider(),
        PopupMenuItem(
          key: const Key('autopilot-end'),
          value: 'end',
          child: ListTile(
            leading: const Icon(Icons.stop_circle_outlined),
            title: Text(s.text('End workout')),
          ),
        ),
      ],
    );
  }

  Future<void> _addSet(AutopilotStep step) async {
    final kind = await askSetKind(context, step.exercise);
    if (!mounted || kind == null) {
      return;
    }
    final warmup = kind == AddedSetKind.warmup;
    final drop = kind == AddedSetKind.drop;
    final edited = await editStrengthSet(
      context,
      weightKg: warmup
          ? (step.displayKg / 2 / 2.5).round() * 2.5
          : drop
          ? dropWeight(step.displayKg, 80)
          : step.displayKg,
      reps: step.displayReps,
      title: warmup
          ? 'Add warm-up'
          : drop
          ? 'Add drop'
          : 'Add set',
      exercise: step.exercise,
    );
    if (!mounted || edited == null) {
      return;
    }
    if (drop) {
      await _controller.addDrop(
        step,
        weightKg: edited.weightKg,
        reps: edited.reps,
      );
      return;
    }
    await _controller.addSet(
      step,
      weightKg: edited.weightKg,
      reps: edited.reps,
      warmup: warmup,
    );
  }

  /// During the rest, adds a drop to the set just done (80 % of its
  /// weight by default) and goes straight to it.
  Future<void> _addDropNow(AutopilotStep step) async {
    final edited = await editStrengthSet(
      context,
      weightKg: dropWeight(step.displayKg, 80),
      reps: step.displayReps,
      title: 'Add drop',
      exercise: step.exercise,
    );
    if (!mounted || edited == null) {
      return;
    }
    await _controller.addDropNow(
      step,
      weightKg: edited.weightKg,
      reps: edited.reps,
    );
  }

  Future<void> _removeSet(AutopilotStep step) async {
    final s = context.s;
    final sure = await confirmRemoveSet(
      context,
      '${s.exerciseName(step.exercise)} · ${stepTitle(s, step)}',
    );
    if (!mounted || !sure) {
      return;
    }
    await _controller.removeStep(step);
    _offerUndo();
  }

  Future<void> _addExercise() async {
    final session = ref.read(autopilotProvider);
    if (session == null) {
      return;
    }
    final catalog = await ref.read(exerciseCatalogProvider.future);
    if (!mounted) {
      return;
    }
    final taken = {for (final step in session.steps) step.exercise};
    final picked = await showExercisePicker(context, [
      for (final exercise in catalog)
        if (exercise.kind == ExerciseKind.strength && !taken.contains(exercise))
          exercise,
    ]);
    if (!mounted || picked == null) {
      return;
    }
    final repository = await ref.read(repositoryProvider.future);
    final last = await repository.lastLoggedWeight(picked);
    if (!mounted) {
      return;
    }
    final added = await askNewExercise(
      context,
      picked,
      weightKg: last ?? 0,
      askPlace: session.phase != AutopilotPhase.finished,
    );
    if (!mounted || added == null) {
      return;
    }
    await _controller.addExercise(
      picked,
      sets: added.sets,
      reps: added.reps,
      weightKg: added.weightKg,
      atEnd: added.atEnd,
      toRoutine: added.toRoutine,
    );
  }

  Future<void> _history() async {
    final session = ref.read(autopilotProvider);
    if (session == null) {
      return;
    }
    final repository = await ref.read(repositoryProvider.future);
    final changes = await repository.dayHistory(
      session.form.routineId,
      session.form.day,
    );
    if (!mounted) {
      return;
    }
    final picked = await showDayHistory(context, changes);
    if (!mounted || picked == null) {
      return;
    }
    await _undo(id: picked.id);
  }

  Future<void> _undo({int? id}) async {
    final undone = await _controller.undo(id: id);
    if (!mounted) {
      return;
    }
    final s = context.s;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            undone == null
                ? s.text('Nothing to undo yet.')
                : '${s.text('Undone.')} ${s.text(undone.label)}',
          ),
        ),
      );
  }

  /// A snackbar to take back the change just made.
  void _offerUndo() {
    if (!mounted) {
      return;
    }
    final s = context.s;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(s.text('Removed set')),
          action: SnackBarAction(
            label: s.text('Undo'),
            onPressed: () => _undo(),
          ),
        ),
      );
  }

  Future<void> _end() async {
    final s = context.s;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.text('End workout?')),
        content: Text(s.text('Sets you logged stay saved.')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.text('Cancel')),
          ),
          TextButton(
            key: const Key('autopilot-end-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.text('End')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    _controller.end();
    _leave();
  }

  Future<void> _adjustNext(LogFormData form) async {
    final saved = await showAdjustNextSheet(
      context,
      routineId: form.routineId,
      workoutId: form.workoutId,
      day: form.day,
      exercises: [
        for (final exercise in form.exercises)
          if (exercise.exercise.kind == ExerciseKind.strength)
            exercise.exercise,
      ],
    );
    if (!mounted || saved == null || saved == 0) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.s.text('Next session adjusted.'))),
    );
  }

  Future<void> _finish() async {
    final session = ref.read(autopilotProvider);
    final logged = session != null && session.doneCount > 0;
    final form = session?.form;
    final live = session?.live ?? false;
    await _controller.finishWorkout();
    if (!mounted) {
      return;
    }
    if (logged && live && form != null) {
      await askAndSaveGymCrowd(context, ref, form.routineId, form.day);
      if (!mounted) {
        return;
      }
    }
    if (logged && form != null) {
      context.pushReplacement(summaryPath(form.routineId, form.day));
    } else {
      _leave();
    }
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(autopilotProvider);
    final s = context.s;
    if (session == null) {
      final preview = _preview;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScreenBar(title: s.text('Train'), onBack: _leave),
          Expanded(
            child: _loading
                ? const SizedBox.shrink()
                : preview != null
                ? _overview(preview)
                : Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        _empty
                            ? s.text(
                                'Train mode is for strength sets. '
                                'Intervals stay on the log.',
                              )
                            : s.todayMessage(_unavailable),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
          ),
        ],
      );
    }
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final steps = session.steps;
    final phase = session.phase;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenBar(
          title: s.workoutName(session.form.workoutName),
          onBack: _leave,
          subtitle: Row(
            children: [
              Text('${session.doneCount}/${steps.length}'),
              if (session.expectedEnd case final end?)
                Expanded(
                  child: Text(
                    ' · ${s.expectedEnd(end, session.timeLeft!)}',
                    key: const Key('autopilot-eta'),
                  ),
                ),
            ],
          ),
          actions: [
            IconButton(
              key: const Key('autopilot-undo'),
              tooltip: s.text('Undo last change'),
              onPressed:
                  !(ref
                          .watch(
                            dayHasChangesProvider((
                              routineId: session.form.routineId,
                              iso: formatIsoDate(session.form.day),
                            )),
                          )
                          .value ??
                      false)
                  ? null
                  : () => _undo(),
              icon: const Icon(Icons.undo),
            ),
            IconButton(
              key: const Key('autopilot-summary'),
              tooltip: s.text('All sets'),
              onPressed: () => showAutopilotSummary(context),
              icon: const Icon(Icons.view_list_outlined),
            ),
            _moreMenu(session),
          ],
        ),
        _progress(session),
        Expanded(
          // Swipe left for the next set, right for the previous one.
          child: GestureDetector(
            key: const Key('autopilot-swipe'),
            behavior: HitTestBehavior.translucent,
            onHorizontalDragEnd: (details) {
              final velocity = details.primaryVelocity ?? 0;
              if (velocity < -_swipeVelocity) {
                _controller.viewNext();
              } else if (velocity > _swipeVelocity) {
                _controller.viewPrevious();
              }
            },
            child: ThumbLayout(
              top: [
                if (session.viewIndex != null)
                  ..._review(session, session.steps[session.viewIndex!])
                else if (phase == AutopilotPhase.perform)
                  ..._perform(session.current)
                else
                  ..._confirm(session),
              ],
              bottom: [
                if (session.viewIndex == null &&
                    phase == AutopilotPhase.perform)
                  ..._performControls(session.current),
                if (session.error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    s.errorMessage(session.error!),
                    style: TextStyle(color: scheme.error),
                  ),
                ],
              ],
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: switch (phase) {
              _ when session.viewIndex != null => FilledButton.tonalIcon(
                key: const Key('autopilot-back-live'),
                onPressed: _controller.backToLive,
                icon: const Icon(Icons.my_location),
                label: Text(s.text('Back to the current set')),
              ),
              AutopilotPhase.perform
                  when session.current.exercise.timed &&
                      !session.current.done =>
                _holdButtons(session),
              AutopilotPhase.perform
                  when session.current.group != null &&
                      session.current.restSeconds == 0 &&
                      session.upcoming?.groupTag != null =>
                FilledButton(
                  key: const Key('superset-next'),
                  style: _bigButton,
                  onPressed: _controller.finishSet,
                  child: Text(s.doneGoTo(session.upcoming!.groupTag!)),
                ),
              AutopilotPhase.perform => FilledButton.icon(
                key: const Key('autopilot-set-done'),
                style: _bigButton,
                onPressed: _controller.finishSet,
                icon: const Icon(Icons.check),
                label: Text(s.text('Set done')),
              ),
              AutopilotPhase.rest when !session.restOver => Row(
                children: [
                  _pauseButton(session, 'autopilot'),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      key: const Key('autopilot-skip-rest'),
                      style: _bigButton,
                      onPressed: _controller.skipRest,
                      icon: const Icon(Icons.skip_next),
                      label: Text(s.text('Skip rest')),
                    ),
                  ),
                ],
              ),
              AutopilotPhase.rest => FilledButton.icon(
                key: const Key('autopilot-next-set'),
                style: _bigButton,
                onPressed: _controller.goToNextSet,
                icon: const Icon(Icons.arrow_forward),
                label: Text(
                  s.text(
                    session.upcoming == null ? 'Finish workout' : 'Next set',
                  ),
                ),
              ),
              AutopilotPhase.finished => Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('adjust-next'),
                      onPressed: () => _adjustNext(session.form),
                      icon: const Icon(Icons.tune),
                      label: Text(s.text('Adjust next time')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _finish,
                      child: Text(s.text('Done')),
                    ),
                  ),
                ],
              ),
            },
          ),
        ),
      ],
    );
  }

  /// One dash per set, grouped by exercise. A tap opens that set; the list
  /// of all sets and the swipe do the same.
  Widget _progress(AutopilotSession session) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final steps = session.steps;
    final shown = session.viewIndex ?? session.liveIndex;
    return Semantics(
      label: context.s.setsDone(session.doneCount, steps.length),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            for (var index = 0; index < steps.length; index++) ...[
              if (index > 0)
                SizedBox(
                  width: steps[index].exercise == steps[index - 1].exercise
                      ? 2
                      : 7,
                ),
              Expanded(
                child: GestureDetector(
                  key: Key('autopilot-progress-$index'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _controller.viewStep(index),
                  child: SizedBox(
                    height: 24,
                    child: Center(
                      child: Container(
                        height: index == shown ? 8 : 5,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: steps[index].warmup && !steps[index].done
                              ? WarmupPalette.border(theme.brightness)
                              : steps[index].done
                              ? scheme.primary
                              : index == session.index &&
                                    session.phase == AutopilotPhase.perform
                              ? scheme.primary.withValues(alpha: 0.5)
                              : scheme.surfaceContainerHighest,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// During the rest, the set just done can take a drop.
  bool _canDropNow(AutopilotSession session) =>
      session.phase == AutopilotPhase.rest &&
      !session.current.warmup &&
      !session.current.exercise.timed;

  /// Pause or resume for everything that counts down.
  Widget _pauseButton(AutopilotSession session, String prefix) {
    final s = context.s;
    final paused = session.paused;
    return IconButton.filledTonal(
      key: Key(paused ? '$prefix-resume' : '$prefix-pause'),
      tooltip: s.text(paused ? 'Resume' : 'Pause'),
      onPressed: paused ? _controller.resume : _controller.pause,
      icon: Icon(paused ? Icons.play_arrow : Icons.pause),
    );
  }

  /// Start, pause and finish of a timed set.
  Widget _holdButtons(AutopilotSession session) {
    final s = context.s;
    if (session.preparing) {
      return Row(
        children: [
          _pauseButton(session, 'hold'),
          const SizedBox(width: 8),
          Expanded(
            child: FilledButton.tonalIcon(
              key: const Key('hold-go'),
              style: _bigButton,
              onPressed: _controller.startHoldNow,
              icon: const Icon(Icons.play_arrow),
              label: Text(s.holdStart(session.current.displayReps)),
            ),
          ),
        ],
      );
    }
    if (!session.holding) {
      return FilledButton.icon(
        key: const Key('hold-start'),
        style: _bigButton,
        onPressed: _controller.beginHold,
        icon: const Icon(Icons.timer_outlined),
        label: Text(s.holdStart(session.current.displayReps)),
      );
    }
    return Row(
      children: [
        _pauseButton(session, 'hold'),
        const SizedBox(width: 8),
        Expanded(
          child: FilledButton.tonalIcon(
            key: const Key('hold-stop'),
            style: _bigButton,
            onPressed: _controller.finishHold,
            icon: const Icon(Icons.stop),
            label: Text(
              s.holdLeft(_secondsLeft(session.holdRemaining)),
              key: const Key('hold-left'),
              style: const TextStyle(
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ],
    );
  }

  static int _secondsLeft(Duration left) {
    final ms = left.inMilliseconds;
    return ms <= 0 ? 0 : (ms + 999) ~/ 1000;
  }

  /// The button of the moment, easy to hit between sets.
  static final _bigButton = FilledButton.styleFrom(
    minimumSize: const Size(64, 64),
  );

  List<Widget> _perform(AutopilotStep step) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = context.s;
    final brightness = theme.brightness;
    final session = ref.read(autopilotProvider)!;
    final form = session.form;
    final barbell = step.exercise.equipment == Equipment.barbell;
    return [
      if (step.group != null) ...[
        SupersetHeader(step: step, next: session.upcoming),
        const SizedBox(height: 12),
      ],
      InkWell(
        key: const Key('autopilot-exercise-history'),
        borderRadius: BorderRadius.circular(12),
        onTap: () => openExerciseHistory(context, step.exercise),
        child: Text(
          s.exerciseName(step.exercise),
          style: theme.textTheme.headlineMedium,
        ),
      ),
      const SizedBox(height: 4),
      if (step.warmup)
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            key: const Key('autopilot-warmup-badge'),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: WarmupPalette.background(brightness),
              border: Border.all(color: WarmupPalette.border(brightness)),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              stepTitle(s, step),
              style: theme.textTheme.titleMedium?.copyWith(
                color: WarmupPalette.foreground(brightness),
              ),
            ),
          ),
        )
      else
        Text(
          stepTitle(s, step),
          style: theme.textTheme.titleMedium?.copyWith(
            fontSize: 18,
            color: scheme.primary,
          ),
        ),
      LastTimeCard(
        day: form.day,
        exercise: step.exercise,
        targetReps: step.targetReps,
        equipmentId: step.equipmentId,
      ),
      const SizedBox(height: 14),
      // Tap the weight to change it, or the reps, before doing the set.
      Card(
        margin: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              key: const Key('autopilot-perform-edit'),
              onTap: () => _edit(step),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.text(step.exercise.timed ? 'Duration' : 'Weight'),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _loadLabel(step),
                              key: const Key('autopilot-load'),
                              style: theme.textTheme.displayMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                letterSpacing: -1,
                                height: 1.15,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: scheme.secondaryContainer,
                      foregroundColor: scheme.onSecondaryContainer,
                      child: Icon(
                        Icons.edit_outlined,
                        semanticLabel: s.text('Edit set'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (barbell) ...[
              const Divider(height: 1, indent: 16, endIndent: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GymPlateView(targetKg: step.displayKg, compact: true),
              ),
            ],
          ],
        ),
      ),
      // A timed set shows its countdown big while it runs.
      if (step.exercise.timed && (session.holding || session.preparing)) ...[
        const SizedBox(height: 20),
        Text(
          session.preparing
              ? s.holdPrep(_secondsLeft(session.prepRemaining))
              : formatRestClock(
                  session.holdRemaining.isNegative
                      ? Duration.zero
                      : session.holdRemaining,
                ),
          key: const Key('hold-clock'),
          textAlign: TextAlign.center,
          style: theme.textTheme.displayLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: session.paused ? scheme.onSurfaceVariant : scheme.primary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (session.paused)
          Text(
            s.text('Paused'),
            key: const Key('hold-paused'),
            textAlign: TextAlign.center,
          ),
      ],
      ExerciseNotes(
        routineId: form.routineId,
        workoutId: form.workoutId,
        day: form.day,
        exercise: step.exercise,
        hideEmpty: true,
      ),
    ];
  }

  /// The load of a set on its own. The reps have their own ruler.
  String _loadLabel(AutopilotStep step) {
    final s = context.s;
    if (step.exercise.timed) {
      return '${step.displayReps} s';
    }
    if (step.exercise.isBodyweight) {
      final load = s.load(step.displayKg);
      return load.isEmpty ? s.text('Bodyweight') : load;
    }
    return s.weightWithUnit(step.displayKg);
  }

  /// Reps and the less used actions, at the bottom of the set screen.
  List<Widget> _performControls(AutopilotStep step) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = context.s;
    final form = ref.read(autopilotProvider)!.form;
    // A rep range keeps showing the range; the ruler takes the reps done.
    final ranged = step.exercise.timed ? null : step.range;
    final target = ranged == null
        ? '${step.placeholderReps}'
        : '${ranged.min}–${ranged.max}';
    return [
      // Slide or step the reps done; timed sets count seconds on their own.
      if (!step.exercise.timed) ...[
        Row(
          children: [
            Expanded(
              child: Text(
                s.text('Reps done'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            Text(
              s.targetReps(target),
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        RepRangeRuler(
          key: const Key('autopilot-rep-ruler'),
          range: ranged,
          caption: false,
          value: step.displayReps,
          // A range already fits the row; − / + stay in the set sheet.
          steppers: ranged == null,
          onChanged: (reps) =>
              _controller.editSet(step, step.displayKg, reps, rpe: step.rpe),
        ),
        const SizedBox(height: 14),
      ],
      Row(
        children: [
          if (ref.read(autopilotProvider)?.canExtendRest ?? false)
            _Tool(
              key: const Key('autopilot-extra-rest'),
              icon: const ExtraRestIcon(size: 22),
              label: s.extraRest(extraRestSeconds),
              onTap: _controller.extendRest,
            ),
          if (_controller.canAddWarmup)
            _Tool(
              key: const Key('autopilot-add-warmup'),
              icon: const Icon(Icons.local_fire_department_outlined, size: 22),
              label: s.text('Warm up'),
              color: WarmupPalette.text(theme.brightness),
              onTap: () => _addWarmup(step),
            ),
          _Tool(
            key: const Key('autopilot-swap'),
            icon: const Icon(Icons.swap_horiz, size: 22),
            label: s.text('Swap'),
            semanticLabel: s.text('Swap exercise'),
            onTap: () => _swap(step),
          ),
          _Tool(
            key: const Key('autopilot-equipment'),
            icon: const Icon(Icons.precision_manufacturing_outlined, size: 22),
            label:
                equipmentName(
                  ref.watch(equipmentItemsProvider).value,
                  step.equipmentId,
                ) ??
                s.text('Gear'),
            onTap: () => _pickEquipment(step),
          ),
          _Tool(
            key: const Key('autopilot-note'),
            icon: const Icon(Icons.sticky_note_2_outlined, size: 22),
            label: s.text('Note'),
            onTap: () => editExerciseNotes(
              context,
              ref,
              routineId: form.routineId,
              workoutId: form.workoutId,
              day: form.day,
              exercise: step.exercise,
            ),
          ),
        ].expandGap(8),
      ),
    ];
  }

  Future<void> _pickEquipment(AutopilotStep step) async {
    final choice = await pickEquipment(
      context,
      ref,
      step.exercise,
      current: step.equipmentId,
    );
    if (choice == null || !mounted) {
      return;
    }
    await _controller.setEquipment(step, choice.id);
  }

  /// A set the lifter moved to with the arrows: done sets can be fixed,
  /// later ones adjusted before they come up.
  List<Widget> _review(AutopilotSession session, AutopilotStep step) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = context.s;
    final resting = session.phase == AutopilotPhase.rest;
    return [
      if (resting)
        Align(
          child: Chip(
            key: const Key('autopilot-review-rest'),
            avatar: Icon(
              session.restOver ? Icons.alarm_on : Icons.timer_outlined,
              size: 18,
            ),
            label: Text(
              session.restOver
                  ? '${s.text('Rest over')} · +${formatRestClock(session.restOvertime, roundUp: false)}'
                  : '${s.text('Rest')} · ${formatRestClock(session.restRemaining)}',
            ),
          ),
        ),
      const SizedBox(height: 24),
      Text(
        s.exerciseName(step.exercise),
        textAlign: TextAlign.center,
        style: theme.textTheme.headlineSmall,
      ),
      const SizedBox(height: 6),
      Text(
        stepTitle(s, step),
        textAlign: TextAlign.center,
        style: theme.textTheme.titleMedium?.copyWith(color: scheme.primary),
      ),
      const SizedBox(height: 12),
      Align(
        child: step.done
            ? Chip(
                key: const Key('autopilot-review-done'),
                avatar: Icon(Icons.check_circle, color: scheme.primary),
                label: Text(s.text('Completed')),
              )
            : Chip(
                key: const Key('autopilot-review-pending'),
                avatar: Icon(Icons.circle_outlined, color: scheme.outline),
                label: Text(s.text('Not done yet')),
              ),
      ),
      const SizedBox(height: 20),
      StrengthSetRow(
        exerciseKey: step.exercise.storageKey,
        setIndex: step.setIndex,
        label: strengthSetLabel(
          step.displayKg,
          step.displayReps,
          exercise: step.exercise,
          unit: context.s.unit,
        ),
        placeholder: !step.edited && !step.done,
        done: step.done,
        range: step.exercise.timed ? null : step.range,
        reps: step.displayReps,
        record: step.done && _isRecord(ref.read(autopilotProvider)!, step),
        onEdit: () => _edit(step),
        onToggle: () => _controller.toggleSet(step),
      ),
    ];
  }

  /// Turns a set into a warm-up or back. A done work set asks whether to
  /// keep the planned number of work sets.
  Future<void> _toggleWarmup(AutopilotStep step) async {
    if (step.warmup || !step.done) {
      await _controller.setWarmup(step, !step.warmup);
      return;
    }
    final choice = await askWarmupChoice(context, step.workCount);
    if (!mounted || choice == null) {
      return;
    }
    if (choice == WarmupChoice.keepWorkSets) {
      await _controller.warmupKeepingWorkSets(step);
    } else {
      await _controller.setWarmup(step, true);
    }
  }

  bool _isRecord(AutopilotSession session, AutopilotStep step) {
    final form = session.form;
    final records = ref
        .watch(
          sessionRecordsProvider((
            routineId: form.routineId,
            iso: formatIsoDate(form.day),
          )),
        )
        .value;
    return records?[step.exercise]?.contains(step.setIndex) ?? false;
  }

  List<Widget> _confirm(AutopilotSession session) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = context.s;
    final resting = session.phase == AutopilotPhase.rest;
    final confirming = session.current;
    final upcoming = resting ? session.upcoming : null;
    final budget = session.restBudget;
    final remaining = session.restRemaining;
    final over = session.restOver;
    return [
      if (resting) ...[
        Text(
          s.text(over ? 'Rest over' : 'Rest'),
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(
            color: over ? scheme.tertiary : scheme.primary,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: SizedBox(
            width: 172,
            height: 172,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: over || budget.inMilliseconds == 0
                      ? 0
                      : (remaining.inMilliseconds / budget.inMilliseconds)
                            .clamp(0.0, 1.0),
                  strokeWidth: 12,
                  strokeCap: StrokeCap.round,
                  color: over ? scheme.tertiary : null,
                  backgroundColor: scheme.surfaceContainerHighest,
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      over
                          ? '+${formatRestClock(session.restOvertime, roundUp: false)}'
                          : formatRestClock(remaining),
                      key: const Key('autopilot-rest-clock'),
                      style: theme.textTheme.displayMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      s.restOf(formatRestClock(budget)),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        // The usual changes; the other steps are in the menu. A drop of the
        // set just done ends the rest and comes straight away.
        Row(
          children: [
            for (final seconds in const [-10, 10, 30]) ...[
              Expanded(
                child: OutlinedButton(
                  key: Key(
                    'rest-${seconds < 0 ? 'minus' : 'plus'}-${seconds.abs()}',
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 52),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    textStyle: theme.textTheme.titleMedium,
                  ),
                  onPressed: () => _controller.addRest(seconds),
                  child: Text(s.restStep(seconds), maxLines: 1),
                ),
              ),
              if (seconds != 30) const SizedBox(width: 8),
            ],
            if (_canDropNow(session)) ...[
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.tonal(
                  key: const Key('autopilot-add-drop'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 52),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                  onPressed: () => _addDropNow(confirming),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(s.text('Drop set')),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
      ] else ...[
        Text(
          s.text('Last set'),
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: 24),
      ],
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    // During the rest, the set just done is "Last set".
                    if (resting)
                      TextSpan(
                        text:
                            '${s.text(confirming.done ? 'Set saved' : 'Last set')} · ',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    TextSpan(text: s.exerciseName(confirming.exercise)),
                  ],
                ),
                key: const Key('autopilot-last-set'),
                style: theme.textTheme.titleSmall,
              ),
            ),
            Text(
              stepTitle(s, confirming),
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 8),
      StrengthSetRow(
        exerciseKey: confirming.exercise.storageKey,
        setIndex: confirming.setIndex,
        label: strengthSetLabel(
          confirming.displayKg,
          confirming.displayReps,
          exercise: confirming.exercise,
          unit: context.s.unit,
        ),
        placeholder: !confirming.edited && !confirming.done,
        suggested: confirming.overridden
            ? strengthSetLabel(
                confirming.placeholderKg,
                confirming.placeholderReps,
                exercise: confirming.exercise,
                unit: context.s.unit,
              )
            : null,
        done: confirming.done,
        range: confirming.exercise.timed ? null : confirming.range,
        reps: confirming.displayReps,
        record: confirming.done && _isRecord(session, confirming),
        onEdit: () => _edit(confirming),
        onToggle: () => _controller.toggleSet(confirming),
        warmup: confirming.warmup,
        onWarmup: resting ? () => _toggleWarmup(confirming) : null,
      ),
      if (!confirming.warmup &&
          (ref.watch(advancedModeProvider).value ?? false)) ...[
        const SizedBox(height: 12),
        _RpePicker(
          value: confirming.rpe,
          onChanged: (rpe) => _controller.setRpe(confirming, rpe),
        ),
      ],
      if (resting) ...[
        const SizedBox(height: 10),
        _UpNextCard(
          current: confirming,
          upcoming: upcoming,
          onEdit: upcoming == null ? null : () => _edit(upcoming),
        ),
      ],
    ];
  }
}

extension on List<Widget> {
  /// Each child with the same width, [gap] apart.
  List<Widget> expandGap(double gap) => [
    for (final (index, child) in indexed) ...[
      if (index > 0) SizedBox(width: gap),
      Expanded(child: child),
    ],
  ];
}

/// A small tile with an icon over its name, for the less used actions of a
/// set.
class _Tool extends StatelessWidget {
  const _Tool({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
    this.semanticLabel,
  });

  final Widget icon;
  final String label;
  final String? semanticLabel;
  final Color? color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = this.color ?? theme.colorScheme.onSurface;
    return Material(
      color: theme.colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          child: Column(
            children: [
              IconTheme.merge(
                data: IconThemeData(color: color),
                child: icon,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                semanticsLabel: semanticLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What comes after the rest: the next exercise, set and target, or the
/// end of the workout.
class _UpNextCard extends StatelessWidget {
  const _UpNextCard({
    required this.current,
    required this.upcoming,
    this.onEdit,
  });

  final AutopilotStep current;
  final AutopilotStep? upcoming;

  /// Changes the next set's weight and reps before it comes up.
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = context.s;
    final next = upcoming;
    final switching =
        next != null && next.exercise.storageKey != current.exercise.storageKey;
    return Container(
      key: const Key('autopilot-up-next'),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: next == null
          ? Row(
              children: [
                Icon(Icons.flag_outlined, color: scheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    s.text('That was the last set. The workout ends here.'),
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.text('Up next'),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    if (switching)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.swap_horiz,
                            size: 18,
                            color: scheme.onSecondaryContainer,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            s.text('New exercise'),
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: scheme.onSecondaryContainer,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  s.exerciseName(next.exercise),
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.plannedSetOf(
                          warmup: next.warmup,
                          number: next.number,
                          total: next.workCount,
                        ),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    // Tap to change the weight or reps of the next set.
                    Material(
                      color: scheme.surface.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        key: const Key('autopilot-up-next-edit'),
                        borderRadius: BorderRadius.circular(16),
                        onTap: onEdit,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                strengthSetLabel(
                                  next.displayKg,
                                  next.displayReps,
                                  repsMax: next.edited
                                      ? null
                                      : next.placeholderRepsMax,
                                  exercise: next.exercise,
                                  unit: context.s.unit,
                                ),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.edit_outlined,
                                size: 18,
                                semanticLabel: s.text('Edit set'),
                                color: scheme.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (next.exercise.equipment == Equipment.barbell) ...[
                  const SizedBox(height: 12),
                  GymPlateView(targetKg: next.displayKg, compact: true),
                ],
              ],
            ),
    );
  }
}

/// [remaining] as `m:ss`, rounded up unless [roundUp] is false. Zero once
/// negative.
String formatRestClock(Duration remaining, {bool roundUp = true}) {
  final millis = remaining.isNegative ? 0 : remaining.inMilliseconds;
  final seconds = roundUp ? (millis + 999) ~/ 1000 : millis ~/ 1000;
  final minutes = seconds ~/ 60;
  final rest = (seconds % 60).toString().padLeft(2, '0');
  return '$minutes:$rest';
}

/// RPE values offered right after a set, so RPE progression gets them
/// without opening the set editor.
const autopilotRpeChoices = [6.0, 6.5, 7.0, 7.5, 8.0, 8.5, 9.0, 9.5, 10.0];

/// One tap to say how hard the set just done felt. Tapping the chosen value
/// again clears it.
class _RpePicker extends StatelessWidget {
  const _RpePicker({required this.value, required this.onChanged});

  final double? value;
  final ValueChanged<double?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = context.s;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            s.text('How hard was it? (RPE)'),
            style: theme.textTheme.titleSmall,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final rpe in autopilotRpeChoices)
              ChoiceChip(
                key: Key('autopilot-rpe-${formatKg(rpe)}'),
                label: Text(formatKg(rpe)),
                selected: value == rpe,
                onSelected: (_) => onChanged(value == rpe ? null : rpe),
              ),
          ],
        ),
      ],
    );
  }
}
