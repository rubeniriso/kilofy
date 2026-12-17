import 'package:drift/drift.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/duration_estimate.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/records.dart';
import 'package:gym_app/domain/stats.dart';

/// One logged strength set with where it was logged.
class LoggedSetRow {
  const LoggedSetRow({
    required this.routineId,
    required this.sessionId,
    required this.workoutId,
    required this.exercise,
    required this.set,
    this.targetReps,
    this.completedAt,
  });

  final int routineId;
  final int sessionId;
  final int workoutId;
  final Exercise exercise;
  final LiftSet set;
  final int? targetReps;
  final DateTime? completedAt;
}

/// The last session of an exercise before a day.
class LastTime {
  const LastTime({required this.day, required this.sets, this.note});

  final DateTime day;

  /// Work sets, in order.
  final List<LiftSet> sets;

  /// Note of that session on this exercise, if any.
  final String? note;
}

/// One session of an exercise, for its history screen.
class HistoryEntry {
  const HistoryEntry({
    required this.day,
    required this.routineId,
    required this.routineName,
    required this.workoutName,
    required this.targetReps,
    required this.sets,
    required this.warmups,
    required this.record,
    this.note,
  });

  final DateTime day;
  final int routineId;
  final String routineName;
  final String workoutName;
  final int? targetReps;
  final List<LiftSet> sets;
  final List<LiftSet> warmups;

  /// A set of this session beat a record.
  final bool record;
  final String? note;
}

/// Records, session summaries and weekly volume.
extension StatsQueries on GymRepository {
  /// Every strength set with a weight, from every routine, oldest first.
  /// With [exercise], only that exercise's sets.
  Future<List<LoggedSetRow>> loggedSets({Exercise? exercise}) async {
    await loadCatalog();
    final rows = await database
        .customSelect(
          '''
      SELECT s.routine_id, s.id AS session_id, s.workout_id, s.logged_on,
             el.exercise, el.target_reps, sl.set_index, sl.reps,
             sl.weight_kg, sl.is_warmup, sl.is_drop, sl.is_timed, sl.equipment_id, sl.completed_at,
             (SELECT bw.weight_kg FROM body_weights bw
              WHERE bw.day <= s.logged_on
              ORDER BY bw.day DESC LIMIT 1) AS body_kg
      FROM set_logs sl
      JOIN exercise_logs el ON el.id = sl.exercise_log_id
      JOIN sessions s ON s.id = el.session_id
      WHERE sl.weight_kg IS NOT NULL
        ${exercise == null ? '' : 'AND el.exercise = ?'}
      ORDER BY s.logged_on, s.id, el.id, sl.set_index
    ''',
          variables: [if (exercise != null) Variable(exercise.storageKey)],
        )
        .get();
    final result = <LoggedSetRow>[];
    for (final row in rows) {
      final Exercise found;
      try {
        found = Exercise.fromStorage(row.read<String>('exercise'));
      } on ArgumentError {
        continue;
      }
      if (found.kind != ExerciseKind.strength) {
        continue;
      }
      result.add(
        LoggedSetRow(
          routineId: row.read<int>('routine_id'),
          sessionId: row.read<int>('session_id'),
          workoutId: row.read<int>('workout_id'),
          exercise: found,
          targetReps: row.readNullable<int>('target_reps'),
          completedAt: row.readNullable<DateTime>('completed_at'),
          set: LiftSet(
            day: parseIsoDate(row.read<String>('logged_on')),
            weightKg: row.read<double>('weight_kg'),
            reps: row.read<int>('reps'),
            warmup: row.read<bool>('is_warmup'),
            drop: row.read<bool>('is_drop'),
            timed: row.read<bool>('is_timed'),
            equipmentId: row.readNullable<int>('equipment_id'),
            routineId: row.read<int>('routine_id'),
            setIndex: row.read<int>('set_index'),
            bodyweightKg: found.isBodyweight
                ? row.readNullable<double>('body_kg')
                : null,
          ),
        ),
      );
    }
    return result;
  }

  /// For the session of [routineId] on [day]: the set indexes of each
  /// exercise that beat a record, with what they beat.
  Future<Map<Exercise, Map<int, List<RecordBreak>>>> sessionRecords(
    int routineId,
    DateTime day,
  ) async {
    final target = dateOnly(day);
    final rows = await loggedSets();
    final byExercise = <Exercise, List<LiftSet>>{};
    final inSession = <Exercise>{};
    for (final row in rows) {
      byExercise.putIfAbsent(row.exercise, () => []).add(row.set);
      if (row.routineId == routineId && row.set.day == target) {
        inSession.add(row.exercise);
      }
    }
    return {
      for (final exercise in inSession)
        exercise: recordsOnDay(
          byExercise[exercise]!,
          target,
          routineId: routineId,
        ),
    };
  }

