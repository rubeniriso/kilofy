import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/data/equipment_queries.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/exercise_suggestions.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/progression.dart';
import 'package:gym_app/domain/sprint.dart';
import 'package:gym_app/domain/supersets.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/l10n/start_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/theme.dart';
import 'package:gym_app/widgets/database_view.dart';
import 'package:gym_app/widgets/duration_picker.dart';
import 'package:gym_app/widgets/equipment_picker.dart';
import 'package:gym_app/widgets/exercise_creator.dart';
import 'package:gym_app/widgets/exercise_picker.dart';
import 'package:gym_app/widgets/exercise_target_sheet.dart';
import 'package:gym_app/widgets/gym_icons.dart';
import 'package:gym_app/widgets/increment_picker.dart';
import 'package:gym_app/widgets/list_card.dart';
import 'package:gym_app/widgets/planned_set_editor.dart';
import 'package:gym_app/widgets/screen_bar.dart';
import 'package:gym_app/widgets/routine_guide.dart';

class WorkoutEditorScreen extends ConsumerStatefulWidget {
  const WorkoutEditorScreen({super.key, required this.workoutId});

  final int workoutId;

  @override
  ConsumerState<WorkoutEditorScreen> createState() =>
      _WorkoutEditorScreenState();
}

class _WorkoutEditorScreenState extends ConsumerState<WorkoutEditorScreen> {
  Future<void> _rename(BuildContext context, WorkoutDetails workout) async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => _NameDialog(name: workout.name),
    );
    if (name == null || name.isEmpty || name == workout.name || !mounted) {
      return;
    }
    await ref.mutate(
      (repository) => repository.renameWorkout(workout.id, name),
    );
  }

  @override
  Widget build(BuildContext context) {
    final details = ref.watch(workoutDetailsProvider(widget.workoutId));
    return DatabaseView(
      value: details,
      builder: (context, workout) {
        final routine = ref
            .watch(routineDetailsProvider(workout.routineId))
            .value;
        final routineSetRest = routine?.restSeconds ?? defaultRestSeconds;
        final routineExerciseRest =
            routine?.exerciseRestSeconds ?? defaultExerciseRestSeconds;
        final setRest = workout.setRestSeconds ?? routineSetRest;
        final exerciseRest = workout.exerciseRestSeconds ?? routineExerciseRest;
        final volume = routine?.progressionMode == ProgressionMode.linearVolume
            ? routine!.volume
            : null;
        final used = {
          for (final exercise in workout.exercises) exercise.exercise,
        };
        final remaining = [
          for (final exercise in Exercise.catalog)
            if (!used.contains(exercise)) exercise,
        ];
        final suggested = workout.exercises.length < 6
            ? suggestExercises(used)
            : const <Exercise>[];
        // A weekly workout that no day holds yet would never come up.
        final needsDays =
            routine != null &&
            workout.exercises.isNotEmpty &&
            !routine.isDynamic &&
            !routine.isPattern &&
            !routine.isTemplate &&
            !routine.days.any((day) => day.workoutId == workout.id);
        final s = context.s;
        final days = [
          if (routine != null && routine.isStatic)
            for (final day in routine.days)
              if (day.workoutId == workout.id) s.weekday(day.weekday),
        ];
        final add = [
          const Icon(Icons.add),
          const SizedBox(width: 8),
          Text(s.text('Add exercise')),
        ];
        return Column(
          children: [
            ScreenBar(
              title: s.workoutName(workout.name),
              subtitle: Text(
                [
                  if (days.isNotEmpty) days.join(', '),
                  if (routine != null) routine.name,
                ].join(' · '),
              ),
              actions: [
                IconButton(
                  key: const Key('workout-rename'),
                  tooltip: s.text('Rename workout'),
                  onPressed: () => _rename(context, workout),
                  icon: const Icon(Icons.edit_outlined),
                ),
              ],
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                children: [
                  _RestDefaults(
                    setRestSeconds: workout.setRestSeconds,
                    exerciseRestSeconds: workout.exerciseRestSeconds,
                    routineSetRestSeconds: routineSetRest,
                    routineExerciseRestSeconds: routineExerciseRest,
                    onChanged: (setSeconds, exerciseSeconds) {
                      ref.mutate(
                        (repository) => repository.setWorkoutRests(
                          workout.id,
                          setRestSeconds: setSeconds,
                          exerciseRestSeconds: exerciseSeconds,
                        ),
                      );
                    },
                  ),
                  SectionLabel(s.exerciseCount(workout.exercises.length)),
                  if (workout.exercises.isEmpty)
                    Text(
                      context.s.text('Add an exercise.'),
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ..._exerciseBlocks(
                    context,
                    workout,
                    exerciseRest: exerciseRest,
                    capsule: (index, menu) => _ExerciseCapsule(
                      menu: menu,
                      key: ValueKey(workout.exercises[index].id),
                      number: index + 1,
                      exercise: workout.exercises[index],
                      setRestSeconds:
                          workout.exercises[index].restSeconds ?? setRest,
                      onSets: (sets) async {
                        try {
                          await ref.mutate(
                            (repository) => repository.setExerciseSets(
                              id: workout.exercises[index].id,
                              sets: sets,
                            ),
                          );
                        } on ArgumentError catch (error) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(context.s.errorMessage(error)),
                              ),
                            );
                          }
                        }
                      },
                      onRest: (seconds) {
                        ref.mutate(
                          (repository) => repository.updateExercise(
                            id: workout.exercises[index].id,
                            sets: workout.exercises[index].sets,
                            reps: workout.exercises[index].reps,
                            restSeconds: seconds,
                            saveRest: true,
                          ),
                        );
                      },
                      onIncrement: (increment) {
                        ref.mutate(
                          (repository) => repository.updateExercise(
                            id: workout.exercises[index].id,
                            sets: workout.exercises[index].sets,
                            reps: workout.exercises[index].reps,
                            increment: increment,
                            saveIncrement: true,
                          ),
                        );
                      },
                      onJog: (durationSeconds, speed) {
                        ref.mutate(
                          (repository) => repository.updateExercise(
                            id: workout.exercises[index].id,
                            sets: workout.exercises[index].sets,
                            reps: workout.exercises[index].reps,
                            targetDurationSeconds: durationSeconds,
                            targetSpeedKmh: speed,
                            saveJog: true,
                          ),
                        );
                      },
                      onIntervals: (intervals) {
                        ref.mutate(
                          (repository) => repository.replaceSprintIntervals(
                            id: workout.exercises[index].id,
                            intervals: intervals,
                          ),
                        );
                      },
                      routineVolumeStep: volume?.step,
                      onVolumeStep: (step) {
                        ref.mutate(
                          (repository) => repository.setExerciseVolumeStep(
                            workout.exercises[index].id,
                            step,
                          ),
                        );
                      },
                      onTimed: (timed) {
                        ref.mutate(
                          (repository) => repository.setExerciseTimed(
                            workout.exercises[index].id,
                            timed,
                          ),
                        );
                      },
                    ),
                  ),
                  if (suggested.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      workout.exercises.isEmpty
                          ? context.s.goodFirstExercises()
                          : context.s.goWellTogether(),
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final exercise in suggested)
                          ActionChip(
                            key: Key('suggest-${exercise.storageKey}'),
                            avatar: const Icon(Icons.add, size: 18),
                            label: Text(context.s.exerciseName(exercise)),
                            onPressed: () => _commit(exercise),
                          ),
                      ],
                    ),
                  ],
                  if (workout.exercises.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      s.text(
                        'Tap an exercise to change its sets, reps and weight. Move, group or remove it from its menu.',
                      ),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (needsDays) ...[
                    FilledButton.tonal(
                      key: const Key('workout-add-exercise'),
                      onPressed: () => _addExercise(context, remaining),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: add,
                      ),
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      key: const Key('workout-choose-days'),
                      onPressed: () => _chooseDays(context, routine, workout),
                      child: Text(s.nextChooseDays()),
                    ),
                  ] else
                    FilledButton(
                      key: const Key('workout-add-exercise'),
                      onPressed: () => _addExercise(context, remaining),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: add,
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  /// Puts the workout on the week, then goes back to the routine.
  Future<void> _chooseDays(
    BuildContext context,
    RoutineDetails routine,
    WorkoutDetails workout,
  ) async {
    final saved = await pickWorkoutDays(
      context,
      ref,
      routine,
      WorkoutSummary(id: workout.id, name: workout.name, position: 0),
    );
    if (saved && context.mounted && context.canPop()) {
      context.pop();
    }
  }

  /// Exercises in order, as rows of a card. Members of a superset or
  /// circuit sit together in a bordered box with their rest after a round.
  List<Widget> _exerciseBlocks(
    BuildContext context,
    WorkoutDetails workout, {
    required int exerciseRest,
    required Widget Function(int index, Widget menu) capsule,
  }) {
    final s = context.s;
    final exercises = workout.exercises;
    final letters = groupLetters([for (final e in exercises) e.groupId]);
    final widgets = <Widget>[];
    var singles = <Widget>[];
    // Exercises done on their own share a card.
    void flush() {
      if (singles.isEmpty) {
        return;
      }
      if (widgets.isNotEmpty) {
        widgets.add(const SizedBox(height: 12));
      }
      widgets.add(ListCard(indent: 56, children: singles));
      singles = [];
    }

    var index = 0;
    while (index < exercises.length) {
      final group = exercises[index].groupId;
      var end = index + 1;
      while (group != null &&
          end < exercises.length &&
          exercises[end].groupId == group) {
        end++;
      }
      Widget withMenu(int i) => capsule(
        i,
        _ExerciseMenu(
          key: Key('exercise-frame-${exercises[i].id}'),
          index: i,
          exercise: exercises[i],
          canGroup:
              i > 0 &&
              exercises[i].exercise.kind == ExerciseKind.strength &&
              exercises[i - 1].exercise.kind == ExerciseKind.strength &&
              (group == null || i == index || exercises[i].groupId != group),
          previousInGroup: i > 0 && exercises[i - 1].groupId != null,
        ),
      );
      if (end - index < 2) {
        singles.add(withMenu(index));
      } else {
        flush();
        final members = exercises.sublist(index, end);
        final rounds = members
            .map((e) => e.sets)
            .reduce((a, b) => a > b ? a : b);
        final first = members.first;
        if (widgets.isNotEmpty) {
          widgets.add(const SizedBox(height: 12));
        }
        widgets.add(
          _GroupBox(
            key: Key('group-${letters[group]}'),
            title: s.groupTitle(letters[group]!, members.length, rounds),
            restSeconds: first.groupRestSeconds ?? exerciseRest,
            onRest: () async {
              final picked = await showDurationPicker(
                context,
                title: s.text('Rest after each round'),
                initialSeconds: first.groupRestSeconds ?? exerciseRest,
                clearable: true,
              );
              if (picked == null) {
                return;
              }
              await ref.mutate(
                (repository) => repository.setGroupRest(
                  first.id,
                  picked.cleared ? null : picked.seconds,
                ),
              );
            },
            children: [
              for (var i = index; i < end; i++) ...[
                if (i > index)
                  _NoRestLine(key: Key('no-rest-${exercises[i].id}')),
                _GroupTag(tag: '${letters[group]}${i - index + 1}'),
                ListCard(children: [withMenu(i)]),
              ],
            ],
          ),
        );
      }
      index = end;
    }
    flush();
    return widgets;
  }

  Future<Exercise?> _persist(ExerciseDraft draft) async {
    try {
      return await ref.mutate(
        (repository) => repository.createExercise(
          name: draft.name,
          muscleGroup: draft.muscleGroup,
          equipment: draft.equipment,
          kind: draft.kind,
        ),
      );
    } on ArgumentError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.s.errorMessage(error))));
      }
      return null;
    }
  }

  Future<void> _addExercise(
    BuildContext context,
    List<Exercise> remaining,
  ) async {
    final picked = await showExercisePicker(
      context,
      remaining,
      onCreate: _persist,
    );
    if (picked == null || !context.mounted) {
      return;
    }
    await _commit(picked);
  }

  Future<void> _commit(Exercise picked) async {
    final targets = await showExerciseTargets(context, picked);
    if (targets == null) {
      return;
    }
    await ref.mutate(
      (repository) => repository.addExercise(
        workoutId: widget.workoutId,
        exercise: picked.asTimed(targets.timed),
        sets: targets.sets,
        reps: targets.reps,
        repsMax: targets.repsMax,
        targetWeightKg: targets.weightKg,
        targetDurationSeconds: targets.durationSeconds,
        targetSpeedKmh: targets.speedKmh,
        restSeconds: targets.restSeconds,
        increment: targets.increment,
        intervals: targets.intervals,
      ),
    );
  }
}

