import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/autopilot/autopilot_controller.dart';
import 'package:gym_app/data/equipment_queries.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/day_plan.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/progression.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/screens/session_summary_screen.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/adjust_next_sheet.dart';
import 'package:gym_app/screens/sprint_timer_screen.dart';
import 'package:gym_app/widgets/duration_picker.dart';
import 'package:gym_app/widgets/equipment_picker.dart';
import 'package:gym_app/widgets/exercise_aids.dart';
import 'package:gym_app/widgets/exercise_picker.dart';
import 'package:gym_app/widgets/gym_crowd_sheet.dart';
import 'package:gym_app/widgets/rep_range.dart';
import 'package:gym_app/widgets/strength_set_row.dart';
import 'package:gym_app/widgets/swap_workout.dart';
import 'package:gym_app/widgets/ui.dart';
import 'package:gym_app/widgets/workout_changes.dart';

class LogSessionScreen extends ConsumerStatefulWidget {
  const LogSessionScreen({super.key, this.routineId, this.day});

  final int? routineId;

  /// The day to log, for a past day. Null logs today.
  final DateTime? day;

  @override
  ConsumerState<LogSessionScreen> createState() => _LogSessionScreenState();
}

class _LogSessionScreenState extends ConsumerState<LogSessionScreen> {
  LogFormData? _form;
  TodayView? _unavailable;
  int? _routineId;
  DateTime? _day;
  var _loading = true;
  var _pastDay = false;
  var _saving = false;
  String? _error;
  final _sets = <Exercise, List<_SetDraft>>{};
  final _speeds = <Exercise, TextEditingController>{};
  final _durations = <Exercise, int>{};
  final _completed = <Exercise, List<LoggedInterval>>{};
  final _swapped = <Exercise, Exercise>{};

