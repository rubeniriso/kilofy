/// How long a workout should take, from how long past workouts took.
library;

/// Past workouts shorter or longer than this are left out: a session
/// stamped by mistake or left open overnight would skew the estimate.
const _shortest = Duration(minutes: 5);
const _longest = Duration(hours: 4);

/// How many past workouts the estimate looks at, newest first.
const durationSamples = 6;

/// One past workout: how long it took and how many sets it logged.
class PastWorkout {
  const PastWorkout({
    required this.duration,
    required this.sets,
    this.sameWorkout = true,
  });

  final Duration duration;

  /// Sets logged, warm-ups included.
  final int sets;

  /// It was the same workout of the same routine.
  final bool sameWorkout;

  bool get usable => sets > 0 && duration >= _shortest && duration <= _longest;

  Duration get perSet => duration ~/ sets;
}

/// Typical pace from past workouts, newest first in [past].
class DurationHistory {
  const DurationHistory({this.perSet, this.typical, this.samples = 0});

  /// From [past], newest first. The same workout wins over others: other
  /// workouts only count when this one has no usable past session.
  factory DurationHistory.from(List<PastWorkout> past) {
    final usable = past.where((workout) => workout.usable).toList();
    final same = usable.where((workout) => workout.sameWorkout).toList();
    final picked = (same.isNotEmpty ? same : usable)
        .take(durationSamples)
        .toList();
    if (picked.isEmpty) {
      return const DurationHistory();
    }
    return DurationHistory(
      perSet: _median([for (final workout in picked) workout.perSet]),
      typical: same.isEmpty
          ? null
          : _median([for (final workout in picked) workout.duration]),
      samples: picked.length,
    );
  }

  /// Median time per set, rests included. Null without history.
  final Duration? perSet;

  /// Median length of this same workout. Null when it was never timed.
  final Duration? typical;

  /// Past workouts the numbers come from.
  final int samples;

  /// Expected length of a workout of [sets] sets, before starting it.
  Duration? expected(int sets) {
    final pace = perSet;
    if (pace == null || sets <= 0) {
      return typical;
    }
    return pace * sets;
  }

  /// Time left with [left] of [total] sets to go, [elapsed] after the start.
  /// The pace of today's sets weighs more the further the workout goes.
  /// Without history, today's pace counts once two sets are done.
  Duration? remaining({
    required int total,
    required int left,
    required Duration elapsed,
  }) {
    if (left <= 0) {
      return Duration.zero;
    }
    final done = total - left;
    final live = done > 0 ? elapsed ~/ done : null;
    final past = perSet;
    Duration? pace;
    if (past == null) {
      pace = done >= 2 ? live : null;
    } else if (live == null) {
      pace = past;
    } else {
      final weight = done / total;
      pace = Duration(
        microseconds:
            (past.inMicroseconds * (1 - weight) + live.inMicroseconds * weight)
                .round(),
      );
    }
    return pace == null ? null : pace * left;
  }
}

Duration _median(List<Duration> values) {
  final sorted = [...values]..sort();
  final middle = sorted.length ~/ 2;
  if (sorted.length.isOdd) {
    return sorted[middle];
  }
  return (sorted[middle - 1] + sorted[middle]) ~/ 2;
}

/// How full the gym was, asked when a workout ends.
enum GymCrowd {
  empty(1),
  quiet(2),
  normal(3),
  busy(4),
  packed(5);

  const GymCrowd(this.value);

  /// Stored in `sessions.gym_crowd`.
  final int value;

  static GymCrowd? fromValue(int? value) {
    for (final crowd in values) {
      if (crowd.value == value) {
        return crowd;
      }
    }
    return null;
  }
}
