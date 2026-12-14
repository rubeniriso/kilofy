/// Personal records of one exercise, from its logged work sets.
library;

/// Rep counts the records keep a best weight for.
const recordReps = [1, 3, 5, 8, 10];

/// Estimates past this many reps are too loose to count.
const maxEstimateReps = 10;

/// One logged set, as the record functions read it.
class LiftSet {
  const LiftSet({
    required this.day,
    required this.weightKg,
    required this.reps,
    this.warmup = false,
    this.drop = false,
    this.routineId,
    this.setIndex = 0,
    this.bodyweightKg,
    this.timed = false,
    this.equipmentId,
  });

  /// The user's equipment item the set was done with. Null for none.
  final int? equipmentId;

  /// Day the set was logged, at midnight.
  final DateTime day;
  final double weightKg;
  final int reps;
  final bool warmup;

  /// A drop set: counts for volume, not for records or set counts.
  final bool drop;
  final int? routineId;
  final int setIndex;

  /// For bodyweight lifts: the user's weight that day, when logged. The
  /// set's [weightKg] is then the ballast (or minus the assistance).
  final double? bodyweightKg;

  /// Held for time: [reps] are seconds. Only the longest hold is a record,
  /// and it moves no volume.
  final bool timed;

  /// Counts for records: a positive weight (ballast for bodyweight lifts),
  /// or any hold for timed sets.
  bool get counts => !warmup && !drop && reps > 0 && (timed || weightKg > 0);

  /// A work set with reps, whatever its weight.
  bool get isWork => !warmup && !drop && reps > 0;

  /// Counts for volume: also bodyweight sets once the body weight is known.
  bool get countsForVolume =>
      !timed && !warmup && reps > 0 && (bodyweightKg != null || weightKg > 0);

  /// Weight × reps. Bodyweight lifts move the body plus ballast, or minus
  /// assistance, when the body weight is known.
  double get volume {
    if (timed) {
      return 0;
    }
    final body = bodyweightKg;
    if (body == null) {
      return weightKg * reps;
    }
    final moved = body + weightKg;
    return (moved < 0 ? 0.0 : moved) * reps;
  }
}

/// Estimated one-rep max with the Epley formula. Null past
/// [maxEstimateReps] reps or for an empty set.
double? epley(double weightKg, int reps) {
  if (reps <= 0 || weightKg <= 0 || reps > maxEstimateReps) {
    return null;
  }
  if (reps == 1) {
    return weightKg;
  }
  return weightKg * (1 + reps / 30);
}

/// What a set can beat.
enum RecordKind { estimatedMax, heaviest, bestSet, repMax, longestHold }

/// A record a set beat, with the value it had before (null for none).
class RecordBreak {
  const RecordBreak(this.kind, this.value, this.before, {this.reps});

  final RecordKind kind;
  final double value;
  final double? before;

  /// For [RecordKind.repMax]: the rep count of the record.
  final int? reps;
}

class ExerciseRecords {
  const ExerciseRecords({
    this.estimatedMax,
    this.heaviest,
    this.bestSet,
    this.bestByReps = const {},
    this.lastRecordDay,
    this.sessions = 0,
    this.longestHold,
  });

  /// Longest timed set, in seconds.
  final int? longestHold;

  final double? estimatedMax;
  final double? heaviest;

  /// The set with the most weight × reps.
  final LiftSet? bestSet;

  /// Best weight lifted for at least each of [recordReps] reps.
  final Map<int, double> bestByReps;

  /// Last day a record was beaten. Null without history.
  final DateTime? lastRecordDay;

  /// Days with work sets.
  final int sessions;

  bool get isEmpty => heaviest == null && longestHold == null;

