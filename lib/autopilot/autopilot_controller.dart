import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/supersets.dart';
import 'package:gym_app/domain/progression.dart';
import 'package:gym_app/providers.dart';

/// One set the autopilot walks through.
class AutopilotStep {
  AutopilotStep({
    required this.exercise,
    required this.setIndex,
    required this.setCount,
    required this.placeholderKg,
    required this.placeholderReps,
    required this.restSeconds,
    required this.targetReps,
    required this.done,
    this.warmup = false,
    this.warmupCount = 0,
    this.placeholderRepsMax,
    this.loggedRange,
    this.weight,
    this.reps,
    this.rpe,
  }) : edited = done;

  Exercise exercise;

  /// Position among the logged sets of the exercise, warm-ups first. Moves
  /// when warm-ups are added in front of it.
  int setIndex;
  final int setCount;

  /// 1-based number among the warm-ups or among the work sets of the
  /// exercise, and how many work sets it has. See [renumberSteps].
  var number = 1;
  var workCount = 1;
  final double placeholderKg;
  final int placeholderReps;
  final int restSeconds;
  final int targetReps;

  /// Warm-up sets do not count for progression. A set just done can be
  /// turned into a warm-up during its rest.
  bool warmup;

  /// Warm-ups planned before the working sets of this exercise.
  final int warmupCount;

  /// Top of the planned rep range. Null is a fixed rep count.
  final int? placeholderRepsMax;

  /// The range the set aimed at when it was logged. Wins over the plan.
  final RepRange? loggedRange;

  /// The rep range of this set, as logged or else as planned. Null for a
  /// fixed rep count and for warm-ups.
  RepRange? get range => warmup
      ? null
      : loggedRange ?? RepRange.of(placeholderReps, placeholderRepsMax);
  double? weight;
  int? reps;

  /// Superset or circuit this set belongs to: "A" and member 1 read "A1".
  /// Null outside a group.
  ({String letter, int member, int round, int rounds})? group;

  /// "A1", or null outside a group.
  String? get groupTag =>
      group == null ? null : '${group!.letter}${group!.member}';

  /// How hard the set felt. Only asked in advanced mode.
  double? rpe;
  bool done;
  bool edited;

  double get displayKg => weight ?? placeholderKg;
  int get displayReps => reps ?? placeholderReps;

  /// The lifter changed what progression suggested for this set.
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

enum AutopilotPhase { perform, rest, finished }

/// Seconds the extra-rest button gives back once the rest ran out.
const extraRestSeconds = 30;

/// A workout running in autopilot. It lives in [autopilotProvider], outside
/// any screen, so the lifter can browse the app and come back to it.
class AutopilotSession {
  AutopilotSession({
    required this.form,
    required this.routineId,
    required this.steps,
  }) : phase = steps.isEmpty ? AutopilotPhase.finished : AutopilotPhase.perform;

  final LogFormData form;

  /// The routine the autopilot was opened for, or null for the current one.
  final int? routineId;
  final List<AutopilotStep> steps;
  var index = 0;

  /// Runs on its own: each set is logged as shown when the lifter finishes
  /// it, without stopping to check it.
  var autopilot = false;

  /// The rest that just ended can be stretched from the next set's screen.
  var canExtendRest = false;
  AutopilotPhase phase;

  /// Error from the last save, shown under the set.
  Object? error;

  /// When Start was pressed. Null for a past day, which has no live times.
  DateTime? startedAt;

  /// The workout is for today, so sets get the time they were ticked off.
  bool get live => startedAt != null;

  DateTime? _restStartedAt;
  var restBudget = Duration.zero;

  /// The route that shows this session.
  String get path =>
      routineId == null ? '/autopilot' : '/routines/$routineId/autopilot';

  AutopilotStep get current => steps[index.clamp(0, steps.length - 1)];