/// An exercise of the workout: one line that opens to show its sets.
class _ExerciseCapsule extends StatefulWidget {
  const _ExerciseCapsule({
    super.key,
    required this.menu,
    required this.number,
    required this.exercise,
    required this.setRestSeconds,
    required this.onSets,
    required this.onRest,
    required this.onIncrement,
    required this.onJog,
    required this.onIntervals,
    this.routineVolumeStep,
    required this.onVolumeStep,
    required this.onTimed,
  });

  /// Switches the exercise between reps and time.
  final ValueChanged<bool> onTimed;
  final int number;
  final WorkoutExerciseDetails exercise;

  /// Rest between sets of this exercise, already resolved.
  final int setRestSeconds;
  final ValueChanged<List<PlannedSet>> onSets;
  final ValueChanged<int?> onRest;
  final ValueChanged<WeightIncrement?> onIncrement;
  final void Function(int durationSeconds, double speed) onJog;
  final ValueChanged<List<LoggedInterval>> onIntervals;

  /// Routine volume step. Null when the routine does not progress volume.
  final int? routineVolumeStep;
  final ValueChanged<int?> onVolumeStep;

  /// The ⋮ button, beside the name.
  final Widget menu;

  @override
  State<_ExerciseCapsule> createState() => _ExerciseCapsuleState();
}