  /// Records of every exercise ever lifted, most recent record first.
  Future<List<ExerciseRecordCard>> allRecords() async {
    final rows = await loggedSets();
    final byExercise = <Exercise, List<LiftSet>>{};
    for (final row in rows) {
      byExercise.putIfAbsent(row.exercise, () => []).add(row.set);
    }
    final cards = <ExerciseRecordCard>[];
    for (final entry in byExercise.entries) {
      final records = recordsOf(entry.value);
      if (records.isEmpty) {
        continue;
      }
      final lastDay = entry.value
          .where((set) => set.counts)
          .map((set) => set.day)
          .reduce((a, b) => a.isAfter(b) ? a : b);
      final latest = recordsOnDay(entry.value, lastDay);
      cards.add(
        ExerciseRecordCard(
          exercise: entry.key,
          records: records,
          newInLastSession: latest.isNotEmpty && records.sessions > 1,
          newRepRecords: {
            for (final breaks in latest.values)
              for (final broken in breaks)
                if (broken.kind == RecordKind.repMax) broken.reps!,
          },
        ),
      );
    }
    cards.sort((a, b) {
      final left = a.records.lastRecordDay!;
      final right = b.records.lastRecordDay!;
      final byDay = right.compareTo(left);
      return byDay != 0 ? byDay : a.exercise.label.compareTo(b.exercise.label);
    });
    return cards;
  }

  /// Everything the end-of-workout screen shows for the session of
  /// [routineId] on [day]. Null when nothing was logged that day.
  Future<SessionSummary?> sessionSummary(int routineId, DateTime day) async {
    final target = dateOnly(day);
    final session =
        await (database.select(database.sessions)..where(
              (row) =>
                  row.routineId.equals(routineId) &
                  row.loggedOn.equals(formatIsoDate(target)),
            ))
            .getSingleOrNull();
    if (session == null) {
      return null;
    }
    final workout = await (database.select(
      database.workouts,
    )..where((row) => row.id.equals(session.workoutId))).getSingle();
    final rows = await loggedSets();
    final mine = rows.where((row) => row.sessionId == session.id).toList();

    // The last earlier session of the same workout, for comparisons.
    final earlier = rows
        .where(
          (row) =>
              row.workoutId == session.workoutId &&
              row.set.day.isBefore(target),
        )
        .toList();
    final previousDay = earlier.isEmpty
        ? null
        : earlier
              .map((row) => row.set.day)
              .reduce((a, b) => a.isAfter(b) ? a : b);
    final previous = previousDay == null
        ? const <LoggedSetRow>[]
        : earlier.where((row) => row.set.day == previousDay).toList();

    final form = await loadLogForm(target, routineId: routineId, day: target);
    var planned = 0;
    var targetRest = 0;
    if (form != null && form.workoutId == session.workoutId) {
      for (final exercise in form.exercises) {
        if (exercise.exercise.kind == ExerciseKind.strength) {
          planned += exercise.sets;
          if (targetRest == 0) {
            targetRest = exercise.restSeconds;
          }
        }
      }
    }

    final records = await sessionRecords(routineId, target);
    final highlights = <SummaryRecord>[];
    for (final entry in records.entries) {
      RecordBreak? best;
      for (final breaks in entry.value.values) {
        for (final broken in breaks) {
          if (best == null || _rank(broken) < _rank(best)) {
            best = broken;
          } else if (_rank(broken) == _rank(best) &&
              broken.value > best.value) {
            best = broken;
          }
        }
      }
      if (best != null) {
        highlights.add(SummaryRecord(entry.key, best));
      }
    }

    final work = mine.where((row) => !row.set.warmup).toList();
    final timing = SessionTiming.of(
      startedAt: session.startedAt,
      finishedAt: session.finishedAt,
      completed: [
        for (final row in mine)
          if (row.completedAt != null) row.completedAt!,
      ],
    );
    return SessionSummary(
      routineId: routineId,
      day: target,
      workoutName: workout.name,
      timing: timing,
      gymCrowd: GymCrowd.fromValue(session.gymCrowd),
      volumeKg: volumeOf(mine.map((row) => row.set)),
      previousVolumeKg: previous.isEmpty
          ? null
          : volumeOf(previous.map((row) => row.set)),
      workSets: work.length,
      plannedSets: planned,
      warmups: mine.length - work.length,
      targetRestSeconds: targetRest,
      records: highlights,
      comparisons: compareExercises(
        [for (final row in mine) (row.exercise, row.set)],
        [for (final row in previous) (row.exercise, row.set)],
      ),
    );
  }