  /// A set the lifter went back or forward to, to check or fix it. Null
  /// when the screen follows the live set. The rest keeps running.
  int? viewIndex;

  /// The set the live autopilot is on. Past the end once finished.
  int get liveIndex => phase == AutopilotPhase.finished ? steps.length : index;

  AutopilotStep? get upcoming =>
      index < steps.length - 1 ? steps[index + 1] : null;

  int get doneCount => steps.where((step) => step.done).length;

  Duration get restElapsed {
    final started = _restStartedAt;
    if (started == null) {
      return Duration.zero;
    }
    return clock.now().difference(started);
  }

  /// Time left in the rest. Negative once the rest has run out.
  Duration get restRemaining => restBudget - restElapsed;

  /// Whether the rest has run out and the next set is waiting.
  bool get restOver =>
      phase == AutopilotPhase.rest && restRemaining <= Duration.zero;

  /// Time past the end of the rest.
  Duration get restOvertime => restOver ? -restRemaining : Duration.zero;

  /// When the current rest runs out, or null outside a rest.
  DateTime? get restEndsAt {
    final started = _restStartedAt;
    if (started == null || phase != AutopilotPhase.rest) {
      return null;
    }
    return started.add(restBudget);
  }

  static List<AutopilotStep> stepsFor(LogFormData form) {
    final strength = [
      for (final exercise in form.exercises)
        if (exercise.exercise.kind == ExerciseKind.strength) exercise,
    ];
    final groups = [for (final exercise in strength) exercise.groupId];
    final letters = groupLetters(groups);
    final steps = <AutopilotStep>[];
    for (final slot in interleavedSets(groups, [
      for (final exercise in strength) exercise.strengthSets.length,
    ])) {
      final exercise = strength[slot.exercise];
      final index = slot.set;
      final set = exercise.strengthSets[index];
      final group = exercise.groupId;
      final grouped =
          group != null && groups.where((other) => other == group).length > 1;
      final last = index == exercise.strengthSets.length - 1;
      final int rest;
      if (grouped) {
        // No rest inside a round. After a round, the group rest; after the
        // last round, the rest before the next exercise.
        rest = !slot.endsRound
            ? 0
            : slot.round == slot.rounds
            ? exercise.exerciseRestSeconds
            : exercise.groupRestSeconds ?? exercise.exerciseRestSeconds;
      } else {
        // After the last set comes the next exercise.
        rest = last ? exercise.exerciseRestSeconds : exercise.restSeconds;
      }
      steps.add(
        AutopilotStep(
            exercise: exercise.exercise,
            setIndex: index,
            setCount: exercise.sets,
            placeholderKg: set.placeholderKg,
            placeholderReps: set.placeholderReps,
            restSeconds: rest,
            targetReps: exercise.targetReps,
            warmup: set.warmup,
            warmupCount: exercise.warmupCount,
            placeholderRepsMax: set.placeholderRepsMax,
            loggedRange: set.loggedRange,
            done: set.done,
            weight: set.loggedKg,
            reps: set.loggedReps,
            rpe: set.loggedRpe,
          )
          ..group = grouped
              ? (
                  letter: letters[group]!,
                  member: _memberNumber(strength, slot.exercise),
                  round: slot.round,
                  rounds: slot.rounds,
                )
              : null,
      );
    }
    renumberSteps(steps);
    return steps;
  }