class _ExerciseCapsuleState extends State<_ExerciseCapsule> {
  late final TextEditingController _speed;
  var _duration = 0;
  var _expanded = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _duration = widget.exercise.targetDurationSeconds ?? 0;
    _speed = TextEditingController(text: _speedText());
  }

  String _speedText() {
    final speed = widget.exercise.targetSpeedKmh;
    return speed == null ? '' : AppStringsScope.read(context).number(speed);
  }

  @override
  void didUpdateWidget(covariant _ExerciseCapsule oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = _speedText();
    if (_speed.text != next) {
      _speed.text = next;
    }
    if (widget.exercise.targetDurationSeconds !=
        oldWidget.exercise.targetDurationSeconds) {
      _duration = widget.exercise.targetDurationSeconds ?? 0;
    }
  }

  @override
  void dispose() {
    _speed.dispose();
    super.dispose();
  }

  void _saveRest(int? seconds) {
    if (seconds == widget.exercise.restSeconds) {
      return;
    }
    widget.onRest(seconds);
  }

  Future<void> _editIntervals(BuildContext context) async {
    final targets = await showExerciseTargets(
      context,
      widget.exercise.exercise,
      intervals: widget.exercise.intervals,
      editing: true,
    );
    if (targets == null) {
      return;
    }
    widget.onIntervals(targets.intervals);
  }

  bool _saveJog() {
    final speed = tryParseKg(_speed.text);
    if (_duration < 1) {
      setState(() => _error = 'Enter a duration.');
      return false;
    }
    if (speed == null) {
      setState(() => _error = 'Enter a speed.');
      return false;
    }
    setState(() => _error = null);
    if (_duration != widget.exercise.targetDurationSeconds ||
        speed != widget.exercise.targetSpeedKmh) {
      widget.onJog(_duration, speed);
    }
    return true;
  }

  void _toggle() {
    if (_expanded &&
        widget.exercise.exercise.kind == ExerciseKind.jogging &&
        !_saveJog()) {
      return;
    }
    setState(() {
      _expanded = !_expanded;
      _error = null;
    });
  }

  Future<void> _editSet(int index) async {
    final sets = [...widget.exercise.plannedSets];
    final edited = await editPlannedSet(
      context,
      sets[index],
      bodyweight: widget.exercise.exercise.isBodyweight,
      timed: widget.exercise.exercise.timed,
    );
    if (edited == null || edited == sets[index]) {
      return;
    }
    sets[index] = edited;
    widget.onSets(sets);
  }

  void _removeSet(int index) {
    final sets = [...widget.exercise.plannedSets]..removeAt(index);
    widget.onSets(sets);
  }

  void _addSet() {
    final sets = widget.exercise.plannedSets;
    final last = sets.lastWhere((set) => set.isWork);
    widget.onSets([...sets, last]);
  }

  /// A drop after the last set, at 80 % of the set it drops from.
  void _addDrop() {
    final sets = widget.exercise.plannedSets;
    final mother = sets.lastWhere((set) => set.isWork);
    widget.onSets([
      ...sets,
      PlannedSet(
        reps: mother.reps,
        weightKg: dropWeight(sets.last.weightKg ?? mother.weightKg ?? 0, 80),
        drop: true,
        dropPercent: 80,
      ),
    ]);
  }

  void _addWarmup() {
    final sets = widget.exercise.plannedSets;
    final first = sets.firstWhere((set) => set.isWork);
    final half = (first.weightKg ?? 0) / 2;
    final warmup = PlannedSet(
      reps: first.reps,
      weightKg: (half / 2.5).round() * 2.5,
      warmup: true,
    );
    // New warm-ups go first: the lightest set opens the exercise.
    widget.onSets([warmup, ...sets]);
  }

  @override
  Widget build(BuildContext context) {
    final exercise = widget.exercise;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = context.s;
    final weight = exercise.exercise.kind == ExerciseKind.strength
        ? _weightText(exercise, s)
        : null;
    return Column(
      key: Key('exercise-capsule-${exercise.exercise.storageKey}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: _expanded,
          child: InkWell(
            onTap: _toggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 0, 10),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: scheme.primaryContainer,
                    foregroundColor: scheme.onPrimaryContainer,
                    child: Text(
                      '${widget.number}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.exerciseName(exercise.exercise),
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        _ExerciseSummary(exercise: exercise),
                      ],
                    ),
                  ),
                  if (weight != null) ...[
                    const SizedBox(width: 8),
                    Text(weight, style: theme.textTheme.titleMedium),
                  ],
                  widget.menu,
                ],
              ),
            ),
          ),
        ),
        if (_expanded) ...[
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: switch (exercise.exercise.kind) {
              ExerciseKind.strength => _strengthBody(context),
              ExerciseKind.jogging => _jogBody(context),
              ExerciseKind.sprinting => _sprintBody(context),
            },
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Text(
                s.text(_error!),
                style: TextStyle(color: scheme.error),
              ),
            ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _strengthBody(BuildContext context) {
    final s = context.s;
    final exercise = widget.exercise;
    final sets = exercise.plannedSets;
    final workingCount = sets.where((set) => set.isWork).length;
    var working = 0;
    var warmups = 0;
    final rows = <Widget>[];
    for (var index = 0; index < sets.length; index++) {
      final set = sets[index];
      if (index > 0) {
        rows.add(
          _RestDivider(
            // A drop follows its set with no rest.
            seconds: set.drop ? 0 : widget.setRestSeconds,
            label: s.text(set.drop ? 'No rest' : 'Rest between sets'),
            dense: true,
          ),
        );
      }
      final label = set.warmup
          ? s.warmupLetter
          : set.drop
          ? s.dropLetter
          : '${++working}';
      if (set.warmup) {
        warmups++;
      }
      rows.add(
        _PlannedSetRow(
          key: Key('planned-set-${exercise.exercise.storageKey}-$index'),
          set: set,
          badge: label,
          timed: exercise.exercise.timed,
          semanticsLabel: set.warmup
              ? s.warmupNumber(warmups)
              : set.drop
              ? s.text('Drop set')
              : s.setNumber(working),
          onEdit: () => _editSet(index),
          onRemove: set.isWork && workingCount <= 1
              ? null
              : () => _removeSet(index),
        ),
      );
    }
    final key = exercise.exercise.storageKey;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: SegmentedButton<bool>(
            key: Key('exercise-mode-$key'),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: false,
                label: Text(s.text('Reps'), key: Key('exercise-reps-$key')),
              ),
              ButtonSegment(
                value: true,
                label: Text(s.text('Time'), key: Key('exercise-time-$key')),
              ),
            ],
            selected: {exercise.exercise.timed},
            onSelectionChanged: (selected) => widget.onTimed(selected.first),
          ),
        ),
        ...rows,
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            TextButton.icon(
              key: Key('add-set-${exercise.exercise.storageKey}'),
              onPressed: _addSet,
              icon: const Icon(Icons.add),
              label: Text(s.text('Add set')),
            ),
            TextButton.icon(
              key: Key('add-warmup-${exercise.exercise.storageKey}'),
              onPressed: _addWarmup,
              icon: const Icon(Icons.local_fire_department_outlined),
              label: Text(s.text('Add warm-up')),
            ),
            TextButton.icon(
              key: Key('add-drop-${exercise.exercise.storageKey}'),
              onPressed: _addDrop,
              icon: const Icon(Icons.south),
              label: Text(s.text('Add drop')),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            _DefaultEquipmentChip(exercise: exercise),
            DurationField(
              label: s.text('Rest'),
              seconds: exercise.restSeconds,
              maxMinutes: restMaxMinutes,
              clearable: true,
              compact: true,
              icon: const StopwatchIcon(),
              onChanged: _saveRest,
            ),
            IncrementField(
              label: s.text('Weight increments'),
              increment: exercise.increment,
              clearable: true,
              compact: true,
              onChanged: widget.onIncrement,
            ),
          ],
        ),
        if (widget.routineVolumeStep != null)
          Row(
            children: [
              Expanded(
                child: _Stepper(
                  label: s.text('Volume step'),
                  value: exercise.volumeStep ?? widget.routineVolumeStep!,
                  onChanged: widget.onVolumeStep,
                ),
              ),
              if (exercise.volumeStep != null)
                TextButton(
                  onPressed: () => widget.onVolumeStep(null),
                  child: Text(s.text('Routine')),
                ),
            ],
          ),
      ],
    );
  }

  Widget _jogBody(BuildContext context) {
    final s = context.s;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DurationField(
          label: s.text('Duration'),
          seconds: _duration == 0 ? null : _duration,
          maxMinutes: jogMaxMinutes,
          onChanged: (seconds) {
            setState(() => _duration = seconds ?? 0);
            _saveJog();
          },
        ),
        const SizedBox(height: 8),
        _TargetField(
          controller: _speed,
          label: s.text('Speed (km/h)'),
          decimal: true,
          onSubmitted: () {
            _saveJog();
          },
        ),
      ],
    );
  }

  Widget _sprintBody(BuildContext context) {
    final s = context.s;
    final exercise = widget.exercise;
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton(
        onPressed: () => _editIntervals(context),
        child: Text(
          exercise.intervals.isEmpty
              ? s.text('Add intervals')
              : s.text('Edit intervals'),
        ),
      ),
    );
  }
}