  /// Work sets per muscle group in the 7 days from [start], and how many
  /// sessions those days hold.
  Future<WeekVolume> weekVolume(DateTime start) async {
    final from = dateOnly(start);
    final to = addCalendarDays(from, 7);
    final rows = await loggedSets();
    final sets = <MuscleGroup, int>{};
    final sessions = <int>{};
    var tonnage = 0.0;
    for (final row in rows) {
      if (row.set.day.isBefore(from) || !row.set.day.isBefore(to)) {
        continue;
      }
      sessions.add(row.sessionId);
      if (!row.set.isWork) {
        continue;
      }
      final group = row.exercise.muscleGroup;
      sets[group] = (sets[group] ?? 0) + 1;
      if (row.set.countsForVolume) {
        tonnage += row.set.volume;
      }
    }
    return WeekVolume(
      start: from,
      setsByGroup: sets,
      sessions: sessions.length,
      tonnageKg: tonnage,
    );
  }

  /// Tonnage of the [weeks] weeks ending with the one starting [last].
  Future<List<WeekTonnage>> weeklyTonnage(
    DateTime last, {
    int weeks = 6,
  }) async {
    final rows = await loggedSets();
    final starts = [
      for (var i = weeks - 1; i >= 0; i--)
        addCalendarDays(dateOnly(last), -7 * i),
    ];
    final totals = List<double>.filled(weeks, 0);
    for (final row in rows) {
      if (!row.set.countsForVolume) {
        continue;
      }
      for (var i = 0; i < weeks; i++) {
        final end = addCalendarDays(starts[i], 7);
        if (!row.set.day.isBefore(starts[i]) && row.set.day.isBefore(end)) {
          totals[i] += row.set.volume;
          break;
        }
      }
    }
    return [for (var i = 0; i < weeks; i++) WeekTonnage(starts[i], totals[i])];
  }

  /// The last session of [exercise] before [before] in any routine, with
  /// the same rep target when [targetReps] is given. With [equipmentId],
  /// the last one with that equipment item, else the last untagged one.
  Future<LastTime?> lastTime(
    Exercise exercise, {
    int? targetReps,
    required DateTime before,
    int? equipmentId,
  }) async {
    final day = dateOnly(before);
    var rows = (await loggedSets(exercise: exercise))
        .where(
          (row) =>
              row.set.day.isBefore(day) &&
              (targetReps == null ||
                  row.targetReps == null ||
                  row.targetReps == targetReps),
        )
        .toList();
    if (equipmentId != null) {
      final same = [
        for (final row in rows)
          if (row.set.equipmentId == equipmentId) row,
      ];
      rows = same.isNotEmpty
          ? same
          : [
              for (final row in rows)
                if (row.set.equipmentId == null) row,
            ];
    }
    if (rows.isEmpty) {
      return null;
    }
    final last = rows.last.sessionId;
    final session = rows.where((row) => row.sessionId == last).toList();
    final notes = await sessionNotes(
      session.first.routineId,
      session.first.set.day,
    );
    return LastTime(
      day: session.first.set.day,
      sets: [
        for (final row in session)
          if (!row.set.warmup) row.set,
      ],
      note: notes[exercise.storageKey],
    );
  }

  /// Every session of [exercise], newest first.
  Future<List<HistoryEntry>> exerciseHistory(Exercise exercise) async {
    final rows = await loggedSets(exercise: exercise);
    final routines = {
      for (final routine in await database.select(database.routines).get())
        routine.id: routine.name,
    };
    final workouts = {
      for (final workout in await database.select(database.workouts).get())
        workout.id: workout.name,
    };
    final notes = await (database.select(
      database.sessionNotes,
    )..where((row) => row.exercise.equals(exercise.storageKey))).get();
    final noteOf = {
      for (final note in notes) '${note.routineId}/${note.day}': note.body,
    };
    final bySession = <int, List<LoggedSetRow>>{};
    for (final row in rows) {
      bySession.putIfAbsent(row.sessionId, () => []).add(row);
    }
    final all = [for (final row in rows) row.set];
    final entries = <HistoryEntry>[];
    for (final session in bySession.values) {
      final first = session.first;
      final records = recordsOnDay(
        all,
        first.set.day,
        routineId: first.routineId,
      );
      entries.add(
        HistoryEntry(
          day: first.set.day,
          routineId: first.routineId,
          routineName: routines[first.routineId] ?? '',
          workoutName: workouts[first.workoutId] ?? '',
          targetReps: first.targetReps,
          sets: [
            for (final row in session)
              if (!row.set.warmup) row.set,
          ],
          warmups: [
            for (final row in session)
              if (row.set.warmup) row.set,
          ],
          record: records.isNotEmpty,
          note: noteOf['${first.routineId}/${formatIsoDate(first.set.day)}'],
        ),
      );
    }
    entries.sort((a, b) => b.day.compareTo(a.day));
    return entries;
  }
}

/// Lower ranks first in the end-of-workout list.
int _rank(RecordBreak broken) => switch (broken.kind) {
  RecordKind.heaviest => 0,
  RecordKind.repMax => 1,
  RecordKind.estimatedMax => 2,
  RecordKind.bestSet => 3,
  RecordKind.longestHold => 4,
};