  /// The order the lifter dragged the exercises into, for this session.
  List<LogExerciseSeed>? _order;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repository = await ref.read(repositoryProvider.future);
    final now = ref.read(clockProvider)();
    final home = await repository.loadHome(now, routineId: widget.routineId);
    final day = widget.day;
    final id = widget.routineId ?? home.routineId;
    final pastDay = day != null && dateOnly(day).isBefore(home.day);
    final form = await repository.loadLogForm(
      now,
      routineId: widget.routineId,
      day: day,
    );
    final unavailable = form != null
        ? null
        : (pastDay && id != null
              ? await repository.loadDay(id, day)
              : home.today);
    if (!mounted) {
      return;
    }
    for (final controller in _speeds.values) {
      controller.dispose();
    }
    _sets.clear();
    _speeds.clear();
    _durations.clear();
    _completed.clear();
    _swapped.clear();
    _order = null;
    if (form != null) {
      for (final exercise in form.exercises) {
        _bindExercise(exercise);
      }
    }
    setState(() {
      _form = form;
      _unavailable = unavailable;
      _routineId = id;
      _day = day == null ? home.day : dateOnly(day);
      _error = null;
      _pastDay = pastDay;
      _loading = false;
    });
  }

  void _bindExercise(LogExerciseSeed exercise) {
    final substitute = exercise.substitute;
    if (substitute != null) {
      _swapped[exercise.exercise] = substitute;
    }
    switch (exercise.exercise.kind) {
      case ExerciseKind.strength:
        _sets[exercise.exercise] = [
          for (final set in exercise.strengthSets)
            _SetDraft.fromSeed(set)
              ..equipmentId = set.done
                  ? set.loggedEquipmentId
                  : exercise.equipmentId,
        ];
      case ExerciseKind.jogging:
        final speed = exercise.speedKmh;
        _speeds[exercise.exercise] = TextEditingController(
          text: speed == null ? '' : context.s.number(speed),
        );
        _durations[exercise.exercise] = exercise.durationSeconds ?? 0;
      case ExerciseKind.sprinting:
        final completed = exercise.completed;
        if (completed != null) {
          _completed[exercise.exercise] = completed;
        }
    }
  }

  Future<void> _openTimer(LogExerciseSeed exercise) async {
    if (exercise.plan.isEmpty) {
      return;
    }
    final result = await Navigator.of(context).push<List<LoggedInterval>>(
      MaterialPageRoute<List<LoggedInterval>>(
        builder: (context) => SprintTimerScreen(intervals: exercise.plan),
      ),
    );
    if (!mounted || result == null) {
      return;
    }
    setState(() {
      _completed[exercise.exercise] = result;
      _error = null;
    });
  }

  @override
  void dispose() {
    for (final controller in _speeds.values) {
      controller.dispose();
    }
    super.dispose();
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

  Future<void> _save() async {
    final form = _form;
    if (form == null || _saving) {
      return;
    }
    final lifts = <LoggedLift>[];
    for (final exercise in form.exercises) {
      if (exercise.exercise.kind == ExerciseKind.strength) {
        continue;
      }
      final lift = _readLift(exercise);
      if (lift == null) {
        return;
      }
      lifts.add(lift);
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.mutate(
        (repository) => repository.saveLifts(
          routineId: form.routineId,
          loggedOn: form.day,
          workoutId: form.workoutId,
          trainingSlotId: form.trainingSlotId,
          lifts: lifts,
        ),
      );
    } on ArgumentError catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _saving = false;
        _error = context.s.errorMessage(error);
      });
      return;
    }
    if (!mounted) {
      return;
    }
    context.pop();
  }

  /// Stamps the end of a workout logged live and opens its summary.
  Future<void> _finishLog(LogFormData form) async {
    if (!_pastDay) {
      await ref.mutate(
        (repository) => repository.finishSession(
          routineId: form.routineId,
          loggedOn: form.day,
          at: ref.read(clockProvider)(),
        ),
      );
      if (!mounted) {
        return;
      }
      await askAndSaveGymCrowd(context, ref, form.routineId, form.day);
    }
    if (!mounted) {
      return;
    }
    context.pushReplacement(summaryPath(form.routineId, form.day));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const SizedBox.shrink();
    }
    final form = _form;
    if (form == null) {
      final id = _routineId;
      final day = _day;
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.s.todayMessage(_unavailable)),
            // A rest day, planned or swapped, can take a workout instead.
            if (_unavailable is TodayRest && id != null && day != null) ...[
              const SizedBox(height: 12),
              SwapWorkoutButton(routineId: id, day: day, onSwapped: _load),
            ],
          ],
        ),
      );
    }
    final theme = Theme.of(context);
    final s = context.s;
    final needsSave = form.exercises.any(
      (exercise) => exercise.exercise.kind != ExerciseKind.strength,
    );
    final hasStrength = form.exercises.any(
      (exercise) => exercise.exercise.kind == ExerciseKind.strength,
    );
    final drafts = [for (final sets in _sets.values) ...sets];
    final done = drafts.where((draft) => draft.done).length;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: PageHeading(
                        eyebrow: s.longDate(form.day),
                        title: s.workoutName(form.workoutName),
                      ),
                    ),
                    if (hasStrength) ...[
                      const SizedBox(width: 12),
                      FilledButton.tonalIcon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 44),
                          textStyle: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onPressed: () {
                          final id = widget.routineId;
                          final path = id == null
                              ? '/autopilot'
                              : '/routines/$id/autopilot';
                          context.push(
                            _pastDay
                                ? '$path?day=${formatIsoDate(form.day)}'
                                : path,
                          );
                        },
                        icon: const Icon(Icons.play_arrow_rounded, size: 20),
                        label: Text(s.text('Train')),
                      ),
                    ],
                  ],
                ),
                Row(
                  children: [
                    SwapWorkoutButton(
                      routineId: form.routineId,
                      day: form.day,
                      onSwapped: _load,
                    ),
                    const Spacer(),
                    if (hasStrength) ...[
                      IconButton(
                        key: const Key('log-undo'),
                        tooltip: s.text('Undo last change'),
                        onPressed:
                            !(ref
                                    .watch(
                                      dayHasChangesProvider((
                                        routineId: form.routineId,
                                        iso: formatIsoDate(form.day),
                                      )),
                                    )
                                    .value ??
                                false)
                            ? null
                            : () => _undo(form),
                        icon: const Icon(Icons.undo),
                      ),
                      IconButton(
                        key: const Key('log-history'),
                        tooltip: s.text('Changes today'),
                        onPressed:
                            !(ref
                                    .watch(
                                      dayHasChangesProvider((
                                        routineId: form.routineId,
                                        iso: formatIsoDate(form.day),
                                      )),
                                    )
                                    .value ??
                                false)
                            ? null
                            : () => _history(form),
                        icon: const Icon(Icons.history),
                      ),
                    ],
                  ],
                ),
                if (_pastDay) ...[
                  const SizedBox(height: 8),
                  Text(
                    s.text(
                      'Past day. The next sessions follow what you log here, '
                      'unless they are already logged.',
                    ),
                    key: const Key('past-day-note'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (drafts.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            value: done / drafts.length,
                            minHeight: 6,
                            backgroundColor:
                                theme.colorScheme.surfaceContainerHighest,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        s.setsDone(done, drafts.length),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                // Drag the handle of a card to do that exercise earlier or
                // later in this session.
                ReorderableListView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  buildDefaultDragHandles: false,
                  onReorderItem: _reorder,
                  children: [
                    for (final (position, exercise) in _ordered(form).indexed)
                      Padding(
                        key: ValueKey(exercise.exercise),
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ExerciseLogCard(
                          title: s.exerciseName(_currentExercise(exercise)),
                          onTitle: () => openExerciseHistory(
                            context,
                            _currentExercise(exercise),
                          ),
                          caption: null,
                          complete: _complete(exercise),
                          onSwap:
                              exercise.exercise.kind == ExerciseKind.strength
                              ? () => _changeExercise(form, exercise)
                              : null,
                          dragHandle: ReorderableDragStartListener(
                            key: Key('reorder-${exercise.exercise.storageKey}'),
                            index: position,
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Icon(
                                Icons.drag_indicator,
                                semanticLabel: s.text('Move'),
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          children: _fields(form, exercise),
                        ),
                      ),
                  ],
                ),
                if (hasStrength) ...[
                  Center(
                    child: TextButton.icon(
                      key: const Key('log-add-exercise'),
                      onPressed: () => _addExercise(form),
                      icon: const Icon(Icons.playlist_add),
                      label: Text(s.text('Add exercise')),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                if (hasStrength && done > 0) ...[
                  Center(
                    child: OutlinedButton.icon(
                      key: const Key('adjust-next'),
                      onPressed: () => _adjustNext(form),
                      icon: const Icon(Icons.tune),
                      label: Text(s.text('Adjust next time')),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (hasStrength)
                  Text(
                    s.text('Tap a set to mark it done. Long-press to edit it.'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    s.text(_error!),
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (!needsSave && hasStrength && done > 0)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('log-finish'),
                  onPressed: () => _finishLog(form),
                  child: Text(s.text('Finish workout')),
                ),
              ),
            ),
          ),
        if (needsSave)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(
                    form.updating ? s.text('Update session') : s.text('Save'),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  List<LogExerciseSeed> _ordered(LogFormData form) =>
      _order ??= [...form.exercises];

  void _reorder(int from, int to) {
    setState(() {
      final order = _order!;
      order.insert(to, order.removeAt(from));
    });
  }

  bool _complete(LogExerciseSeed exercise) {
    return switch (exercise.exercise.kind) {
      ExerciseKind.strength =>
        (_sets[exercise.exercise] ?? const []).isNotEmpty &&
            _sets[exercise.exercise]!.every((draft) => draft.done),
      ExerciseKind.sprinting => _completed[exercise.exercise] != null,
      ExerciseKind.jogging => false,
    };
  }

  Exercise _currentExercise(LogExerciseSeed exercise) {
    return _swapped[exercise.exercise] ?? exercise.exercise;
  }

  Future<void> _changeExercise(LogFormData form, LogExerciseSeed seed) async {
    final taken = {
      for (final exercise in form.exercises) _currentExercise(exercise),
    };
    final from = _currentExercise(seed);
    taken.remove(from);
    final catalog = await ref.read(exerciseCatalogProvider.future);
    if (!mounted) {
      return;
    }
    final options = [
      for (final exercise in catalog)
        if (exercise.kind == seed.exercise.kind && !taken.contains(exercise))
          exercise,
    ];
    final picked = await showExercisePicker(
      context,
      options,
      title: context.s.exerciseName(from),
      initialGroup: from.muscleGroup,
    );
    if (!mounted || picked == null || picked == from) {
      return;
    }
    final toRoutine = await confirmSwap(context, from, picked);
    if (!mounted || toRoutine == null) {
      return;
    }
    await _restructure(
      form,
      'Swapped exercise',
      picked,
      (plan) {
        final at = _entryOf(plan, from);
        final entry = plan[at];
        final drafts = _sets[seed.exercise] ?? const <_SetDraft>[];
        // Sets already logged stay with the old exercise; the rest go to
        // the new one.
        final kept = drafts.lastIndexWhere((draft) => draft.done) + 1;
        if (kept == 0) {
          plan[at] = entry.copyWith(exercise: picked);
          return;
        }
        if (kept >= entry.sets.length) {
          return;
        }
        plan
          ..[at] = entry.copyWith(sets: entry.sets.sublist(0, kept))
          ..insert(
            at + 1,
            DayPlanExercise(
              exercise: picked,
              origin: entry.origin,
              groupId: entry.groupId,
              sets: entry.sets.sublist(kept),
            ),
          );
      },
      routine: toRoutine
          ? (repository) => repository.replaceWorkoutExercise(
              workoutId: form.workoutId,
              from: from,
              to: picked,
            )
          : null,
    );
  }

  /// The day's plan as the log shows it now, pending edits included.
  List<DayPlanExercise> _planFromDrafts(LogFormData form) {
    return [
      for (final seed in _ordered(form))
        DayPlanExercise(
          exercise: _currentExercise(seed),
          origin: seed.origin,
          groupId: seed.groupId,
          sets: [
            for (final draft in _sets[seed.exercise] ?? const <_SetDraft>[])
              PlannedSet(
                reps: draft.done ? draft.placeholderReps : draft.displayReps,
                repsMax: draft.warmup || draft.drop ? null : draft.range?.max,
                weightKg: draft.done ? draft.placeholderKg : draft.displayKg,
                warmup: draft.warmup,
                drop: draft.drop,
              ),
          ],
        ),
    ];
  }

  int _entryOf(List<DayPlanExercise> plan, Exercise exercise) =>
      plan.indexWhere((entry) => entry.exercise == exercise);

  /// Changes the structure of the day: [change] edits the plan, which is
  /// saved with [before] run against the log first and [routine] against
  /// the routine after, as one change of the day's history. Then the log
  /// and Train reload.
  Future<void> _restructure(
    LogFormData form,
    String label,
    Exercise? exercise,
    void Function(List<DayPlanExercise> plan) change, {
    Future<void> Function(GymRepository repository)? before,
    Future<void> Function(GymRepository repository)? routine,
  }) async {
    final plan = _planFromDrafts(form);
    change(plan);
    try {
      await ref.mutate(
        (repository) => repository.recordDayChange(
          routineId: form.routineId,
          day: form.day,
          label: label,
          exercise: exercise,
          action: () async {
            await before?.call(repository);
            await repository.saveDayPlan(
              routineId: form.routineId,
              day: form.day,
              workoutId: form.workoutId,
              plan: plan,
            );
            await routine?.call(repository);
          },
        ),
      );
    } on ArgumentError catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _error = context.s.errorMessage(error));
      return;
    }
    await _afterChange();
  }

  /// Reloads the log and the running workout after a change.
  Future<void> _afterChange() async {
    await ref.read(autopilotProvider.notifier).reload();
    if (mounted) {
      await _load();
    }
  }

  /// Runs [action] as one change of the day's history.
  Future<void> _record(
    LogFormData form,
    String label,
    Exercise exercise,
    Future<void> Function(GymRepository repository) action,
  ) {
    return ref.mutate(
      (repository) => repository.recordDayChange(
        routineId: form.routineId,
        day: form.day,
        label: label,
        exercise: exercise,
        action: () => action(repository),
      ),
    );
  }

  /// The equipment item of the exercise: of its last set that has one.
  int? _equipmentOf(LogExerciseSeed seed) {
    final drafts = _sets[seed.exercise] ?? const <_SetDraft>[];
    for (final draft in drafts.reversed) {
      if (draft.equipmentId != null) {
        return draft.equipmentId;
      }
    }
    return null;
  }

  /// Changes the equipment of every set of [seed]. Open sets take their
  /// weight from the last time with that item.
  Future<void> _pickEquipment(LogFormData form, LogExerciseSeed seed) async {
    final exercise = _currentExercise(seed);
    final current = _equipmentOf(seed);
    final choice = await pickEquipment(
      context,
      ref,
      exercise,
      current: current,
    );
    if (choice == null || !mounted || choice.id == current) {
      return;
    }
    final id = choice.id;
    final repository = await ref.read(repositoryProvider.future);
    final weight = id == null
        ? null
        : await repository.lastWeightWith(
            exercise,
            id,
            beforeIso: formatIsoDate(form.day),
          );
    if (!mounted) {
      return;
    }
    setState(() {
      for (final draft in _sets[seed.exercise] ?? const <_SetDraft>[]) {
        draft.equipmentId = id;
        if (weight != null && !draft.done && !draft.warmup && !draft.drop) {
          draft
            ..weight = weight
            ..edited = true;
        }
      }
    });
    await _record(
      form,
      'Changed equipment',
      exercise,
      (repository) => repository.setLoggedEquipment(
        routineId: form.routineId,
        loggedOn: form.day,
        exercise: exercise,
        id: id,
      ),
    );
  }

  Future<void> _addSet(LogFormData form, LogExerciseSeed seed) async {
    final exercise = _currentExercise(seed);
    final kind = await askSetKind(context, exercise);
    if (!mounted || kind == null) {
      return;
    }
    final warmup = kind == AddedSetKind.warmup;
    final drop = kind == AddedSetKind.drop;
    final drafts = _sets[seed.exercise] ?? const <_SetDraft>[];
    final like = drafts.lastWhere(
      (draft) => draft.warmup == warmup,
      orElse: () => drafts.isEmpty ? _SetDraft.empty() : drafts.last,
    );
    final edited = await editStrengthSet(
      context,
      weightKg: warmup && !like.warmup
          ? (like.displayKg / 2 / 2.5).round() * 2.5
          : drop
          ? dropWeight(drafts.isEmpty ? 0 : drafts.last.displayKg, 80)
          : like.displayKg,
      reps: like.displayReps,
      title: warmup
          ? 'Add warm-up'
          : drop
          ? 'Add drop'
          : 'Add set',
      exercise: exercise,
    );
    if (!mounted || edited == null) {
      return;
    }
    final at = warmup
        ? drafts.where((draft) => draft.warmup).length
        : drafts.length;
    await _restructure(
      form,
      warmup
          ? 'Added warm-up'
          : drop
          ? 'Added drop'
          : 'Added set',
      exercise,
      (plan) {
        final entry = _entryOf(plan, exercise);
        plan[entry] = plan[entry].copyWith(
          sets: [...plan[entry].sets]
            ..insert(
              at,
              PlannedSet(
                reps: edited.reps,
                repsMax: warmup || drop ? null : like.range?.max,
                weightKg: edited.weightKg,
                warmup: warmup,
                drop: drop,
              ),
            ),
        );
      },
      before: warmup
          ? (repository) => repository.openSetSlot(
              routineId: form.routineId,
              loggedOn: form.day,
              exercise: exercise,
              setIndex: at,
            )
          : null,
    );
  }

  Future<void> _addExercise(LogFormData form) async {
    final taken = {
      for (final exercise in form.exercises) _currentExercise(exercise),
    };
    final catalog = await ref.read(exerciseCatalogProvider.future);
    if (!mounted) {
      return;
    }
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
      askPlace: false,
    );
    if (!mounted || added == null) {
      return;
    }
    await _restructure(
      form,
      'Added exercise',
      picked,
      (plan) => plan.add(
        DayPlanExercise(
          exercise: picked,
          origin: null,
          sets: [
            for (var index = 0; index < added.sets; index++)
              PlannedSet(reps: added.reps, weightKg: added.weightKg),
          ],
        ),
      ),
      routine: added.toRoutine
          ? (repository) => repository.addExercise(
              workoutId: form.workoutId,
              exercise: picked,
              sets: added.sets,
              reps: added.reps,
              targetWeightKg: added.weightKg,
            )
          : null,
    );
  }

  Future<void> _undo(LogFormData form, {int? id}) async {
    final repository = await ref.read(repositoryProvider.future);
    final undone = await repository.undoDayChange(
      routineId: form.routineId,
      day: form.day,
      id: id,
    );
    ref.read(dataRevisionProvider.notifier).bump();
    await _afterChange();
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

  Future<void> _history(LogFormData form) async {
    final repository = await ref.read(repositoryProvider.future);
    final changes = await repository.dayHistory(form.routineId, form.day);
    if (!mounted) {
      return;
    }
    final picked = await showDayHistory(context, changes);
    if (!mounted || picked == null) {
      return;
    }
    await _undo(form, id: picked.id);
  }

  /// Turns a done work set into a warm-up, or back. A done work set asks
  /// whether to keep the planned number of work sets.
  Future<void> _toggleWarmup(
    LogFormData form,
    LogExerciseSeed seed,
    int index,
  ) async {
    final drafts = _sets[seed.exercise]!;
    final draft = drafts[index];
    final exercise = _currentExercise(seed);
    var keep = false;
    if (!draft.warmup) {
      final choice = await askWarmupChoice(
        context,
        drafts.where((other) => !other.warmup).length,
      );
      if (!mounted || choice == null) {
        return;
      }
      keep = choice == WarmupChoice.keepWorkSets;
    }
    await _restructure(
      form,
      draft.warmup ? 'Marked as work set' : 'Marked as warm-up',
      exercise,
      (plan) {
        final entry = _entryOf(plan, exercise);
        final sets = [...plan[entry].sets];
        final set = sets[index].copyWith(warmup: !draft.warmup);
        sets[index] = set;
        if (keep) {
          final work = sets.lastWhere(
            (other) => !other.warmup,
            orElse: () => set,
          );
          sets.add(
            work.copyWith(warmup: false, weightKg: () => draft.displayKg),
          );
        }
        plan[entry] = plan[entry].copyWith(sets: sets);
      },
      before: draft.done
          ? (repository) => repository.setLoggedWarmup(
              routineId: form.routineId,
              loggedOn: form.day,
              exercise: exercise,
              setIndex: index,
              warmup: !draft.warmup,
            )
          : null,
    );
  }

  Future<void> _editSet(
    LogFormData form,
    LogExerciseSeed seed,
    int index,
  ) async {
    final drafts = _sets[seed.exercise]!;
    final draft = drafts[index];
    // Later sets of the same kind, still to do, can take the new weight.
    final following = [
      for (final other in drafts.skip(index + 1))
        if (other.warmup == draft.warmup && !other.done) other,
    ];
    final edited = await editStrengthSet(
      context,
      weightKg: draft.displayKg,
      reps: draft.displayReps,
      rpe: draft.rpe,
      askRpe: ref.read(advancedModeProvider).value ?? false,
      following: following.length,
      canDelete: true,
      showPlates: _currentExercise(seed).equipment == Equipment.barbell,
      exercise: _currentExercise(seed),
      warmup: draft.warmup,
    );
    if (!mounted || edited == null) {
      return;
    }
    if (edited.deleted) {
      await _deleteSet(form, seed, index);
      return;
    }
    if (edited.toggledWarmup) {
      await _toggleWarmup(form, seed, index);
      return;
    }
    setState(() {
      if (edited.applyToFollowing) {
        for (final other in following) {
          other
            ..weight = edited.weightKg
            ..reps = edited.reps
            ..edited = true;
        }
      }
      draft.weight = edited.weightKg;
      draft.reps = edited.reps;
      draft.rpe = edited.rpe;
      draft.edited = true;
      _error = null;
    });
    if (draft.done) {
      await _saveSet(form, seed, index);
    }
  }

  /// Moves a set to another place among the exercise's sets, with its log.
  Future<void> _moveSet(
    LogFormData form,
    LogExerciseSeed seed,
    int from,
    int to,
  ) async {
    final exercise = _currentExercise(seed);
    await _restructure(
      form,
      'Moved set',
      exercise,
      (plan) {
        final entry = _entryOf(plan, exercise);
        final sets = [...plan[entry].sets];
        sets.insert(to, sets.removeAt(from));
        plan[entry] = plan[entry].copyWith(sets: sets);
      },
      before: (repository) => repository.moveStrengthSet(
        routineId: form.routineId,
        loggedOn: form.day,
        exercise: exercise,
        from: from,
        to: to,
      ),
    );
  }

  /// Removes the set from this session. Logged sets after it move up.
  Future<void> _deleteSet(
    LogFormData form,
    LogExerciseSeed seed,
    int index,
  ) async {
    final exercise = _currentExercise(seed);
    await _restructure(
      form,
      'Removed set',
      exercise,
      (plan) {
        final entry = _entryOf(plan, exercise);
        plan[entry] = plan[entry].copyWith(
          sets: [...plan[entry].sets]..removeAt(index),
        );
      },
      before: (repository) => repository.deleteStrengthSet(
        routineId: form.routineId,
        loggedOn: form.day,
        exercise: exercise,
        setIndex: index,
      ),
    );
  }

  Future<void> _toggleSet(
    LogFormData form,
    LogExerciseSeed seed,
    int index,
  ) async {
    final draft = _sets[seed.exercise]![index];
    if (draft.done) {
      try {
        await _record(
          form,
          'Cleared set',
          _currentExercise(seed),
          (repository) => repository.clearStrengthSet(
            routineId: form.routineId,
            loggedOn: form.day,
            exercise: _currentExercise(seed),
            setIndex: index,
          ),
        );
      } on ArgumentError catch (error) {
        if (!mounted) {
          return;
        }
        setState(() => _error = context.s.errorMessage(error));
        return;
      }
      if (!mounted) {
        return;
      }
      setState(() {
        draft.done = false;
        _error = null;
      });
      await ref.read(autopilotProvider.notifier).reload();
      return;
    }
    final range = draft.range;
    if (range != null && !_currentExercise(seed).timed) {
      // A rep range asks how many reps it took before ticking it off.
      final s = context.s;
      final reps = await pickRangeReps(
        context,
        title:
            '${s.setNumber(index + 1)} · ${s.exerciseName(_currentExercise(seed))}',
        range: range,
        reps: draft.displayReps,
        saveLabel: (reps) =>
            '${s.text('Save')} · ${strengthSetLabel(draft.displayKg, reps, exercise: _currentExercise(seed), strings: s)}',
      );
      if (!mounted || reps == null) {
        return;
      }
      setState(() {
        draft.reps = reps;
        draft.edited = true;
      });
    }
    await _saveSet(form, seed, index);
  }

  Future<void> _saveSet(
    LogFormData form,
    LogExerciseSeed seed,
    int index,
  ) async {
    final draft = _sets[seed.exercise]![index];
    try {
      await _record(
        form,
        draft.done ? 'Edited set' : 'Logged set',
        _currentExercise(seed),
        (repository) => repository.saveStrengthSet(
          routineId: form.routineId,
          loggedOn: form.day,
          workoutId: form.workoutId,
          trainingSlotId: form.trainingSlotId,
          exercise: _currentExercise(seed),
          targetReps: seed.targetReps,
          setIndex: index,
          weightKg: draft.displayKg,
          reps: draft.displayReps,
          rpe: draft.rpe,
          warmup: draft.warmup,
          drop: draft.drop,
          range: draft.range,
          completedAt: _pastDay ? null : ref.read(clockProvider)(),
          equipmentId: draft.equipmentId,
        ),
      );
    } on ArgumentError catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _error = context.s.errorMessage(error));
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() {
      draft.done = true;
      draft.weight ??= draft.placeholderKg;
      draft.reps ??= draft.placeholderReps;
      _error = null;
    });
    await ref.read(autopilotProvider.notifier).reload();
  }

  LoggedLift? _readLift(LogExerciseSeed exercise) {
    switch (exercise.exercise.kind) {
      case ExerciseKind.strength:
        return null;
      case ExerciseKind.jogging:
        final duration = _durations[exercise.exercise] ?? 0;
        final speed = tryParseKg(_speeds[exercise.exercise]!.text);
        if (duration <= 0) {
          setState(() => _error = 'Enter a duration.');
          return null;
        }
        if (speed == null) {
          setState(() => _error = 'Enter a speed.');
          return null;
        }
        return LoggedLift(
          exercise: exercise.exercise,
          weightKg: 0,
          reps: const [],
          targetReps: exercise.targetReps,
          speedKmh: speed,
          durationSeconds: duration,
        );
      case ExerciseKind.sprinting:
        if (exercise.plan.isEmpty) {
          setState(() => _error = 'Add sprint intervals in the workout.');
          return null;
        }
        final intervals = _completed[exercise.exercise];
        if (intervals == null || intervals.isEmpty) {
          setState(() => _error = 'Run the sprint timer.');
          return null;
        }
        return LoggedLift(
          exercise: exercise.exercise,
          weightKg: 0,
          reps: const [],
          targetReps: exercise.targetReps,
          intervals: intervals,
        );
    }
  }

  List<Widget> _fields(LogFormData form, LogExerciseSeed exercise) {
    final s = context.s;
    switch (exercise.exercise.kind) {
      case ExerciseKind.strength:
        final drafts = _sets[exercise.exercise] ?? const <_SetDraft>[];
        final records =
            ref
                .watch(
                  sessionRecordsProvider((
                    routineId: form.routineId,
                    iso: formatIsoDate(form.day),
                  )),
                )
                .value?[_currentExercise(exercise)] ??
            const <int>{};
        return [
          SetPillGrid(
            onMove: (from, to) => _moveSet(form, exercise, from, to),
            onEdit: (index) => _editSet(form, exercise, index),
            children: [
              for (var index = 0; index < drafts.length; index++)
                SetPill(
                  key: Key('set-${exercise.exercise.storageKey}-$index'),
                  setIndex: index,
                  kg: drafts[index].displayKg,
                  reps: drafts[index].displayReps,
                  targetReps: drafts[index].placeholderReps,
                  warmup: drafts[index].warmup,
                  drop: drafts[index].drop,
                  placeholder: !drafts[index].edited && !drafts[index].done,
                  overridden: drafts[index].overridden,
                  done: drafts[index].done,
                  record: drafts[index].done && records.contains(index),
                  onEdit: () => _editSet(form, exercise, index),
                  editOnLongPress: false,
                  onToggle: () => _toggleSet(form, exercise, index),
                  exercise: _currentExercise(exercise),
                  range: _currentExercise(exercise).timed
                      ? null
                      : drafts[index].range,
                ),
            ],
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton.icon(
                  key: Key('log-add-set-${exercise.exercise.storageKey}'),
                  onPressed: () => _addSet(form, exercise),
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(s.text('Add set')),
                ),
                TextButton.icon(
                  key: Key('log-equipment-${exercise.exercise.storageKey}'),
                  onPressed: () => _pickEquipment(form, exercise),
                  icon: const Icon(
                    Icons.precision_manufacturing_outlined,
                    size: 18,
                  ),
                  label: Text(
                    equipmentName(
                          ref.watch(equipmentItemsProvider).value,
                          _equipmentOf(exercise),
                        ) ??
                        s.text('Equipment'),
                  ),
                ),
              ],
            ),
          ),
          LastTimeCard(
            day: form.day,
            exercise: _currentExercise(exercise),
            targetReps: exercise.targetReps,
            equipmentId: _equipmentOf(exercise),
          ),
          ExerciseNotes(
            routineId: form.routineId,
            workoutId: form.workoutId,
            day: form.day,
            exercise: _currentExercise(exercise),
          ),
        ];
      case ExerciseKind.jogging:
        return [
          DurationField(
            label: s.text('Duration'),
            seconds: (_durations[exercise.exercise] ?? 0) == 0
                ? null
                : _durations[exercise.exercise],
            maxMinutes: jogMaxMinutes,
            onChanged: (seconds) {
              setState(() => _durations[exercise.exercise] = seconds ?? 0);
            },
          ),
          const SizedBox(height: 8),
          _numberField(
            controller: _speeds[exercise.exercise]!,
            label: s.text('Speed (km/h)'),
            decimal: true,
          ),
          const SizedBox(height: 8),
        ];
      case ExerciseKind.sprinting:
        final done = _completed[exercise.exercise] != null;
        return [
          if (exercise.plan.isEmpty)
            Text(
              s.text('Add sprint intervals in the workout.'),
              textAlign: TextAlign.center,
            )
          else
            for (var index = 0; index < exercise.plan.length; index++)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  s.sprintLine(exercise.plan[index], index),
                  textAlign: TextAlign.center,
                ),
              ),
          if (done)
            Text(s.text('Sprint complete.'), textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.center,
            child: exercise.plan.isEmpty
                ? const SizedBox.shrink()
                : FilledButton(
                    onPressed: () => _openTimer(exercise),
                    child: Text(done ? s.text('Run again') : s.text('Start')),
                  ),
          ),
          const SizedBox(height: 8),
        ];
    }
  }
}

Widget _numberField({
  required TextEditingController controller,
  required String label,
  bool decimal = false,
}) {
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
      FilteringTextInputFormatter.allow(RegExp(decimal ? r'[0-9.,]' : r'[0-9]')),
    ],
  );
}