/// One planned set inside a capsule. Warm-ups wear the warm-up colour.
class _PlannedSetRow extends StatelessWidget {
  const _PlannedSetRow({
    super.key,
    required this.set,
    required this.badge,
    required this.semanticsLabel,
    required this.onEdit,
    required this.onRemove,
    this.timed = false,
  });

  /// Held for time: reps are seconds.
  final bool timed;
  final PlannedSet set;
  final String badge;
  final String semanticsLabel;
  final VoidCallback onEdit;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;
    final s = context.s;
    final weight = set.weightKg == null ? '–' : s.weightWithUnit(set.weightKg!);
    final reps = timed ? '${set.reps} s' : s.repsText(set.reps, set.repsMax);
    return Material(
      color: set.warmup
          ? WarmupPalette.background(brightness)
          : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.tile),
        side: set.warmup
            ? BorderSide(color: WarmupPalette.border(brightness))
            : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.tile),
        onTap: onEdit,
        child: Semantics(
          label: '$semanticsLabel, $weight, $reps',
          button: true,
          excludeSemantics: true,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 4, 0, 4),
            child: Row(
              children: [
                SizedBox(
                  width: 28,
                  child: Text(
                    badge,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: set.warmup
                          ? WarmupPalette.foreground(brightness)
                          : scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    weight,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: set.warmup
                          ? WarmupPalette.foreground(brightness)
                          : null,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    reps,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: set.warmup
                          ? WarmupPalette.foreground(brightness)
                          : null,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: s.text('Remove set'),
                  onPressed: onRemove,
                  icon: const Icon(Icons.close, size: 18),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A rest shown where it happens: between sets or between exercises.
class _RestDivider extends StatelessWidget {
  const _RestDivider({
    required this.seconds,
    required this.label,
    this.dense = false,
  });

  final int seconds;
  final String label;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Semantics(
      label: '$label ${formatDuration(seconds)}',
      excludeSemantics: true,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: dense ? 2 : 10),
        child: Row(
          children: [
            Expanded(child: Divider(color: theme.colorScheme.outlineVariant)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.timer_outlined,
                    size: dense ? 14 : 16,
                    color: muted,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    formatDuration(seconds),
                    style:
                        (dense
                                ? theme.textTheme.labelSmall
                                : theme.textTheme.labelMedium)
                            ?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
            Expanded(child: Divider(color: theme.colorScheme.outlineVariant)),
          ],
        ),
      ),
    );
  }
}

/// Default rests of this workout. Empty uses the routine default.
class _RestDefaults extends StatelessWidget {
  const _RestDefaults({
    required this.setRestSeconds,
    required this.exerciseRestSeconds,
    required this.routineSetRestSeconds,
    required this.routineExerciseRestSeconds,
    required this.onChanged,
  });

  final int? setRestSeconds;
  final int? exerciseRestSeconds;
  final int routineSetRestSeconds;
  final int routineExerciseRestSeconds;
  final void Function(int? setSeconds, int? exerciseSeconds) onChanged;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    Widget row(
      String key,
      String label,
      int? value,
      int fallback,
      ValueChanged<int?> onChanged,
    ) {
      final time = formatDuration(value ?? fallback);
      return ListRow(
        key: Key(key),
        title: s.text(label),
        value: value == null ? '$time, ${s.text('from the routine')}' : time,
        onTap: () async {
          final picked = await showDurationPicker(
            context,
            title: s.text(label),
            initialSeconds: value ?? fallback,
            clearable: value != null,
          );
          if (picked != null) {
            onChanged(picked.cleared ? null : picked.seconds);
          }
        },
      );
    }

    return ListCard(
      children: [
        row(
          'workout-set-rest',
          'Rest between sets',
          setRestSeconds,
          routineSetRestSeconds,
          (seconds) => onChanged(seconds, exerciseRestSeconds),
        ),
        row(
          'workout-exercise-rest',
          'Rest between exercises',
          exerciseRestSeconds,
          routineExerciseRestSeconds,
          (seconds) => onChanged(setRestSeconds, seconds),
        ),
      ],
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.name});

  final String name;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _name = TextEditingController(text: widget.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() => Navigator.pop(context, _name.text.trim());

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return AlertDialog(
      title: Text(s.text('Rename workout')),
      content: TextField(
        key: const Key('workout-name'),
        controller: _name,
        autofocus: true,
        decoration: InputDecoration(labelText: s.text('Name')),
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.text('Cancel')),
        ),
        TextButton(
          key: const Key('workout-name-save'),
          onPressed: _save,
          child: Text(s.text('Save')),
        ),
      ],
    );
  }
}

