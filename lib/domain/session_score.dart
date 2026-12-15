import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';

/// One work set: what it aimed at and what was done.
class ScoredSet {
  const ScoredSet({
    required this.minReps,
    required this.topReps,
    required this.targetKg,
    this.reps,
    this.kg,
    this.checkWeight = true,
  });

  /// Bottom of the rep range, or the fixed rep count. Reaching it is on
  /// target.
  final int minReps;

  /// Top of the rep range, or the fixed rep count. Rep and volume targets
  /// use it.
  final int topReps;
  final double targetKg;

  /// Null while the set is not done.
  final int? reps;
  final double? kg;

  /// False for a substitute done instead of the planned lift: its weight
  /// can't be compared, only its reps.
  final bool checkWeight;

  bool get done => reps != null;
  bool get isRange => topReps > minReps;

  bool get onTarget =>
      done &&
      reps! >= minReps &&
      (!checkWeight || (kg ?? 0) >= targetKg - 0.001);

  /// Reps short of the bottom of the range (negative), or zero.
  int get missingReps => done && reps! < minReps ? reps! - minReps : 0;

  /// Kilograms off the target. Zero when the weight is not checked.
  double get kgDelta => done && checkWeight ? (kg ?? 0) - targetKg : 0;
}

/// The work sets of one exercise of a session.
class ExerciseScore {
  const ExerciseScore({
    required this.exercise,
    required this.sets,
    this.substitute,
  });

  /// The exercise of the plan.
  final Exercise exercise;

  /// Done in its place this time, if any.
  final Exercise? substitute;
  final List<ScoredSet> sets;

  Exercise get current => substitute ?? exercise;
  int get done => sets.where((set) => set.done).length;
  int get onTarget => sets.where((set) => set.onTarget).length;
  bool get allOnTarget => sets.isNotEmpty && onTarget == sets.length;
  bool get finished => sets.isNotEmpty && done == sets.length;
}

/// How a session went against what it aimed at: reps, volume and sets on
/// target. Only strength work sets count; warm-ups, drops, timed sets and
/// cardio are left out.
class SessionScore {
  const SessionScore(this.exercises);

  final List<ExerciseScore> exercises;

  Iterable<ScoredSet> get _sets => exercises.expand((e) => e.sets);

  bool get isEmpty => exercises.every((exercise) => exercise.sets.isEmpty);

  int get reps =>
      _sets.where((set) => set.done).fold(0, (sum, set) => sum + set.reps!);
  int get targetReps => _sets.fold(0, (sum, set) => sum + set.topReps);

  double get volumeKg => _sets
      .where((set) => set.done)
      .fold(0.0, (sum, set) => sum + set.reps! * (set.kg ?? 0));
  double get targetVolumeKg =>
      _sets.fold(0.0, (sum, set) => sum + set.topReps * set.targetKg);

  int get plannedSets => _sets.length;
  int get doneSets => _sets.where((set) => set.done).length;
  int get onTarget => _sets.where((set) => set.onTarget).length;

  /// Reps done against [targetReps] in percent. Null with no target.
  double? get repsPercent => targetReps == 0 ? null : reps / targetReps * 100;

  /// Volume against [targetVolumeKg] in percent. Null with no target.
  double? get volumePercent =>
      targetVolumeKg <= 0 ? null : volumeKg / targetVolumeKg * 100;

  /// The same sets with only those done so far: targets of the sets still
  /// to do are left out, for a running total.
  SessionScore get soFar => SessionScore([
    for (final exercise in exercises)
      ExerciseScore(
        exercise: exercise.exercise,
        substitute: exercise.substitute,
        sets: [
          for (final set in exercise.sets)
            if (set.done) set,
        ],
      ),
  ]);
}

/// Scores the log form of a day: its planned sets are the targets and its
/// logged sets what was done.
SessionScore scoreLogForm(LogFormData form) {
  return SessionScore([
    for (final seed in form.exercises)
      if (seed.exercise.kind == ExerciseKind.strength &&
          !seed.current.timed &&
          seed.strengthSets.any((set) => !set.warmup && !set.drop))
        ExerciseScore(
          exercise: seed.exercise,
          substitute: seed.substitute,
          sets: [
            for (final set in seed.strengthSets)
              if (!set.warmup && !set.drop)
                ScoredSet(
                  minReps: set.range?.min ?? set.placeholderReps,
                  topReps: set.range?.max ?? set.placeholderReps,
                  targetKg: set.placeholderKg,
                  reps: set.loggedReps,
                  kg: set.loggedKg,
                  checkWeight: seed.substitute == null,
                ),
          ],
        ),
  ]);
}

/// Estimated minutes of a workout: 45 s a work set, the rest between sets
/// and the rest between exercises.
int estimateMinutes(List<PrescribedExercise> exercises) {
  var seconds = 0;
  var count = 0;
  for (final exercise in exercises) {
    if (exercise.exercise.kind != ExerciseKind.strength) {
      seconds += exercise.targetDurationSeconds ?? 0;
      continue;
    }
    final sets = exercise.plannedSets.isEmpty
        ? exercise.sets
        : exercise.plannedSets.length;
    if (sets == 0) {
      continue;
    }
    if (count > 0) {
      seconds += exercise.exerciseRestSeconds;
    }
    seconds += sets * 45 + (sets - 1) * exercise.restSeconds;
    count++;
  }
  return (seconds / 60).round();
}

/// A scored session of a routine on one day.
class ScoredSession {
  const ScoredSession({
    required this.day,
    required this.workoutId,
    required this.workoutName,
    required this.score,
  });

  final DateTime day;
  final int workoutId;
  final String workoutName;
  final SessionScore score;
}

/// One day of [WeekSummary].
class WeekSummaryDay {
  const WeekSummaryDay({
    required this.date,
    required this.volumeKg,
    required this.planned,
    required this.logged,
    required this.isToday,
  });

  final DateTime date;
  final double volumeKg;

  /// The plan has a workout on this day.
  final bool planned;
  final bool logged;
  final bool isToday;
}

/// Monday to Sunday of a routine: sessions done against planned, volume
/// against the week before and reps done against their targets.
class WeekSummary {
  const WeekSummary({
    required this.days,
    required this.previousVolumeKg,
    required this.reps,
    required this.targetReps,
  });

  final List<WeekSummaryDay> days;
  final double previousVolumeKg;
  final int reps;
  final int targetReps;

  int get done => days.where((day) => day.logged).length;
  int get planned => days.where((day) => day.planned || day.logged).length;
  double get volumeKg => days.fold(0.0, (sum, day) => sum + day.volumeKg);

  /// Change against last week in percent. Null when last week had none.
  double? get volumeChange => previousVolumeKg <= 0
      ? null
      : (volumeKg - previousVolumeKg) / previousVolumeKg * 100;

  double? get repsPercent => targetReps == 0 ? null : reps / targetReps * 100;
}