  /// What [set] beats over these records. An empty list for a tie, a
  /// warm-up, or a first set ever (no record to beat yet).
  List<RecordBreak> beatenBy(LiftSet set) {
    if (!set.counts || isEmpty) {
      return const [];
    }
    if (set.timed) {
      final hold = longestHold;
      return hold == null || set.reps <= hold
          ? const []
          : [
              RecordBreak(
                RecordKind.longestHold,
                set.reps.toDouble(),
                hold.toDouble(),
              ),
            ];
    }
    if (heaviest == null) {
      return const [];
    }
    final broken = <RecordBreak>[];
    final estimate = epley(set.weightKg, set.reps);
    if (estimate != null &&
        estimatedMax != null &&
        _beats(estimate, estimatedMax!)) {
      broken.add(RecordBreak(RecordKind.estimatedMax, estimate, estimatedMax));
    } else if (estimate != null && estimatedMax == null) {
      broken.add(RecordBreak(RecordKind.estimatedMax, estimate, null));
    }
    if (_beats(set.weightKg, heaviest!)) {
      broken.add(RecordBreak(RecordKind.heaviest, set.weightKg, heaviest));
    }
    final best = bestSet;
    if (best != null && _beats(set.volume, best.volume)) {
      broken.add(RecordBreak(RecordKind.bestSet, set.volume, best.volume));
    }
    for (final reps in recordReps) {
      if (set.reps < reps) {
        break;
      }
      final before = bestByReps[reps];
      if (before == null || _beats(set.weightKg, before)) {
        broken.add(
          RecordBreak(RecordKind.repMax, set.weightKg, before, reps: reps),
        );
      }
    }
    return broken;
  }

  /// These records with [set] added.
  ExerciseRecords plus(LiftSet set) {
    if (!set.counts) {
      return this;
    }
    final beaten = beatenBy(set).isNotEmpty || isEmpty;
    if (set.timed) {
      return ExerciseRecords(
        estimatedMax: estimatedMax,
        heaviest: heaviest,
        bestSet: bestSet,
        bestByReps: bestByReps,
        lastRecordDay: beaten ? set.day : lastRecordDay,
        sessions: sessions,
        longestHold: longestHold == null || set.reps > longestHold!
            ? set.reps
            : longestHold,
      );
    }
    final estimate = epley(set.weightKg, set.reps);
    return ExerciseRecords(
      estimatedMax: estimate == null
          ? estimatedMax
          : (estimatedMax == null || estimate > estimatedMax!
                ? estimate
                : estimatedMax),
      heaviest: heaviest == null || set.weightKg > heaviest!
          ? set.weightKg
          : heaviest,
      bestSet: bestSet == null || set.volume > bestSet!.volume ? set : bestSet,
      bestByReps: {
        ...bestByReps,
        for (final reps in recordReps)
          if (set.reps >= reps &&
              (bestByReps[reps] == null || set.weightKg > bestByReps[reps]!))
            reps: set.weightKg,
      },
      lastRecordDay: beaten ? set.day : lastRecordDay,
      sessions: sessions,
      longestHold: longestHold,
    );
  }
}

/// Small tolerance so 82.5 kg read back from SQLite still ties 82.5.
bool _beats(double value, double record) => value > record + 1e-9;

/// Records over [sets], in the order they were lifted.
ExerciseRecords recordsOf(Iterable<LiftSet> sets) {
  final ordered = _ordered(sets);
  var records = const ExerciseRecords();
  final days = <DateTime>{};
  for (final set in ordered) {
    if (!set.counts) {
      continue;
    }
    days.add(set.day);
    records = records.plus(set);
  }
  return ExerciseRecords(
    estimatedMax: records.estimatedMax,
    heaviest: records.heaviest,
    bestSet: records.bestSet,
    bestByReps: records.bestByReps,
    lastRecordDay: records.lastRecordDay,
    sessions: days.length,
    longestHold: records.longestHold,
  );
}

/// For each set of [day], what it beat over everything lifted before it
/// (earlier days, then earlier sets that day). Keyed by set index. Sets
/// that beat nothing are left out.
/// With [routineId], only that routine's sets are reported.
Map<int, List<RecordBreak>> recordsOnDay(
  Iterable<LiftSet> sets,
  DateTime day, {
  int? routineId,
}) {
  var records = const ExerciseRecords();
  final result = <int, List<RecordBreak>>{};
  for (final set in _ordered(sets)) {
    if (set.day.isAfter(day)) {
      break;
    }
    if (set.day == day && (routineId == null || set.routineId == routineId)) {
      final broken = records.beatenBy(set);
      if (broken.isNotEmpty) {
        result[set.setIndex] = broken;
      }
    }
    records = records.plus(set);
  }
  return result;
}

List<LiftSet> _ordered(Iterable<LiftSet> sets) {
  return sets.toList()..sort((a, b) {
    final byDay = a.day.compareTo(b.day);
    if (byDay != 0) {
      return byDay;
    }
    return a.setIndex.compareTo(b.setIndex);
  });
}