class _ExerciseSummary extends StatelessWidget {
  const _ExerciseSummary({required this.exercise});

  final WorkoutExerciseDetails exercise;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = context.s;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return switch (exercise.exercise.kind) {
      ExerciseKind.jogging => Text(
        s.jogLine(
          durationSeconds: exercise.targetDurationSeconds,
          speedKmh: exercise.targetSpeedKmh,
        ),
        style: muted,
      ),
      ExerciseKind.sprinting =>
        exercise.intervals.isEmpty
            ? Text(s.text('Add the warm-up and each interval.'), style: muted)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (
                    var index = 0;
                    index < exercise.intervals.length;
                    index++
                  )
                    Text(s.sprintLine(exercise.intervals[index], index)),
                ],
              ),
      ExerciseKind.strength => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_strengthSummary(exercise), style: muted),
          if (exercise.warmupCount > 0 ||
              exercise.restSeconds != null ||
              exercise.increment != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Wrap(
                spacing: 16,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (exercise.warmupCount > 0)
                    _WarmupChip(label: s.warmupCount(exercise.warmupCount)),
                  if (exercise.restSeconds != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const StopwatchIcon(),
                        const SizedBox(width: 8),
                        Text(formatDuration(exercise.restSeconds!)),
                      ],
                    ),
                  if (exercise.increment != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const PlateUpIcon(),
                        const SizedBox(width: 8),
                        Text(context.s.increment(exercise.increment!)),
                      ],
                    ),
                ],
              ),
            ),
        ],
      ),
    };
  }
}