class _SetDraft {
  _SetDraft.empty()
    : placeholderKg = 0,
      placeholderReps = 5,
      range = null,
      warmup = false,
      drop = false,
      done = false,
      edited = false;

  _SetDraft.fromSeed(StrengthSet set)
    : placeholderKg = set.placeholderKg,
      placeholderReps = set.placeholderReps,
      range = set.range,
      warmup = set.warmup,
      drop = set.drop,
      weight = set.loggedKg,
      reps = set.loggedReps,
      rpe = set.loggedRpe,
      done = set.done,
      edited = set.done;

  final double placeholderKg;
  final int placeholderReps;

  /// The rep range to aim at. Null for a fixed rep count and warm-ups.
  final RepRange? range;
  final bool warmup;

  /// Dropped from the set before it.
  final bool drop;
  double? weight;
  int? reps;
  double? rpe;
  bool done;
  bool edited;

  /// Equipment item the set is done with.
  int? equipmentId;

  double get displayKg => weight ?? placeholderKg;
  int get displayReps => reps ?? placeholderReps;

  bool get overridden =>
      (edited || done) &&
      isOverride(
        kg: displayKg,
        reps: displayReps,
        suggestedKg: placeholderKg,
        suggestedReps: placeholderReps,
        range: range,
      );
}

class _ExerciseLogCard extends StatelessWidget {
  const _ExerciseLogCard({
    required this.title,
    this.onTitle,
    required this.caption,
    required this.complete,
    required this.onSwap,
    required this.children,
    this.dragHandle,
  });

  /// Grip to drag the card to another place.
  final Widget? dragHandle;

  final String title;

  /// Opens the exercise history.
  final VoidCallback? onTitle;
  final String? caption;
  final bool complete;
  final VoidCallback? onSwap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ?dragHandle,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: onTitle,
                        child: Text(title, style: theme.textTheme.titleMedium),
                      ),
                      if (caption != null)
                        Text(
                          caption!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                if (complete)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(
                      Icons.check_circle,
                      color: scheme.primary,
                      semanticLabel: context.s.text('Done'),
                    ),
                  ),
                if (onSwap != null)
                  IconButton(
                    tooltip: context.s.text('Swap exercise'),
                    onPressed: onSwap,
                    style: IconButton.styleFrom(
                      backgroundColor: scheme.surfaceContainerHigh,
                    ),
                    icon: const Icon(Icons.swap_horiz, size: 20),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }
}
