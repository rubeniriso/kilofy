import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/data/equipment_queries.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/day_plan.dart';
import 'package:gym_app/domain/duration_estimate.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/supersets.dart';
import 'package:gym_app/domain/progression.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/rest_alerts/rest_alert_providers.dart';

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
    this.drop = false,
    this.warmupCount = 0,
    this.placeholderRepsMax,
    this.loggedRange,
    this.weight,
    this.reps,
    this.rpe,
    this.origin,
    this.groupId,
    this.equipmentId,
  }) : edited = done;

  Exercise exercise;

  /// The user's equipment item the set is done with. Null for none.
  int? equipmentId;

  /// Storage key of the workout exercise this set belongs to, even after a
  /// swap. Null for an exercise added to the day.
  String? origin;

  /// Superset or circuit of the exercise, as in the workout.
  int? groupId;

  /// Position among the logged sets of the exercise, warm-ups first. Moves
  /// when warm-ups are added in front of it.
  int setIndex;
  final int setCount;

  /// 1-based number among the warm-ups or among the work sets of the
  /// exercise, and how many work sets it has. See [renumberSteps].
  var number = 1;
  var workCount = 1;
  double placeholderKg;
  int placeholderReps;
  int restSeconds;
  final int targetReps;

  /// Warm-up sets do not count for progression. A set just done can be
  /// turned into a warm-up during its rest.
  bool warmup;

  /// Dropped from the set before it, with no rest in between. Counts for
  /// volume, not for progression.
  bool drop;

  /// Warm-ups planned before the working sets of this exercise.
  final int warmupCount;

  /// Top of the planned rep range. Null is a fixed rep count.
  int? placeholderRepsMax;

  /// The range the set aimed at when it was logged. Wins over the plan.
  final RepRange? loggedRange;

  /// The rep range of this set, as logged or else as planned. Null for a
  /// fixed rep count and for warm-ups.
  RepRange? get range => warmup || drop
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

  /// How long past workouts took, loaded after Start. Null until then.
  DurationHistory? history;

  /// Expected time left, from past workouts and today's pace. Null for a
  /// past day or with nothing to go on yet.
  Duration? get timeLeft {
    final started = startedAt;
    if (started == null || phase == AutopilotPhase.finished) {
      return null;
    }
    final left = steps.where((step) => !step.done).length;
    return (history ?? const DurationHistory()).remaining(
      total: steps.length,
      left: left,
      elapsed: clock.now().difference(started),
    );
  }

  /// Expected end of the workout, rounded to the minute.
  DateTime? get expectedEnd {
    final left = timeLeft;
    if (left == null) {
      return null;
    }
    final end = clock.now().add(left);
    return DateTime(end.year, end.month, end.day, end.hour, end.minute);
  }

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

  /// Everything that counts down (rest, get-ready, timed set) is on hold.
  var paused = false;

  DateTime? _holdStartedAt;
  var _holdBanked = Duration.zero;

  /// Seconds the timed set being held aims at. Null until it starts.
  int? holdTarget;

  /// A timed set of the current step has started (running or paused).
  bool get holding => holdTarget != null;

  /// The timed set is counting down right now.
  bool get holdRunning => _holdStartedAt != null;

  Duration get holdElapsed {
    final started = _holdStartedAt;
    return started == null
        ? _holdBanked
        : _holdBanked + clock.now().difference(started);
  }

  /// Time left in the timed set. Negative once it is over.
  Duration get holdRemaining =>
      Duration(seconds: holdTarget ?? 0) - holdElapsed;

  /// When the running timed set ends, or null when none runs.
  DateTime? get holdEndsAt {
    final started = _holdStartedAt;
    if (started == null) {
      return null;
    }
    return started.add(Duration(seconds: holdTarget ?? 0) - _holdBanked);
  }

  DateTime? _prepEndsAt;
  Duration? _prepLeft;

  /// The get-ready countdown before an automatic timed set.
  bool get preparing => _prepEndsAt != null || _prepLeft != null;

  Duration get prepRemaining {
    final ends = _prepEndsAt;
    return ends == null
        ? _prepLeft ?? Duration.zero
        : ends.difference(clock.now());
  }

  void _clearHold() {
    _holdStartedAt = null;
    _holdBanked = Duration.zero;
    holdTarget = null;
    _prepEndsAt = null;
    _prepLeft = null;
  }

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
      final dropNext = !last && exercise.strengthSets[index + 1].drop;
      final int rest;
      if (dropNext && !grouped) {
        // A drop follows straight away.
        rest = 0;
      } else if (grouped) {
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
            exercise: exercise.current,
            origin: exercise.origin,
            groupId: exercise.groupId,
            setIndex: index,
            setCount: exercise.sets,
            placeholderKg: set.placeholderKg,
            placeholderReps: set.placeholderReps,
            restSeconds: rest,
            targetReps: exercise.targetReps,
            warmup: set.warmup,
            drop: set.drop,
            warmupCount: exercise.warmupCount,
            placeholderRepsMax: set.placeholderRepsMax,
            loggedRange: set.loggedRange,
            done: set.done,
            weight: set.loggedKg,
            reps: set.loggedReps,
            rpe: set.loggedRpe,
            equipmentId: set.done
                ? set.loggedEquipmentId
                : exercise.equipmentId,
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
  final drops = <String, int>{};
  for (final step in steps) {
    final key = step.exercise.storageKey;
    if (step.drop) {
      // "Drop 1", "Drop 2" after each set.
      step.number = (drops[key] ?? 0) + 1;
      drops[key] = step.number;
      continue;
    }
    if (!step.warmup) {
      drops[key] = 0;
    }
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
    if (session.live) {
      unawaited(_loadHistory(session));
    }
  }

  Future<void> _loadHistory(AutopilotSession session) async {
    try {
      final repository = await ref.read(repositoryProvider.future);
      final history = await repository.durationHistory(
        routineId: session.form.routineId,
        workoutId: session.form.workoutId,
        day: session.form.day,
      );
      final current = state;
      if (current == null || current.startedAt != session.startedAt) {
        return;
      }
      current.history = history;
      _emit();
    } on Object {
      // No estimate is fine: the workout runs the same.
    }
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
    if (session.current.group == null &&
        session.current.restSeconds == 0 &&
        session.upcoming?.drop == true) {
      // Straight into the drop: the set is done as shown.
      if (!session.current.done) {
        await logSet(session.current);
        if (state != session || !session.current.done) {
          return;
        }
      }
      goToNextSet();
      return;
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
    unawaited(_savePlan(session));
  }

  /// Start and end (exclusive) of the block [step] is in: its exercise, or
  /// its superset or circuit. Null when [step] is not in the session.
  static (int, int)? _blockOf(List<AutopilotStep> steps, AutopilotStep step) {
    final at = steps.indexOf(step);
    if (at < 0) {
      return null;
    }
    var start = at;
    while (start > 0 && sameBlock(step, steps[start - 1])) {
      start--;
    }
    var end = at + 1;
    while (end < steps.length && sameBlock(step, steps[end])) {
      end++;
    }
    return (start, end);
  }

  /// The first step still to come: the set on screen, or the one after it
  /// during its rest.
  static int _liveFrom(AutopilotSession session) =>
      session.phase == AutopilotPhase.rest || session.current.done
      ? session.index + 1
      : session.index;

  /// Whether the block of [step] (the current exercise or a later one) can
  /// join the block after it in a superset for the rest of today.
  bool canSupersetWithNext(AutopilotStep step) {
    final session = state;
    if (session == null ||
        session.phase == AutopilotPhase.finished ||
        session.steps.isEmpty) {
      return false;
    }
    final steps = session.steps;
    final block = _blockOf(steps, step);
    final current = _blockOf(steps, session.current);
    if (block == null || current == null) {
      return false;
    }
    final (start, end) = block;
    if (start < current.$1 || end >= steps.length) {
      return false;
    }
    // Nothing left of this block: there is nothing to alternate.
    if (end <= _liveFrom(session)) {
      return false;
    }
    final next = _blockOf(steps, steps[end])!;
    final mine = {for (final s in steps.sublist(start, end)) s.exercise};
    return !steps
        .sublist(next.$1, next.$2)
        .any((other) => mine.contains(other.exercise));
  }

  /// Joins the block of [step] and the one after it in a superset (or a
  /// circuit, when one of them already is a group), for today only. The
  /// sets still to do alternate round by round; sets done stay where they
  /// are. Undo takes it back.
  Future<void> supersetWithNext(AutopilotStep step) async {
    final session = state;
    if (session == null || !canSupersetWithNext(step)) {
      return;
    }
    await _restructure('Made superset', step.exercise, () {
      final steps = session.steps;
      final (start, middle) = _blockOf(steps, step)!;
      final (_, end) = _blockOf(steps, steps[middle])!;
      final from = start > _liveFrom(session) ? start : _liveFrom(session);
      final block = steps.sublist(start, end);
      final first = steps.sublist(start, middle);
      final second = steps.sublist(middle, end);

      // Rests: between rounds, the round rest of a group already there,
      // else the rest after the last set, like a new group in the editor.
      var finalRest = second.last.restSeconds;
      if (finalRest == 0) {
        finalRest = first.last.restSeconds;
      }
      int? roundRest;
      for (final other in block) {
        final group = other.group;
        if (group != null &&
            group.round < group.rounds &&
            other.restSeconds > 0) {
          roundRest = other.restSeconds;
          break;
        }
      }
      roundRest ??= finalRest;

      // One group id for both: one already there, or a new one.
      final used = <int>{
        for (final other in steps) ?other.groupId,
        for (final exercise in session.form.exercises) ?exercise.groupId,
      };
      final groupId = first.first.group != null && first.first.groupId != null
          ? first.first.groupId!
          : second.first.group != null && second.first.groupId != null
          ? second.first.groupId!
          : (used.isEmpty ? 0 : used.reduce((a, b) => a > b ? a : b)) + 1;

      // Each member's warm-ups, and its units: a work set and its drops.
      final members = <Exercise>[];
      for (final other in block) {
        if (!members.contains(other.exercise)) {
          members.add(other.exercise);
        }
      }
      final warmups = {for (final exercise in members) exercise: <int>[]};
      final units = {for (final exercise in members) exercise: <List<int>>[]};
      for (var i = start; i < end; i++) {
        final other = steps[i];
        if (other.warmup) {
          warmups[other.exercise]!.add(i);
        } else if (other.drop && units[other.exercise]!.isNotEmpty) {
          units[other.exercise]!.last.add(i);
        } else {
          units[other.exercise]!.add([i]);
        }
      }
      var rounds = 1;
      for (final list in units.values) {
        if (list.length > rounds) {
          rounds = list.length;
        }
      }

      // The steps from [from] on, round by round. A member's warm-ups go
      // right before its first set still to do.
      final order = <int>[];
      final warmedUp = <Exercise>{};
      for (var round = 0; round < rounds; round++) {
        for (final (member, exercise) in members.indexed) {
          final list = units[exercise]!;
          if (round >= list.length) {
            continue;
          }
          final pending = [
            for (final i in list[round])
              if (i >= from) i,
          ];
          if (pending.isEmpty) {
            continue;
          }
          if (warmedUp.add(exercise)) {
            order.addAll([
              for (final i in warmups[exercise]!)
                if (i >= from) i,
            ]);
          }
          for (final (k, i) in pending.indexed) {
            final last = k == pending.length - 1;
            final closesRound = !members
                .skip(member + 1)
                .any((later) => round < units[later]!.length);
            steps[i].restSeconds = !last || !closesRound
                ? 0
                : round == rounds - 1
                ? finalRest
                : roundRest;
          }
          order.addAll(pending);
        }
      }
      for (final exercise in members) {
        if (!warmedUp.contains(exercise)) {
          order.addAll([
            for (final i in warmups[exercise]!)
              if (i >= from) i,
          ]);
        }
      }
      for (var i = from; i < end; i++) {
        if (!order.contains(i)) {
          order.add(i);
        }
      }

      // Everyone gets the group, its member number and round.
      for (final (member, exercise) in members.indexed) {
        final list = units[exercise]!;
        for (final (round, unit) in list.indexed) {
          for (final i in unit) {
            steps[i].group = (
              letter: '',
              member: member + 1,
              round: round + 1,
              rounds: rounds,
            );
          }
        }
        final firstRound = list.indexWhere((unit) => unit.last >= from);
        for (final i in warmups[exercise]!) {
          steps[i].group = (
            letter: '',
            member: member + 1,
            round: firstRound < 0 ? 1 : firstRound + 1,
            rounds: rounds,
          );
        }
      }
      for (final other in block) {
        other.groupId = groupId;
      }
      final reordered = [for (final i in order) steps[i]];
      steps.replaceRange(from, end, reordered);
      _relabelGroups(steps);
      session.viewIndex = null;
    });
  }

  /// Gives each group its letter again, in workout order: A, B, C…
  static void _relabelGroups(List<AutopilotStep> steps) {
    final letters = groupLetters([
      for (final step in steps)
        if (step.group != null) step.groupId,
    ]);
    for (final step in steps) {
      final group = step.group;
      final id = step.groupId;
      if (group != null && id != null) {
        step.group = (
          letter: letters[id]!,
          member: group.member,
          round: group.round,
          rounds: group.rounds,
        );
      }
    }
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
      ..error = null
      ..paused = false
      .._clearHold();
    if (session.index < session.steps.length - 1) {
      session
        ..index += 1
        ..phase = AutopilotPhase.perform
        ..canExtendRest = fromRest;
      final previous = session.steps[session.index - 1];
      final next = session.current;
      // Autopilot chains the timed sets of one exercise: after the rest
      // the next one gets ready and starts on its own. A set for reps or
      // another exercise stops the chain.
      if (fromRest &&
          session.autopilot &&
          next.exercise.timed &&
          !next.done &&
          previous.exercise == next.exercise &&
          previous.exercise.timed) {
        _prepare(session);
      }
    } else {
      session.phase = AutopilotPhase.finished;
    }
    _emit();
  }

  /// Does [step] and the open sets of its exercise after it with equipment
  /// item [id]. Their weight comes from the last time with that item.
  Future<void> setEquipment(AutopilotStep step, int? id) async {
    final session = state;
    if (session == null || step.equipmentId == id) {
      return;
    }
    final from = session.steps.indexOf(step);
    final targets = [
      for (final other in session.steps.skip(from < 0 ? 0 : from))
        if (other.exercise == step.exercise && (!other.done || other == step))
          other,
    ];
    double? weight;
    if (id != null) {
      final repository = await ref.read(repositoryProvider.future);
      weight = await repository.lastWeightWith(
        step.exercise,
        id,
        beforeIso: formatIsoDate(session.form.day),
      );
    }
    if (state != session) {
      return;
    }
    for (final other in targets) {
      other.equipmentId = id;
      if (weight != null && !other.done && !other.warmup && !other.drop) {
        other
          ..weight = weight
          ..edited = true;
      }
    }
    _emit();
    if (step.done) {
      await logSet(step);
    }
  }

  /// Seconds of get-ready before an automatic timed set.
  int get _prepSeconds => ref.read(restAlertSettingsProvider).prepSeconds;

  void _prepare(AutopilotSession session) {
    final prep = _prepSeconds;
    if (prep <= 0) {
      _startHold(session);
      return;
    }
    session
      .._clearHold()
      .._prepEndsAt = clock.now().add(Duration(seconds: prep));
    _startTicker();
  }

  /// Starts the timed set on screen. With autopilot it gets ready first.
  void beginHold() {
    final session = state;
    if (session == null ||
        session.phase != AutopilotPhase.perform ||
        session.viewIndex != null ||
        session.holding ||
        session.preparing) {
      return;
    }
    final step = session.current;
    if (!step.exercise.timed || step.done) {
      return;
    }
    session.paused = false;
    if (session.autopilot) {
      _prepare(session);
    } else {
      _startHold(session);
    }
    _emit();
  }

  /// Skips the rest of the get-ready and starts the timed set.
  void startHoldNow() {
    final session = state;
    if (session == null || !session.preparing) {
      return;
    }
    _startHold(session);
    _emit();
  }

  void _startHold(AutopilotSession session) {
    session
      .._clearHold()
      ..paused = false
      ..holdTarget = session.current.displayReps
      .._holdStartedAt = clock.now();
    _startTicker();
  }

  /// Adds [seconds] to the timed set being held. Negative values shorten it.
  void addHold(int seconds) {
    final session = state;
    final target = session?.holdTarget;
    if (session == null || target == null) {
      return;
    }
    final next = target + seconds;
    session.holdTarget = next < 1 ? 1 : next;
    _emit();
  }

  /// Ends the timed set: the time held is its reps (seconds), then on to the
  /// rest as with any set. Stopping early keeps the real time.
  Future<void> finishHold() async {
    final session = state;
    if (session == null) {
      return;
    }
    if (session.preparing) {
      session
        .._clearHold()
        ..paused = false;
      _emit();
      return;
    }
    final target = session.holdTarget;
    if (target == null) {
      return;
    }
    final elapsed = (session.holdElapsed.inMilliseconds / 1000).round();
    final held = elapsed > target ? target : elapsed;
    session
      .._clearHold()
      ..paused = false;
    _stopTicker();
    final step = session.current;
    if (held != step.displayReps) {
      await editSet(step, step.displayKg, held, rpe: step.rpe);
    }
    await finishSet();
  }

  /// Pauses whatever counts down: the rest, the get-ready or the timed set.
  void pause() {
    final session = state;
    if (session == null || session.paused) {
      return;
    }
    if (session.holdRunning) {
      session
        .._holdBanked = session.holdElapsed
        .._holdStartedAt = null;
    } else if (session._prepEndsAt != null) {
      session
        .._prepLeft = session.prepRemaining
        .._prepEndsAt = null;
    } else if (session.phase == AutopilotPhase.rest &&
        session._restStartedAt != null &&
        !session.restOver) {
      session
        ..restBudget = session.restRemaining
        .._restStartedAt = null;
    } else {
      return;
    }
    session.paused = true;
    _stopTicker();
    _emit();
  }

  /// Picks up where [pause] left off.
  void resume() {
    final session = state;
    if (session == null || !session.paused) {
      return;
    }
    session.paused = false;
    final now = clock.now();
    if (session.holding) {
      session._holdStartedAt = now;
    } else if (session._prepLeft != null) {
      session
        .._prepEndsAt = now.add(session._prepLeft!)
        .._prepLeft = null;
    } else if (session.phase == AutopilotPhase.rest) {
      session._restStartedAt = now;
    }
    _startTicker();
    _emit();
  }

  /// Buzzes and sounds the end of a timed set, as the alert settings say.
  void _alertHoldEnd() {
    final settings = ref.read(restAlertSettingsProvider);
    if (settings.vibration) {
      unawaited(HapticFeedback.heavyImpact());
    }
    if (settings.sound) {
      unawaited(SystemSound.play(SystemSoundType.alert));
    }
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
  Future<void> addWarmup(double weightKg, int reps) async {
    final session = state;
    if (session == null || !canAddWarmup) {
      return;
    }
    await addSet(session.current, weightKg: weightKg, reps: reps, warmup: true);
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
  /// do in this session. Done sets stay as they are. With [toRoutine] the
  /// workout swaps it too, from now on.
  Future<void> swapExercise(Exercise exercise, {bool toRoutine = false}) async {
    final session = state;
    if (session == null || !canSwap) {
      return;
    }
    final steps = session.steps;
    final from = session.current.exercise;
    if (from == exercise) {
      return;
    }
    await _restructure(
      'Swapped exercise',
      exercise,
      () {
        var end = session.index;
        while (end < steps.length && steps[end].exercise == from) {
          end++;
        }
        final moved = [
          for (var index = session.index; index < end; index++)
            if (!steps[index].done) steps[index],
        ];
        // The new exercise gets its own log: number its sets after any
        // already logged for it today, warm-ups first.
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
      },
      routine: toRoutine
          ? (repository) => repository.replaceWorkoutExercise(
              workoutId: session.form.workoutId,
              from: from,
              to: exercise,
            )
          : null,
    );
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
    await _restructure(
      warmup ? 'Marked as warm-up' : 'Marked as work set',
      step.exercise,
      () {
        step.warmup = warmup;
        if (warmup) {
          step.rpe = null;
        }
      },
      after: step.done ? () => _saveStep(session, step) : null,
    );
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
      label: 'Cleared set',
      exercise: step.exercise,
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
    try {
      await _mutate(
        (repository) => _saveStepWith(repository, session, step),
        label: step.done ? 'Edited set' : 'Logged set',
        exercise: step.exercise,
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

  Future<void> _saveStep(AutopilotSession session, AutopilotStep step) =>
      _mutate((repository) => _saveStepWith(repository, session, step));

  Future<void> _saveStepWith(
    GymRepository repository,
    AutopilotSession session,
    AutopilotStep step,
  ) {
    final form = session.form;
    return repository.saveStrengthSet(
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
      drop: step.drop,
      rpe: step.rpe,
      range: step.range,
      completedAt: session.live ? clock.now() : null,
      startedAt: session.startedAt,
      equipmentId: step.equipmentId,
    );
  }

  /// Runs [action] on the repository and reloads what screens show. With a
  /// [label] the change goes in the day's history so it can be undone.
  Future<void> _mutate(
    Future<void> Function(GymRepository repository) action, {
    String? label,
    Exercise? exercise,
  }) async {
    final session = state;
    final repository = await ref.read(repositoryProvider.future);
    if (label != null && session != null) {
      await repository.recordDayChange(
        routineId: session.form.routineId,
        day: session.form.day,
        label: label,
        exercise: exercise,
        action: () => action(repository),
      );
    } else {
      await action(repository);
    }
    ref.read(dataRevisionProvider.notifier).bump();
  }

  /// The sets of [session] as the day's own plan, with the cardio of the
  /// workout where it was.
  static List<DayPlanExercise> planOf(AutopilotSession session) {
    final byExercise = <Exercise, List<AutopilotStep>>{};
    for (final step in session.steps) {
      byExercise.putIfAbsent(step.exercise, () => []).add(step);
    }
    final strength = [
      for (final MapEntry(key: exercise, value: steps) in byExercise.entries)
        DayPlanExercise(
          exercise: exercise,
          origin: steps.first.origin,
          groupId: steps.first.groupId,
          sets: [
            for (final step in [
              ...steps,
            ]..sort((a, b) => a.setIndex.compareTo(b.setIndex)))
              PlannedSet(
                // A set still to do keeps what the lifter set for it.
                reps: step.done ? step.placeholderReps : step.displayReps,
                repsMax: step.warmup || step.drop
                    ? null
                    : step.placeholderRepsMax,
                weightKg: step.done ? step.placeholderKg : step.displayKg,
                warmup: step.warmup,
                drop: step.drop,
              ),
          ],
        ),
    ];
    final plan = [...strength];
    for (final (index, exercise) in session.form.exercises.indexed) {
      if (exercise.exercise.kind == ExerciseKind.strength) {
        continue;
      }
      plan.insert(
        index.clamp(0, plan.length),
        DayPlanExercise(
          exercise: exercise.exercise,
          origin: exercise.origin,
          sets: const [],
        ),
      );
    }
    return plan;
  }

  Future<void> _savePlan(AutopilotSession session) => _mutate(
    (repository) => repository.saveDayPlan(
      routineId: session.form.routineId,
      day: session.form.day,
      workoutId: session.form.workoutId,
      plan: planOf(session),
    ),
  );

  /// Changes the structure of the workout: [change] edits the steps, then
  /// the day's plan is saved (with [before] and [after] run against the
  /// log around it, and [routine] against the routine) as one change of
  /// the day's history.
  Future<void> _restructure(
    String label,
    Exercise? exercise,
    void Function() change, {
    Future<void> Function(GymRepository repository)? before,
    Future<void> Function()? after,
    Future<void> Function(GymRepository repository)? routine,
  }) async {
    final session = state;
    if (session == null) {
      return;
    }
    try {
      await _mutate(
        (repository) async {
          await before?.call(repository);
          change();
          renumberSteps(session.steps);
          await repository.saveDayPlan(
            routineId: session.form.routineId,
            day: session.form.day,
            workoutId: session.form.workoutId,
            plan: planOf(session),
          );
          await routine?.call(repository);
        },
        label: label,
        exercise: exercise,
      );
      session.error = null;
    } on ArgumentError catch (error) {
      session.error = error;
    }
    _emit();
    await after?.call();
  }

  /// Removes [step] from today's workout. A done set leaves the log too,
  /// and the sets after it move up.
  Future<void> removeStep(AutopilotStep step) async {
    final session = state;
    if (session == null || !session.steps.contains(step)) {
      return;
    }
    final form = session.form;
    await _restructure(
      'Removed set',
      step.exercise,
      before: step.done
          ? (repository) => repository.deleteStrengthSet(
              routineId: form.routineId,
              loggedOn: form.day,
              exercise: step.exercise,
              setIndex: step.setIndex,
            )
          : null,
      () {
        final at = session.steps.indexOf(step);
        session.steps.removeAt(at);
        for (final other in session.steps) {
          if (other.exercise == step.exercise &&
              other.setIndex > step.setIndex) {
            other.setIndex -= 1;
          }
        }
        if (at < session.index) {
          session.index -= 1;
        }
        session.viewIndex = null;
        if (session.steps.isEmpty) {
          session.phase = AutopilotPhase.finished;
          session.index = 0;
        } else if (session.index >= session.steps.length) {
          session.phase = AutopilotPhase.finished;
          session.index = session.steps.length - 1;
        } else if (at == session.index &&
            session.phase == AutopilotPhase.perform &&
            session.current.done) {
          // The set on screen went: show the first one still to do.
          final open = session.steps.indexWhere((other) => !other.done);
          if (open < 0) {
            session.phase = AutopilotPhase.finished;
          } else {
            session.index = open;
          }
        }
      },
    );
  }

  /// Adds a set to the exercise of [like], with its weight and reps
  /// unless given. A warm-up goes after the exercise's warm-ups, before its
  /// work sets; a work set goes after the last one.
  Future<void> addSet(
    AutopilotStep like, {
    double? weightKg,
    int? reps,
    bool warmup = false,
  }) async {
    final session = state;
    if (session == null) {
      return;
    }
    final steps = session.steps;
    final exercise = like.exercise;
    final mine = [
      for (final step in steps)
        if (step.exercise == exercise) step,
    ];
    final works = [
      for (final step in mine)
        if (!step.warmup && !step.drop) step,
    ];
    final warmups = [
      for (final step in mine)
        if (step.warmup) step,
    ];
    final last = (warmup ? warmups.lastOrNull : works.lastOrNull) ?? like;
    final setIndex = warmup ? warmups.length : mine.length;
    final form = session.form;
    await _restructure(
      warmup ? 'Added warm-up' : 'Added set',
      exercise,
      before: warmup
          ? (repository) => repository.openSetSlot(
              routineId: form.routineId,
              loggedOn: form.day,
              exercise: exercise,
              setIndex: setIndex,
            )
          : null,
      () {
        for (final step in mine) {
          if (step.setIndex >= setIndex) {
            step.setIndex += 1;
          }
        }
        // In the list: right after the last set of the same kind, or before
        // the first work set for a first warm-up.
        var at = warmup && warmups.isEmpty
            ? steps.indexOf(works.firstOrNull ?? like)
            : steps.indexOf(last) + 1;
        // Never behind the set on screen.
        if (at <= session.index && session.phase != AutopilotPhase.finished) {
          final behind =
              session.phase == AutopilotPhase.rest || steps[session.index].done;
          at = behind ? session.index + 1 : session.index;
        }
        final added = AutopilotStep(
          exercise: exercise,
          origin: like.origin,
          groupId: like.groupId,
          setIndex: setIndex,
          setCount: like.setCount,
          placeholderKg: weightKg ?? last.displayKg,
          placeholderReps: reps ?? last.displayReps,
          placeholderRepsMax: warmup ? null : last.placeholderRepsMax,
          restSeconds: warmup
              ? (warmups.lastOrNull?.restSeconds ??
                    works.firstOrNull?.restSeconds ??
                    like.restSeconds)
              : last.restSeconds,
          targetReps: like.targetReps,
          warmup: warmup,
          done: false,
          equipmentId: like.equipmentId,
        )..group = like.group;
        if (!warmup && works.length > 1) {
          // The old last set now rests like the sets in between; the new
          // one takes the rest before the next exercise.
          last.restSeconds = works[works.length - 2].restSeconds;
        }
        steps.insert(at.clamp(0, steps.length), added);
        if (session.phase == AutopilotPhase.finished) {
          session
            ..phase = AutopilotPhase.perform
            ..index = steps.indexOf(added);
        }
      },
    );
  }

  /// Adds a drop after [like] (and after the drops that already follow
  /// it), at [weightKg] for [reps]: by default 80 % of its weight.
  Future<void> addDrop(
    AutopilotStep like, {
    double? weightKg,
    int? reps,
  }) async {
    final session = state;
    if (session == null || like.warmup) {
      return;
    }
    final steps = session.steps;
    final exercise = like.exercise;
    var after = steps.indexOf(like);
    while (after + 1 < steps.length &&
        steps[after + 1].exercise == exercise &&
        steps[after + 1].drop) {
      after++;
    }
    final tail = steps[after];
    final setIndex = tail.setIndex + 1;
    final form = session.form;
    await _restructure(
      'Added drop',
      exercise,
      before: (repository) => repository.openSetSlot(
        routineId: form.routineId,
        loggedOn: form.day,
        exercise: exercise,
        setIndex: setIndex,
      ),
      () {
        for (final step in steps) {
          if (step.exercise == exercise && step.setIndex >= setIndex) {
            step.setIndex += 1;
          }
        }
        final added = AutopilotStep(
          exercise: exercise,
          origin: like.origin,
          groupId: like.groupId,
          setIndex: setIndex,
          setCount: like.setCount,
          placeholderKg: weightKg ?? dropWeight(tail.displayKg, 80),
          placeholderReps: reps ?? like.displayReps,
          restSeconds: tail.restSeconds,
          targetReps: like.targetReps,
          drop: true,
          done: false,
          equipmentId: tail.equipmentId,
        )..group = like.group;
        tail.restSeconds = 0;
        var at = after + 1;
        if (at <= session.index && session.phase != AutopilotPhase.finished) {
          final behind =
              session.phase == AutopilotPhase.rest || steps[session.index].done;
          at = behind ? session.index + 1 : session.index;
        }
        steps.insert(at, added);
        if (session.phase == AutopilotPhase.finished) {
          session
            ..phase = AutopilotPhase.perform
            ..index = at;
        }
      },
    );
  }

  /// During the rest after [like], adds a drop to it and goes straight to
  /// the drop: a drop has no rest before it.
  Future<void> addDropNow(
    AutopilotStep like, {
    double? weightKg,
    int? reps,
  }) async {
    final session = state;
    if (session == null) {
      return;
    }
    final resting =
        session.phase == AutopilotPhase.rest && session.current == like;
    await addDrop(like, weightKg: weightKg, reps: reps);
    if (resting &&
        state == session &&
        session.phase == AutopilotPhase.rest &&
        session.upcoming?.drop == true) {
      goToNextSet();
      session.canExtendRest = false;
      _emit();
    }
  }

  /// Adds [exercise] to today's workout with [sets] sets of [reps] at
  /// [weightKg]: right after the current exercise, or at the end with
  /// [atEnd]. It goes outside any superset. With [toRoutine] the workout
  /// gets it too, from now on.
  Future<void> addExercise(
    Exercise exercise, {
    required int sets,
    required int reps,
    required double weightKg,
    bool atEnd = false,
    bool toRoutine = false,
  }) async {
    final session = state;
    if (session == null ||
        sets < 1 ||
        session.steps.any((step) => step.exercise == exercise)) {
      return;
    }
    final steps = session.steps;
    final rest = steps.isEmpty
        ? defaultRestSeconds
        : steps
              .firstWhere((step) => !step.warmup, orElse: () => steps.first)
              .restSeconds;
    await _restructure(
      'Added exercise',
      exercise,
      () {
        var at = steps.length;
        if (!atEnd && session.phase != AutopilotPhase.finished) {
          at = firstMovableStep;
        }
        steps.insertAll(at, [
          for (var index = 0; index < sets; index++)
            AutopilotStep(
              exercise: exercise,
              setIndex: index,
              setCount: sets,
              placeholderKg: weightKg,
              placeholderReps: reps,
              restSeconds: index == sets - 1
                  ? defaultExerciseRestSeconds
                  : rest,
              targetReps: reps,
              done: false,
            ),
        ]);
        if (session.phase == AutopilotPhase.finished) {
          session
            ..phase = AutopilotPhase.perform
            ..index = at;
        }
      },
      routine: toRoutine
          ? (repository) => repository.addExercise(
              workoutId: session.form.workoutId,
              exercise: exercise,
              sets: sets,
              reps: reps,
              targetWeightKg: weightKg,
            )
          : null,
    );
  }

  /// Turns a done work set into a warm-up and keeps the planned number of
  /// work sets: a work set like it is added at the end of the exercise.
  Future<void> warmupKeepingWorkSets(AutopilotStep step) async {
    final session = state;
    if (session == null || step.warmup) {
      return;
    }
    await setWarmup(step, true);
    await addSet(step, weightKg: step.displayKg, reps: step.placeholderReps);
  }

  /// Undoes the last change to today's workout, or every change back to
  /// change [id]. Returns the change undone.
  Future<DayChange?> undo({int? id}) async {
    final session = state;
    if (session == null) {
      return null;
    }
    final repository = await ref.read(repositoryProvider.future);
    final undone = await repository.undoDayChange(
      routineId: session.form.routineId,
      day: session.form.day,
      id: id,
    );
    if (undone != null) {
      await reload();
      ref.read(dataRevisionProvider.notifier).bump();
    }
    return undone;
  }

  /// Rebuilds the workout from the log and the day's plan, after a change
  /// made elsewhere (the log screen, undo). The set on screen and the rest
  /// keep going where they can.
  Future<void> reload() async {
    final session = state;
    if (session == null) {
      return;
    }
    final repository = await ref.read(repositoryProvider.future);
    final form = await repository.loadLogForm(
      ref.read(clockProvider)(),
      routineId: session.form.routineId,
      day: session.form.day,
    );
    if (state != session) {
      return;
    }
    if (form == null) {
      end();
      return;
    }
    String key(AutopilotStep step) =>
        '${step.exercise.storageKey}/${step.setIndex}';
    final old = {for (final step in session.steps) key(step): step};
    final current = session.steps.isEmpty ? null : key(session.current);
    final steps = AutopilotSession.stepsFor(form);
    for (final step in steps) {
      final before = old[key(step)];
      if (before != null && !step.done && before.edited && !before.done) {
        step
          ..weight = before.weight
          ..reps = before.reps
          ..rpe = before.rpe
          ..edited = true;
      }
      if (before != null && !step.done) {
        step.equipmentId = before.equipmentId;
      }
    }
    final next =
        AutopilotSession(form: form, routineId: session.routineId, steps: steps)
          ..autopilot = session.autopilot
          ..startedAt = session.startedAt
          ..history = session.history
          ..restBudget = session.restBudget
          .._restStartedAt = session._restStartedAt
          ..canExtendRest = session.canExtendRest;
    final kept = steps.indexWhere((step) => key(step) == current);
    final open = steps.indexWhere((step) => !step.done);
    if (steps.isEmpty) {
      next.phase = AutopilotPhase.finished;
    } else if (session.phase == AutopilotPhase.rest && kept >= 0) {
      next
        ..phase = AutopilotPhase.rest
        ..index = kept;
    } else if (session.phase == AutopilotPhase.perform &&
        kept >= 0 &&
        !steps[kept].done) {
      next
        ..phase = AutopilotPhase.perform
        ..index = kept;
    } else if (open >= 0) {
      next
        ..phase = AutopilotPhase.perform
        ..index = open;
    } else {
      next
        ..phase = AutopilotPhase.finished
        ..index = steps.length - 1;
    }
    final sameStep = next.phase == session.phase && kept == next.index;
    if (sameStep) {
      next
        ..paused = session.paused
        .._holdStartedAt = session._holdStartedAt
        .._holdBanked = session._holdBanked
        ..holdTarget = session.holdTarget
        .._prepEndsAt = session._prepEndsAt
        .._prepLeft = session._prepLeft;
    }
    if (next.phase != AutopilotPhase.rest &&
        !(sameStep && (next.holding || next.preparing))) {
      next._restStartedAt = null;
      _stopTicker();
    }
    state = next;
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
    if (session == null || session.paused) {
      _stopTicker();
      return;
    }
    final prepEnds = session._prepEndsAt;
    if (prepEnds != null) {
      if (!clock.now().isBefore(prepEnds)) {
        _startHold(session);
      }
      _emit();
      return;
    }
    if (session.holdRunning) {
      if (session.holdRemaining <= Duration.zero) {
        _alertHoldEnd();
        unawaited(finishHold());
      } else {
        _emit();
      }
      return;
    }
    if (session.phase != AutopilotPhase.rest) {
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