class _WarmupChip extends StatelessWidget {
  const _WarmupChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: WarmupPalette.background(brightness),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: WarmupPalette.foreground(brightness)),
        ),
      ),
    );
  }
}

/// `5 × 5` for identical sets. Sets planned one by one list their reps.
String _strengthSummary(WorkoutExerciseDetails exercise) {
  final working = [
    for (final set in exercise.plannedSets)
      if (!set.warmup) set,
  ];
  if (working.isEmpty) {
    return '';
  }
  final labels = {for (final set in working) repsLabel(set.reps, set.repsMax)};
  final reps = labels.length == 1
      ? labels.single
      : [for (final set in working) repsLabel(set.reps, set.repsMax)].join('/');
  final unit = exercise.exercise.timed ? ' s' : '';
  return '${working.length} × $reps$unit';
}

/// "60 kg", or the span of the working sets. Null when there is no weight.
String? _weightText(WorkoutExerciseDetails exercise, AppStrings s) {
  final weights = [
    for (final set in exercise.plannedSets)
      if (!set.warmup) ?set.weightKg,
  ];
  if (weights.isEmpty) {
    return null;
  }
  final low = weights.reduce((a, b) => a < b ? a : b);
  final high = weights.reduce((a, b) => a > b ? a : b);
  if (exercise.exercise.isBodyweight || exercise.exercise.timed) {
    return high == 0 ? null : s.load(high);
  }
  return low == high
      ? s.weightWithUnit(low)
      : '${s.weight(low)}–${s.weightWithUnit(high)}';
}

