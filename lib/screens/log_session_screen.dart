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
import 'package:gym_app/l10n/train_strings.dart';
import 'package:gym_app/screens/session_summary_screen.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/adjust_next_sheet.dart';
import 'package:gym_app/screens/sprint_timer_screen.dart';
import 'package:gym_app/widgets/duration_picker.dart';
import 'package:gym_app/widgets/equipment_picker.dart';
import 'package:gym_app/widgets/exercise_aids.dart';
import 'package:gym_app/widgets/exercise_picker.dart';
import 'package:gym_app/widgets/gym_crowd_sheet.dart';
import 'package:gym_app/theme.dart';
import 'package:gym_app/widgets/rep_range.dart';
import 'package:gym_app/widgets/screen_bar.dart';
import 'package:gym_app/widgets/strength_set_row.dart';
import 'package:gym_app/widgets/swap_workout.dart';
import 'package:gym_app/widgets/tool_row.dart';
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

  /// The exercise shown with its sets; the others are one line.
  Exercise? _open;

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
      // A reload keeps the open exercise, unless a swap or a delete took it.
      if (form != null &&
          !form.exercises.any((exercise) => exercise.exercise == _open)) {
        _open = _nextOpen(form.exercises);
      }
      _form = form;
      _unavailable = unavailable;
      _routineId = id;
      _day = day == null ? home.day : dateOnly(day);
      _error = null;
      _pastDay = pastDay;
      _loading = false;
    });
  }

  /// The first exercise with something left to do.
  Exercise? _nextOpen(List<LogExerciseSeed> exercises) =>
      exercises.where((exercise) => !_complete(exercise)).firstOrNull?.exercise;

  /// Once every set of the open exercise is done, the next one opens.
  void _advance(LogFormData form, LogExerciseSeed seed) {
    if (_open != seed.exercise || !_complete(seed)) {
      return;
    }
    final order = _ordered(form);
    final at = order.indexOf(seed) + 1;
    final next = _nextOpen([...order.skip(at), ...order.take(at)]);
    if (next != null) {
      setState(() => _open = next);
    }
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
        setState(() => _open = exercise.exercise);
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
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScreenBar(title: context.s.text('Log session')),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(context.s.todayMessage(_unavailable)),
                  // A rest day, planned or swapped, can take a workout
                  // instead.
                  if (_unavailable is TodayRest &&
                      id != null &&
                      day != null) ...[
                    const SizedBox(height: 12),
                    SwapWorkoutButton(
                      routineId: id,
                      day: day,
                      onSwapped: _load,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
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
    final hasChanges =
        ref
            .watch(
              dayHasChangesProvider((
                routineId: form.routineId,
                iso: formatIsoDate(form.day),
              )),
            )
            .value ??
        false;
    return Column(
      children: [
        ScreenBar(
          title: s.workoutName(form.workoutName),
          subtitle: Text(
            '${s.text('Log session')} · ${s.dayAndMonth(form.day)}',
          ),
          actions: [
            if (hasStrength)
              IconButton(
                key: const Key('log-undo'),
                tooltip: s.text('Undo last change'),
                onPressed: hasChanges ? () => _undo(form) : null,
                icon: const Icon(Icons.undo),
              ),
            _menu(form, hasStrength, hasChanges, done),
          ],
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_pastDay) ...[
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
                const SizedBox(height: 16),
                // Drag the handle of the open card, or press and hold
                // another one, to do that exercise earlier or later in this
                // session.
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
                        child: exercise.exercise == _open
                            ? _openCard(form, exercise, position)
                            : ReorderableDelayedDragStartListener(
                                index: position,
                                child: _ClosedCard(
                                  key: Key(
                                    'log-open-${exercise.exercise.storageKey}',
                                  ),
                                  title: s.exerciseName(
                                    _currentExercise(exercise),
                                  ),
                                  summary: _summary(exercise),
                                  complete: _complete(exercise),
                                  onTap: () =>
                                      setState(() => _open = exercise.exercise),
                                ),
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
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Row(
            children: [
              if (hasStrength)
                Expanded(
                  flex: 2,
                  child: FilledButton.tonalIcon(
                    key: const Key('log-train'),
                    style: _narrow,
                    onPressed: () => _train(form),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(s.text('Train'), maxLines: 1),
                  ),
                ),
              if (needsSave || done > 0) ...[
                if (hasStrength) const SizedBox(width: 10),
                Expanded(
                  flex: 3,
                  child: needsSave
                      ? FilledButton(
                          style: _narrow,
                          onPressed: _saving ? null : _save,
                          child: Text(
                            form.updating
                                ? s.text('Update session')
                                : s.text('Save'),
                          ),
                        )
                      : FilledButton(
                          key: const Key('log-finish'),
                          style: _narrow,
                          onPressed: () => _finishLog(form),
                          child: Text(s.text('Finish')),
                        ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  static final _narrow = FilledButton.styleFrom(
    minimumSize: const Size(0, 56),
    padding: const EdgeInsets.symmetric(horizontal: 8),
  );

  void _train(LogFormData form) {
    final id = widget.routineId;
    final path = id == null ? '/autopilot' : '/routines/$id/autopilot';
    context.push(_pastDay ? '$path?day=${formatIsoDate(form.day)}' : path);
  }

  Widget _menu(LogFormData form, bool hasStrength, bool hasChanges, int done) {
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
        title: Text(s.text(label)),
      ),
    );
    return PopupMenuButton<VoidCallback>(
      key: const Key('log-more'),
      tooltip: s.text('More'),
      onSelected: (action) => action(),
      itemBuilder: (context) => [
        item(
          'swap-workout',
          Icons.swap_horiz,
          'Swap workout',
          () => swapWorkout(
            this.context,
            ref,
            routineId: form.routineId,
            day: form.day,
            onSwapped: _load,
          ),
        ),
        if (hasStrength) ...[
          item(
            'log-history',
            Icons.history,
            'Changes today',
            () => _history(form),
            enabled: hasChanges,
          ),
          item(
            'adjust-next',
            Icons.tune,
            'Adjust next time',
            () => _adjustNext(form),
            enabled: done > 0,
          ),
        ],
      ],
    );
  }

  Widget _openCard(LogFormData form, LogExerciseSeed exercise, int position) {
    final s = context.s;
    final scheme = Theme.of(context).colorScheme;
    return _ExerciseLogCard(
      key: Key('log-card-${exercise.exercise.storageKey}'),
      title: s.exerciseName(_currentExercise(exercise)),
      onTitle: () => openExerciseHistory(context, _currentExercise(exercise)),
      complete: _complete(exercise),
      dragHandle: ReorderableDragStartListener(
        key: Key('reorder-${exercise.exercise.storageKey}'),
        index: position,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Icon(
            Icons.drag_indicator,
            semanticLabel: s.text('Move'),
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
      children: _fields(form, exercise),
    );
  }

  /// One line for a closed exercise: what was done, or what is planned.
  String _summary(LogExerciseSeed seed) {
    final s = context.s;
    final exercise = _currentExercise(seed);
    switch (exercise.kind) {
      case ExerciseKind.jogging:
        final speed = tryParseKg(_speeds[seed.exercise]?.text ?? '');
        final seconds = _durations[seed.exercise] ?? 0;
        return s.jogLine(
          durationSeconds: seconds == 0 ? null : seconds,
          speedKmh: speed,
        );
      case ExerciseKind.sprinting:
        return _completed[seed.exercise] != null
            ? s.text('Sprint complete.')
            : s.intervalCount(seed.plan.length);
      case ExerciseKind.strength:
        final work = [
          for (final draft in _sets[seed.exercise] ?? const <_SetDraft>[])
            if (!draft.warmup && !draft.drop) draft,
        ];
        final done = [
          for (final draft in work)
            if (draft.done) draft,
        ];
        if (work.isEmpty) {
          return '';
        }
        if (done.isEmpty) {
          final first = work.first;
          final range = first.range;
          return s.volumeLine(
            exercise,
            work.length,
            range == null || exercise.timed
                ? '${first.displayReps}'
                : repsLabel(range.min, range.max),
            work.last.displayKg,
          );
        }
        final sets = s.doneSetsLine(exercise, [
          for (final draft in done)
            (kg: draft.displayKg, reps: draft.displayReps),
        ]);
        return done.length == work.length
            ? sets
            : '${done.length}/${work.length} · $sets';
    }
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
    if (_form case final current?) {
      _advance(current, seed);
    }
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
          LastTimeCard(
            day: form.day,
            exercise: _currentExercise(exercise),
            targetReps: exercise.targetReps,
            equipmentId: _equipmentOf(exercise),
          ),
          const SizedBox(height: 12),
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
          const SizedBox(height: 10),
          Text(
            s.text('Tap a set to mark it done. Long-press to edit it.'),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          ExerciseNotes(
            routineId: form.routineId,
            workoutId: form.workoutId,
            day: form.day,
            exercise: _currentExercise(exercise),
            hideEmpty: true,
          ),
          const SizedBox(height: 12),
          ToolRow(
            tools: [
              ToolTile(
                key: Key('log-add-set-${exercise.exercise.storageKey}'),
                icon: const Icon(Icons.add, size: 22),
                label: s.text('Set'),
                semanticLabel: s.text('Add set'),
                onTap: () => _addSet(form, exercise),
              ),
              ToolTile(
                key: Key('log-equipment-${exercise.exercise.storageKey}'),
                icon: const Icon(
                  Icons.precision_manufacturing_outlined,
                  size: 22,
                ),
                label:
                    equipmentName(
                      ref.watch(equipmentItemsProvider).value,
                      _equipmentOf(exercise),
                    ) ??
                    s.text('Gear'),
                onTap: () => _pickEquipment(form, exercise),
              ),
              ToolTile(
                key: Key('log-note-${exercise.exercise.storageKey}'),
                icon: const Icon(Icons.sticky_note_2_outlined, size: 22),
                label: s.text('Note'),
                onTap: () => editExerciseNotes(
                  context,
                  ref,
                  routineId: form.routineId,
                  workoutId: form.workoutId,
                  day: form.day,
                  exercise: _currentExercise(exercise),
                ),
              ),
              ToolTile(
                key: Key('log-swap-${exercise.exercise.storageKey}'),
                icon: const Icon(Icons.swap_horiz, size: 22),
                label: s.text('Swap'),
                semanticLabel: s.text('Swap exercise'),
                onTap: () => _changeExercise(form, exercise),
              ),
            ],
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
      FilteringTextInputFormatter.allow(
        RegExp(decimal ? r'[0-9.,]' : r'[0-9]'),
      ),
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

/// The exercise in progress, with its sets and actions.
class _ExerciseLogCard extends StatelessWidget {
  const _ExerciseLogCard({
    super.key,
    required this.title,
    required this.onTitle,
    required this.complete,
    required this.dragHandle,
    required this.children,
  });

  final String title;

  /// Opens the exercise history.
  final VoidCallback onTitle;
  final bool complete;

  /// Grip to drag the card to another place.
  final Widget dragHandle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: scheme.primary, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: onTitle,
                    child: Text(
                      title,
                      style: theme.textTheme.titleLarge?.copyWith(fontSize: 18),
                    ),
                  ),
                ),
                if (complete)
                  Icon(
                    Icons.check_circle,
                    color: scheme.primary,
                    semanticLabel: context.s.text('Done'),
                  ),
                dragHandle,
              ],
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Another exercise of the session, in one line. A tap opens it.
class _ClosedCard extends StatelessWidget {
  const _ClosedCard({
    super.key,
    required this.title,
    required this.summary,
    required this.complete,
    required this.onTap,
  });

  final String title;
  final String summary;
  final bool complete;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          child: Row(
            children: [
              Icon(
                complete ? Icons.check_circle : Icons.circle_outlined,
                size: 28,
                color: complete ? scheme.primary : scheme.outline,
                semanticLabel: complete ? context.s.text('Done') : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    if (summary.isNotEmpty)
                      Text(
                        summary,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                  ],
                ),
              ),
              Icon(Icons.expand_more, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