  /// 1-based place of exercise [index] in its group.
  static int _memberNumber(List<LogExerciseSeed> exercises, int index) {
    final group = exercises[index].groupId;
    var number = 1;
    for (var i = index - 1; i >= 0 && exercises[i].groupId == group; i--) {
      number++;
    }
    return number;
  }
}

/// Whether [b] goes with [a] when the plan is shown or reordered: the same
/// exercise, or the same superset or circuit.
bool sameBlock(AutopilotStep a, AutopilotStep b) {
  final group = a.group;
  if (group != null) {
    return b.group?.letter == group.letter;
  }
  return b.group == null && a.exercise.storageKey == b.exercise.storageKey;
}

/// Numbers warm-ups and work sets of each exercise apart, so the lifter
/// sees "Warm-up 1" and then "Set 1 of 5".
void renumberSteps(List<AutopilotStep> steps) {
  final warmups = <String, int>{};
  final work = <String, int>{};
  for (final step in steps) {
    final key = step.exercise.storageKey;
    final counter = step.warmup ? warmups : work;
    step.number = (counter[key] ?? 0) + 1;
    counter[key] = step.number;
  }
  for (final step in steps) {
    step.workCount = work[step.exercise.storageKey] ?? 0;
  }
}

class AutopilotController extends Notifier<AutopilotSession?> {
  Timer? _ticker;

  /// The last autopilot choice, kept for the next workout of this run.
  var _autopilot = false;

  @override
  AutopilotSession? build() {
    ref.onDispose(_stopTicker);
    return null;
  }

  /// The session is mutable, so every change notifies.
  @override
  bool updateShouldNotify(AutopilotSession? previous, AutopilotSession? next) =>
      true;

  void _emit() => state = state;

  /// Starts autopilot on [form], with [steps] when the lifter reordered
  /// them before starting. Does nothing while another session runs.
  void begin(LogFormData form, {int? routineId, List<AutopilotStep>? steps}) {
    if (state != null) {
      return;
    }
    final session = AutopilotSession(
      form: form,
      routineId: routineId,
      steps: steps ?? AutopilotSession.stepsFor(form),
    )..autopilot = _autopilot;
    // Only a workout for today gets live times. The app clock decides
    // which day it is, the wall clock stamps the times.
    if (dateOnly(ref.read(clockProvider)()) == dateOnly(form.day)) {
      session.startedAt = clock.now();
    }
    // Sets already logged today are done: pick up at the first open one.
    final open = session.steps.indexWhere((step) => !step.done);
    if (open < 0) {
      session.phase = AutopilotPhase.finished;
    } else {
      session.index = open;
    }
    state = session;
  }

  /// Stamps the end of the workout, for its summary, and ends the session.
  Future<void> finishWorkout() async {
    final session = state;
    if (session == null) {
      return;
    }
    if (session.live && session.doneCount > 0) {
      final form = session.form;
      await _mutate(
        (repository) => repository.finishSession(
          routineId: form.routineId,
          loggedOn: form.day,
          at: clock.now(),
        ),
      );
    }
    end();
  }

  /// Ends the session. Sets already logged stay saved.
  void end() {
    _stopTicker();
    state = null;
  }

  /// Turns autopilot on or off for this and later workouts.
  void setAutopilot(bool value) {
    _autopilot = value;
    final session = state;
    if (session == null) {
      return;
    }
    session.autopilot = value;
    _emit();
  }

  /// The lifter finished the current set: start the rest. With autopilot
  /// the set is logged as shown.
  Future<void> finishSet() async {
    final session = state;
    if (session == null || session.phase != AutopilotPhase.perform) {
      return;
    }
    if (session.autopilot && !session.current.done) {
      await logSet(session.current);
      if (state != session ||
          session.phase != AutopilotPhase.perform ||
          !session.current.done) {
        return;
      }
    }
    if (session.current.group != null && session.current.restSeconds == 0) {
      // Inside a round: straight to the next exercise of the group.
      session.phase = AutopilotPhase.rest;
      goToNextSet();
      session.canExtendRest = false;
      _emit();
      return;
    }
    session
      ..phase = AutopilotPhase.rest
      ..canExtendRest = false
      ..restBudget = Duration(seconds: session.current.restSeconds)
      .._restStartedAt = clock.now();
    _startTicker();
    _emit();
  }