class _TargetField extends StatelessWidget {
  const _TargetField({
    required this.controller,
    required this.label,
    required this.onSubmitted,
    this.decimal = false,
  });

  final TextEditingController controller;
  final String label;
  final VoidCallback onSubmitted;
  final bool decimal;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      keyboardType: decimal
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          RegExp(decimal ? r'[0-9.,]' : r'[0-9]'),
        ),
      ],
      onSubmitted: (_) => onSubmitted(),
      onTapOutside: (_) => onSubmitted(),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Row(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 88),
          child: Text(label),
        ),
        IconButton(
          tooltip: s.fewer(label),
          onPressed: value <= 1 ? null : () => onChanged(value - 1),
          icon: const Icon(Icons.remove),
        ),
        SizedBox(width: 24, child: Text('$value', textAlign: TextAlign.center)),
        IconButton(
          tooltip: s.more(label),
          onPressed: () => onChanged(value + 1),
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

/// The equipment item an exercise uses by default. Tap to change it.
class _DefaultEquipmentChip extends ConsumerWidget {
  const _DefaultEquipmentChip({required this.exercise});

  final WorkoutExerciseDetails exercise;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final name = equipmentName(
      ref.watch(equipmentItemsProvider).value,
      exercise.equipmentId,
    );
    return ActionChip(
      key: Key('default-equipment-${exercise.exercise.storageKey}'),
      avatar: const Icon(Icons.precision_manufacturing_outlined, size: 18),
      label: Text(name ?? s.text('Equipment')),
      onPressed: () async {
        final choice = await pickEquipment(
          context,
          ref,
          exercise.exercise,
          current: exercise.equipmentId,
        );
        if (choice == null || choice.id == exercise.equipmentId) {
          return;
        }
        await ref.mutate(
          (repository) =>
              repository.setDefaultEquipment(exercise.id, choice.id),
        );
      },
    );
  }
}

