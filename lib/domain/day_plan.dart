import 'dart:convert';

import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';

/// One exercise of a day's own plan: what Train and the log show for that
/// day once its structure changed (sets or exercises added or removed,
/// swaps, warm-ups added on the fly). Logged sets still live in the log;
/// this only says which sets there are, in which order.
class DayPlanExercise {
  const DayPlanExercise({
    required this.exercise,
    required this.origin,
    required this.sets,
    this.groupId,
  });

  final Exercise exercise;

  /// Storage key of the workout's exercise this one stands for, so it keeps
  /// that exercise's rests and progression. Null for one added that day.
  final String? origin;

  /// Superset or circuit, as in the workout.
  final int? groupId;

  /// Every set, warm-ups first. Empty for cardio, which keeps its plan.
  final List<PlannedSet> sets;

  DayPlanExercise copyWith({
    Exercise? exercise,
    List<PlannedSet>? sets,
    int? Function()? groupId,
  }) {
    return DayPlanExercise(
      exercise: exercise ?? this.exercise,
      origin: origin,
      groupId: groupId == null ? this.groupId : groupId(),
      sets: sets ?? this.sets,
    );
  }

  static String encodeSets(List<PlannedSet> sets) => jsonEncode([
    for (final set in sets)
      {
        'r': set.reps,
        if (set.repsMax != null) 'x': set.repsMax,
        if (set.weightKg != null) 'w': set.weightKg,
        if (set.warmup) 'k': 'w',
        if (set.drop) 'k': 'd',
        if (set.dropPercent != null) 'p': set.dropPercent,
      },
  ]);

  /// Reads [encodeSets]. Anything malformed reads as no sets.
  static List<PlannedSet> decodeSets(String text) {
    final Object? data;
    try {
      data = jsonDecode(text);
    } on FormatException {
      return const [];
    }
    if (data is! List) {
      return const [];
    }
    final sets = <PlannedSet>[];
    for (final item in data) {
      if (item is! Map) {
        continue;
      }
      final reps = item['r'];
      final repsMax = item['x'];
      final weight = item['w'];
      final percent = item['p'];
      if (reps is! int || reps < 0) {
        continue;
      }
      sets.add(
        PlannedSet(
          reps: reps,
          repsMax: repsMax is int ? repsMax : null,
          weightKg: weight is num ? weight.toDouble() : null,
          warmup: item['k'] == 'w',
          drop: item['k'] == 'd',
          dropPercent: percent is num ? percent.toDouble() : null,
        ),
      );
    }
    return sets;
  }
}

/// One change made to a day's workout, which can be undone.
class DayChange {
  const DayChange({
    required this.id,
    required this.label,
    required this.detail,
    required this.at,
  });

  final int id;

  /// What it did, as an English key such as 'Removed set'.
  final String label;

  /// Storage key of the exercise it was about, or empty.
  final String detail;
  final DateTime at;
}