  /// From the next set's screen, goes back to rest for [seconds] more.
  void extendRest([int seconds = extraRestSeconds]) {
    final session = state;
    if (session == null ||
        !session.canExtendRest ||
        session.phase != AutopilotPhase.perform ||
        session.index == 0) {
      return;
    }
    session
      ..index -= 1
      ..phase = AutopilotPhase.rest
      ..viewIndex = null
      ..error = null
      ..canExtendRest = false
      ..restBudget = Duration(seconds: seconds)
      .._restStartedAt = clock.now();
    _startTicker();
    _emit();
  }

  /// Adds [seconds] to the rest. Negative values shorten it.
  void addRest(int seconds) {
    final session = state;
    if (session == null || session.phase != AutopilotPhase.rest) {
      return;
    }
    final next = session.restBudget + Duration(seconds: seconds);
    session.restBudget = next.isNegative ? Duration.zero : next;
    _emit();
  }

  void skipRest() => goToNextSet();

  /// Shows the set at [index] without moving the live autopilot.
  void viewStep(int index) {
    final session = state;
    if (session == null || session.steps.isEmpty) {
      return;
    }
    final target = index.clamp(0, session.steps.length - 1);
    session
      ..viewIndex = target == session.liveIndex ? null : target
      ..error = null;
    _emit();
  }

  void viewPrevious() {
    final session = state;
    if (session == null) {
      return;
    }
    final from = session.viewIndex ?? session.liveIndex;
    if (from > 0) {
      viewStep(from - 1);
    }
  }

  /// Whether there is a set after the one on screen to look at.
  bool get canViewNext {
    final session = state;
    if (session == null) {
      return false;
    }
    return session.viewIndex != null ||
        session.liveIndex + 1 < session.steps.length;
  }

  /// Moves to the set after the one on screen. From the live set it shows
  /// the next one coming up; past the last it goes back to the live set.
  void viewNext() {
    final session = state;
    if (session == null) {
      return;
    }
    final from = session.viewIndex;
    if (from == null) {
      if (session.liveIndex + 1 < session.steps.length) {
        viewStep(session.liveIndex + 1);
      }
      return;
    }
    if (from + 1 >= session.steps.length) {
      backToLive();
      return;
    }
    viewStep(from + 1);
  }

  void backToLive() {
    final session = state;
    if (session == null) {
      return;
    }
    session.viewIndex = null;
    _emit();
  }

  /// Index of the first step that can still be reordered: the start of the
  /// first exercise after the current one. Steps before it stay put.
  int get firstMovableStep {
    final session = state;
    if (session == null || session.phase == AutopilotPhase.finished) {
      return session?.steps.length ?? 0;
    }
    final steps = session.steps;
    var index = session.index;
    final current = steps[index];
    while (index < steps.length && sameBlock(current, steps[index])) {
      index++;
    }
    return index;
  }

  /// Moves the pending exercise at [from] to [to], counted among the
  /// exercises after the current one. Only this session changes.
  void reorderPending(int from, int to) {
    final session = state;
    if (session == null) {
      return;
    }
    final start = firstMovableStep;
    final groups = <List<AutopilotStep>>[];
    for (final step in session.steps.skip(start)) {
      final last = groups.lastOrNull;
      if (last != null && sameBlock(last.first, step)) {
        last.add(step);
      } else {
        groups.add([step]);
      }
    }
    if (from < 0 || from >= groups.length) {
      return;
    }
    final moved = groups.removeAt(from);
    groups.insert(to.clamp(0, groups.length), moved);
    session.viewIndex = null;
    session.steps
      ..removeRange(start, session.steps.length)
      ..addAll(groups.expand((group) => group));
    _emit();
  }

  void goToNextSet() {
    final session = state;
    if (session == null) {
      return;
    }
    final fromRest = session.phase == AutopilotPhase.rest;
    _stopTicker();
    session
      .._restStartedAt = null
      ..viewIndex = null
      ..error = null;
    if (session.index < session.steps.length - 1) {
      session
        ..index += 1
        ..phase = AutopilotPhase.perform
        ..canExtendRest = fromRest;
    } else {
      session.phase = AutopilotPhase.finished;
    }
    _emit();
  }