/// The menu of an exercise capsule: superset, ungroup, move, remove.
class _ExerciseMenu extends ConsumerWidget {
  const _ExerciseMenu({
    super.key,
    required this.index,
    required this.exercise,
    required this.canGroup,
    required this.previousInGroup,
  });

  final int index;
  final WorkoutExerciseDetails exercise;
  final bool canGroup;
  final bool previousInGroup;

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function(GymRepository repository) action,
  ) async {
    try {
      await ref.mutate(action);
    } on ArgumentError catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.s.errorMessage(error))));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    return PopupMenuButton<String>(
      key: Key('exercise-menu-$index'),
      tooltip: s.text('More'),
      icon: const Icon(Icons.more_vert),
      onSelected: (value) => _run(context, ref, (repository) {
        return switch (value) {
          'group' => repository.groupWithPrevious(exercise.id),
          'ungroup' => repository.ungroupExercise(exercise.id),
          'up' => repository.moveExercise(exercise.id, -1),
          'remove' => repository.removeExercise(exercise.id),
          _ => repository.moveExercise(exercise.id, 1),
        };
      }),
      itemBuilder: (context) => [
        if (canGroup)
          PopupMenuItem(
            key: Key('exercise-group-$index'),
            value: 'group',
            child: Text(
              s.text(
                previousInGroup
                    ? 'Add to the circuit'
                    : 'Superset with the previous one',
              ),
            ),
          ),
        if (exercise.groupId != null)
          PopupMenuItem(
            key: Key('exercise-ungroup-$index'),
            value: 'ungroup',
            child: Text(s.text('Remove from the group')),
          ),
        PopupMenuItem(
          key: Key('exercise-up-$index'),
          value: 'up',
          child: Text(s.text('Move up')),
        ),
        PopupMenuItem(
          key: Key('exercise-down-$index'),
          value: 'down',
          child: Text(s.text('Move down')),
        ),
        PopupMenuItem(
          key: Key('exercise-remove-$index'),
          value: 'remove',
          child: Text(s.text('Remove exercise')),
        ),
      ],
    );
  }
}

/// The bordered box around a superset or circuit.
class _GroupBox extends StatelessWidget {
  const _GroupBox({
    super.key,
    required this.title,
    required this.restSeconds,
    required this.onRest,
    required this.children,
  });

  final String title;
  final int restSeconds;
  final VoidCallback onRest;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = context.s;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.25),
        border: Border.all(color: scheme.primary, width: 2),
        borderRadius: BorderRadius.circular(AppRadius.tile + 6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text(
                    title,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              TextButton.icon(
                key: const Key('group-rest'),
                onPressed: onRest,
                icon: const Icon(Icons.timer_outlined, size: 16),
                label: Text(formatDuration(restSeconds)),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 4),
            child: Text(
              s.text('Rest after each round'),
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _GroupTag extends StatelessWidget {
  const _GroupTag({required this.tag});

  final String tag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 4, 0, 2),
      child: Text(
        tag,
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _NoRestLine extends StatelessWidget {
  const _NoRestLine({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 0, 0),
      child: Row(
        children: [
          Icon(Icons.south, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            context.s.text('No rest'),
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
