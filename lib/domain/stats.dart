import 'package:gym_app/domain/duration_estimate.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/records.dart';

/// Work sets a muscle group should get in a week.
const weeklySetsLow = 10;
const weeklySetsHigh = 20;

/// Below this many sets a week a group is marked as low.
const weeklySetsWarning = 6;

/// Duration and rests of a session, from the times it was stamped with.
class SessionTiming {
  const SessionTiming({this.start, this.end, this.averageRest});

  final DateTime? start;
  final DateTime? end;

  /// Mean gap between sets ticked off one after another.
  final Duration? averageRest;

  Duration? get duration {
    final from = start;
    final to = end;
    if (from == null || to == null || !to.isAfter(from)) {
      return null;
    }
    return to.difference(from);
  }

  /// Start and end come from Train when it stamped them, else from the
  /// first and last set ticked off. Sessions without times have neither.
  static SessionTiming of({
    DateTime? startedAt,
    DateTime? finishedAt,
    required List<DateTime> completed,
  }) {
    final times = [...completed]..sort();
    Duration? rest;
    if (times.length > 1) {
      var total = Duration.zero;
      for (var i = 1; i < times.length; i++) {
        total += times[i].difference(times[i - 1]);
      }
      rest = total ~/ (times.length - 1);
    }
    return SessionTiming(
      start: startedAt ?? (times.isEmpty ? null : times.first),
      end: finishedAt ?? (times.isEmpty ? null : times.last),
      averageRest: rest,
    );
  }
}

/// Weight × reps of the work sets.
double volumeOf(Iterable<LiftSet> sets) =>
    sets
        .where((set) => set.countsForVolume)
        .fold(0.0, (sum, set) => sum + set.volume);

/// How an exercise went against the last session of the same workout.
enum Trend { up, same, down, first }

class ExerciseComparison {
  const ExerciseComparison({
    required this.exercise,
    required this.sets,
    required this.reps,
    required this.trend,
    this.deltaKg = 0,
    this.deltaReps = 0,
  });

  final Exercise exercise;

  /// Work sets done today, and the most reps in one of them.
  final int sets;
  final int reps;
  final Trend trend;

  /// Change of the top weight. Zero when it stayed.
  final double deltaKg;

  /// Change of total reps at that weight, when the weight stayed.
  final int deltaReps;
}

/// Compares the work sets of each exercise in [today] with [before]: first
/// the heaviest weight, then, at the same weight, the reps.
List<ExerciseComparison> compareExercises(
  List<(Exercise, LiftSet)> today,
  List<(Exercise, LiftSet)> before,
) {
  Map<Exercise, List<LiftSet>> group(List<(Exercise, LiftSet)> sets) {
    final result = <Exercise, List<LiftSet>>{};
    for (final (exercise, set) in sets) {
      if (set.isWork) {
        result.putIfAbsent(exercise, () => []).add(set);
      }
    }
    return result;
  }

  final now = group(today);
  final then = group(before);
  return [
    for (final entry in now.entries)
      _compare(entry.key, entry.value, then[entry.key]),
  ];
}

ExerciseComparison _compare(
  Exercise exercise,
  List<LiftSet> now,
  List<LiftSet>? then,
) {
  final reps = now.map((set) => set.reps).reduce((a, b) => a > b ? a : b);
  if (then == null || then.isEmpty) {
    return ExerciseComparison(
      exercise: exercise,
      sets: now.length,
      reps: reps,
      trend: Trend.first,
    );
  }
  double top(List<LiftSet> sets) =>
      sets.map((set) => set.weightKg).reduce((a, b) => a > b ? a : b);
  int repsAt(List<LiftSet> sets, double kg) => sets
      .where((set) => (set.weightKg - kg).abs() < 1e-9)
      .fold(0, (sum, set) => sum + set.reps);
  final deltaKg = top(now) - top(then);
  if (deltaKg.abs() > 1e-9) {
    return ExerciseComparison(
      exercise: exercise,
      sets: now.length,
      reps: reps,
      trend: deltaKg > 0 ? Trend.up : Trend.down,
      deltaKg: deltaKg,
    );
  }
  final deltaReps = repsAt(now, top(now)) - repsAt(then, top(then));
  return ExerciseComparison(
    exercise: exercise,
    sets: now.length,
    reps: reps,
    trend: deltaReps > 0
        ? Trend.up
        : deltaReps < 0
        ? Trend.down
        : Trend.same,
    deltaReps: deltaReps,
  );
}

class SummaryRecord {
  const SummaryRecord(this.exercise, this.broken);

  final Exercise exercise;
  final RecordBreak broken;
}

class SessionSummary {
  const SessionSummary({
    required this.routineId,
    required this.day,
    required this.workoutName,
    required this.timing,
    required this.volumeKg,
    required this.previousVolumeKg,
    required this.workSets,
    required this.plannedSets,
    required this.warmups,
    required this.targetRestSeconds,
    required this.records,
    required this.comparisons,
    this.gymCrowd,
  });

  final int routineId;

  /// How full the gym was, if the lifter answered.
  final GymCrowd? gymCrowd;
  final DateTime day;
  final String workoutName;
  final SessionTiming timing;
  final double volumeKg;
  final double? previousVolumeKg;
  final int workSets;
  final int plannedSets;
  final int warmups;
  final int targetRestSeconds;
  final List<SummaryRecord> records;
  final List<ExerciseComparison> comparisons;

  /// Volume change against the last session of the workout, in percent.
  double? get volumeChange {
    final before = previousVolumeKg;
    if (before == null || before <= 0) {
      return null;
    }
    return (volumeKg - before) / before * 100;
  }
}

class ExerciseRecordCard {
  const ExerciseRecordCard({
    required this.exercise,
    required this.records,
    required this.newInLastSession,
    this.newRepRecords = const {},
  });

  final Exercise exercise;
  final ExerciseRecords records;

  /// The last session of this exercise beat a record.
  final bool newInLastSession;

  /// Rep counts whose record the last session beat.
  final Set<int> newRepRecords;
}

class WeekVolume {
  const WeekVolume({
    required this.start,
    required this.setsByGroup,
    required this.sessions,
    required this.tonnageKg,
  });

  final DateTime start;
  final Map<MuscleGroup, int> setsByGroup;
  final int sessions;
  final double tonnageKg;
}

class WeekTonnage {
  const WeekTonnage(this.start, this.kg);

  final DateTime start;
  final double kg;
}