  /// Whether warm-ups can still go in front of the current exercise: no
  /// work set of it is done yet.
  bool get canAddWarmup {
    final session = state;
    if (session == null || session.phase != AutopilotPhase.perform) {
      return false;
    }
    final key = session.current.exercise.storageKey;
    return !session.steps.any(
      (step) => step.exercise.storageKey == key && !step.warmup && step.done,
    );
  }

  /// Puts a warm-up set in front of the work sets of the current exercise,
  /// after any warm-ups it already has. It is logged as a warm-up, so it does
  /// not count for progression.
  void addWarmup(double weightKg, int reps) {
    final session = state;
    if (session == null || !canAddWarmup) {
      return;
    }
    final steps = session.steps;
    final key = session.current.exercise.storageKey;
    var at = session.index;
    while (at < steps.length &&
        steps[at].exercise.storageKey == key &&
        steps[at].warmup) {
      at++;
    }
    final before = at < steps.length && steps[at].exercise.storageKey == key
        ? steps[at]
        : steps[at - 1];
    final setIndex = before.warmup ? before.setIndex + 1 : before.setIndex;
    for (final step in steps) {
      if (step.exercise.storageKey == key && step.setIndex >= setIndex) {
        step.setIndex += 1;
      }
    }
    steps.insert(
      at,
      AutopilotStep(
        exercise: before.exercise,
        setIndex: setIndex,
        setCount: before.setCount,
        placeholderKg: weightKg,
        placeholderReps: reps,
        restSeconds: before.warmup
            ? before.restSeconds
            : steps
                  .firstWhere(
                    (step) => step.exercise.storageKey == key && !step.warmup,
                  )
                  .restSeconds,
        targetReps: before.targetReps,
        warmup: true,
        done: false,
      ),
    );
    renumberSteps(steps);
    session.error = null;
    _emit();
  }

  /// Whether the current exercise can be swapped: the lifter is about to
  /// do a set of it.
  bool get canSwap {
    final session = state;
    return session != null &&
        session.phase == AutopilotPhase.perform &&
        session.viewIndex == null;
  }

  /// Does [exercise] instead of the current one for the sets of it still to
  /// do in this session. Done sets and the routine stay as they are.
  void swapExercise(Exercise exercise) {
    final session = state;
    if (session == null || !canSwap) {
      return;
    }
    final steps = session.steps;
    final from = session.current.exercise;
    if (from == exercise) {
      return;
    }
    var end = session.index;
    while (end < steps.length && steps[end].exercise == from) {
      end++;
    }
    final moved = [
      for (var index = session.index; index < end; index++)
        if (!steps[index].done) steps[index],
    ];
    // The new exercise gets its own log: number its sets after any already
    // logged for it today, warm-ups first.
    var next = steps
        .where((step) => step.exercise == exercise && step.done)
        .length;
    for (final step in moved.where((step) => step.warmup)) {
      step.setIndex = next++;
    }
    for (final step in moved.where((step) => !step.warmup)) {
      step.setIndex = next++;
    }
    for (final step in moved) {
      step.exercise = exercise;
    }
    renumberSteps(steps);
    session.error = null;
    _emit();
  }

  /// Sets of the same exercise and kind (warm-up or work) after [step]
  /// that are still to do.
  List<AutopilotStep> followingSets(AutopilotStep step) {
    final session = state;
    if (session == null) {
      return const [];
    }
    final at = session.steps.indexOf(step);
    if (at < 0) {
      return const [];
    }
    return [
      for (final other in session.steps.skip(at + 1))
        if (other.exercise == step.exercise &&
            other.warmup == step.warmup &&
            !other.done)
          other,
    ];
  }

  /// Gives [steps], sets still to do, the weight [weightKg] and [reps].
  void setLoad(List<AutopilotStep> steps, double weightKg, int reps) {
    final session = state;
    if (session == null || steps.isEmpty) {
      return;
    }
    for (final step in steps) {
      step
        ..weight = weightKg
        ..reps = reps
        ..edited = true;
    }
    _emit();
  }

  /// Changes the weight and reps of [step]. Saves them when the set is done.
  Future<void> editSet(
    AutopilotStep step,
    double weightKg,
    int reps, {
    double? rpe,
  }) async {
    final session = state;
    if (session == null) {
      return;
    }
    step
      ..weight = weightKg
      ..reps = reps
      ..rpe = rpe
      ..edited = true;
    session.error = null;
    _emit();
    if (step.done) {
      await logSet(step);
    }
  }

  /// Turns [step] into a warm-up or back into a work set. Saves it when the
  /// set is done.
  Future<void> setWarmup(AutopilotStep step, bool warmup) async {
    final session = state;
    if (session == null || step.warmup == warmup) {
      return;
    }
    step.warmup = warmup;
    if (warmup) {
      step.rpe = null;
    }
    renumberSteps(session.steps);
    session.error = null;
    _emit();
    if (step.done) {
      await logSet(step);
    }
  }

  /// Sets how hard [step] felt, keeping its weight and reps. Null clears it.
  /// Saves it when the set is done.
  Future<void> setRpe(AutopilotStep step, double? rpe) async {
    final session = state;
    if (session == null) {
      return;
    }
    step.rpe = rpe;
    session.error = null;
    _emit();
    if (step.done) {
      await logSet(step);
    }
  }

  /// Marks [step] done or not done.
  Future<void> toggleSet(AutopilotStep step) async {
    final session = state;
    if (session == null) {
      return;
    }
    if (!step.done) {
      await logSet(step);
      return;
    }
    final form = session.form;
    await _mutate(
      (repository) => repository.clearStrengthSet(
        routineId: form.routineId,
        loggedOn: form.day,
        exercise: step.exercise,
        setIndex: step.setIndex,
      ),
    );
    step.done = false;
    session.error = null;
    _emit();
  }

  /// Saves [step] with the weight and reps it shows.
  Future<void> logSet(AutopilotStep step) async {
    final session = state;
    if (session == null) {
      return;
    }
    final form = session.form;
    try {
      await _mutate(
        (repository) => repository.saveStrengthSet(
          routineId: form.routineId,
          loggedOn: form.day,
          workoutId: form.workoutId,
          trainingSlotId: form.trainingSlotId,
          exercise: step.exercise,
          targetReps: step.targetReps,
          setIndex: step.setIndex,
          weightKg: step.displayKg,
          reps: step.displayReps,
          warmup: step.warmup,
          rpe: step.rpe,
          range: step.range,
          completedAt: session.live ? clock.now() : null,
          startedAt: session.startedAt,
        ),
      );
    } on ArgumentError catch (error) {
      session.error = error;
      _emit();
      return;
    }
    step
      ..done = true
      ..weight ??= step.placeholderKg
      ..reps ??= step.placeholderReps;
    session.error = null;
    _emit();
  }

  Future<void> _mutate(
    Future<void> Function(GymRepository repository) action,
  ) async {
    final repository = await ref.read(repositoryProvider.future);
    await action(repository);
    ref.read(dataRevisionProvider.notifier).bump();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  void _tick() {
    final session = state;
    if (session == null || session.phase != AutopilotPhase.rest) {
      _stopTicker();
      return;
    }
    // When the rest runs out the next set comes up. While the lifter looks
    // at another set the rest keeps counting past zero and waits.
    if (session.restOver && session.viewIndex == null) {
      goToNextSet();
      return;
    }
    _emit();
  }
}

final autopilotProvider =
    NotifierProvider<AutopilotController, AutopilotSession?>(
      AutopilotController.new,
    );
