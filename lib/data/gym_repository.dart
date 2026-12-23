import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/day_plan.dart';
import 'package:gym_app/domain/duration_estimate.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/program_templates.dart';
import 'package:gym_app/domain/progression.dart';
import 'package:gym_app/domain/routine_kind.dart';
import 'package:gym_app/domain/schedule.dart';
import 'package:gym_app/domain/skipped.dart';
import 'package:gym_app/domain/template_file.dart';
import 'package:gym_app/domain/units.dart';

/// What a day adjustment changed, so it can be undone: the day rows of
/// each date it touched, as they were (null for none).
class DayAdjustment {
  const DayAdjustment(this.routineId, this.before);

  final int routineId;
  final Map<String, DayPick?> before;
}

/// A shift of the whole calendar from [from]: with positive [days] the plan
/// comes that many days later, with negative [days] that many earlier.
/// A logged session moved to another date, with the day rows both dates
/// had before, so [GymRepository.undoLoggedMove] can put it back.
class LoggedMove {
  const LoggedMove(this.routineId, this.from, this.to, this.before);

  final int routineId;
  final DateTime from;
  final DateTime to;
  final Map<String, DayPick?> before;
}

class RoutineOffset {
  const RoutineOffset({
    required this.id,
    required this.from,
    required this.days,
    required this.kind,
  });

  final int id;
  final DateTime from;
  final int days;

  /// How it was made: [RoutineOffsetKind.offset] by hand, the others from
  /// "Can't train today" and missed workouts.
  final RoutineOffsetKind kind;
}

enum RoutineOffsetKind { offset, postpone, pull }

class GymRepository {
  GymRepository(this._db);

  final AppDatabase _db;

  /// For queries kept in other files, such as `stats_queries.dart`.
  AppDatabase get database => _db;

  /// Loads this database's custom exercises. Each call rereads the table so
  /// another open database cannot leave stale names in the shared catalog.
  Future<void> loadCatalog() {
    return _readCatalog();
  }

  Future<void> _readCatalog() async {
    final rows = await _db.select(_db.customExercises).get();
    Exercise.replaceCustomExercises([
      for (final row in rows)
        Exercise(
          storageKey: row.storageKey,
          label: row.name,
          muscleGroup: MuscleGroup.fromStorage(row.muscleGroup),
          equipment: Equipment.fromStorage(row.equipment),
          kind: ExerciseKind.fromStorage(row.kind),
          custom: true,
        ),
    ]);
  }

  Future<List<Exercise>> exercises() async {
    await loadCatalog();
    return Exercise.catalog;
  }

  Future<Exercise> createExercise({
    required String name,
    required MuscleGroup muscleGroup,
    required Equipment equipment,
    required ExerciseKind kind,
  }) async {
    await loadCatalog();
    final clean = _requireName(name).replaceAll(RegExp(r'\s+'), ' ');
    final taken = Exercise.catalog.any(
      (exercise) => exercise.label.toLowerCase() == clean.toLowerCase(),
    );
    if (taken) {
      throw ArgumentError('That exercise already exists.');
    }
    final cardio = kind != ExerciseKind.strength;
    final exercise = Exercise(
      storageKey: _customKey(clean),
      label: clean,
      muscleGroup: cardio ? MuscleGroup.cardio : muscleGroup,
      equipment: equipment,
      kind: kind,
      custom: true,
    );
    await _db
        .into(_db.customExercises)
        .insert(
          CustomExercisesCompanion.insert(
            storageKey: exercise.storageKey,
            name: exercise.label,
            muscleGroup: exercise.muscleGroup.name,
            equipment: exercise.equipment.name,
            kind: Value(exercise.kind.name),
          ),
        );
    return Exercise.register(exercise);
  }

  Future<List<RoutineListItem>> listRoutines() async {
    final currentId = await currentRoutineId();
    final rows =
        await (_db.select(_db.routines)..orderBy([
              (row) => OrderingTerm.asc(row.createdAt),
              (row) => OrderingTerm.asc(row.id),
            ]))
            .get();
    return [
      for (final row in rows)
        RoutineListItem(
          id: row.id,
          name: row.name,
          isCurrent: row.id == currentId,
          isTemplate:
              row.anchorMonday != null &&
              RoutineKind.fromStorage(row.kind) != RoutineKind.customPattern,
          kind: RoutineKind.fromStorage(row.kind),
        ),
    ];
  }

  Future<int?> currentRoutineId() async {
    final row = await (_db.select(
      _db.appSettings,
    )..where((row) => row.id.equals(1))).getSingle();
    return row.currentRoutineId;
  }

  Future<int> createRoutine(
    String name, {
    RoutineKind kind = RoutineKind.staticWeek,
    WeightIncrement increment = standardIncrement,
    int restSeconds = defaultRestSeconds,
    DateTime? anchorMonday,
    DateTime? patternStart,
    ProgressionMode progressionMode = ProgressionMode.linearWeight,
    VolumeSettings volume = const VolumeSettings(),
    RpeSettings rpe = const RpeSettings(),
    DeloadSettings deload = const DeloadSettings(),
  }) {
    final cleanName = _requireName(name);
    _checkDeload(deload);
    final String? anchor;
    if (restSeconds < 0) {
      throw ArgumentError('Enter the rest.');
    }
    final step = _requireIncrement(increment);
    final pattern = kind == RoutineKind.customPattern;
    if (pattern) {
      // The start date lives in anchor_monday. It is not a template anchor.
      anchor = formatIsoDate(dateOnly(patternStart ?? DateTime.now()));
    } else if (anchorMonday == null) {
      anchor = null;
    } else {
      final day = dateOnly(anchorMonday);
      if (day.weekday != DateTime.monday) {
        throw ArgumentError('Choose a Monday.');
      }
      anchor = formatIsoDate(day);
    }
    return _db.transaction(() async {
      final id = await _db
          .into(_db.routines)
          .insert(
            RoutinesCompanion.insert(
              name: cleanName,
              anchorMonday: Value(anchor),
              kind: Value(kind.storageKey),
              incrementsEnabled: Value(step.amount > 0),
              incrementAmount: Value(step.amount),
              incrementUnit: Value(step.unit.storageKey),
              restSeconds: Value(restSeconds),
              progressionMode: Value(progressionMode.storageKey),
              volumeTarget: Value(volume.target.storageKey),
              volumeStep: Value(volume.step < 1 ? 1 : volume.step),
              volumeMaxReps: Value(volume.maxReps),
              rpeTarget: Value(rpe.target),
              rpeAdjust: Value(rpe.adjust.storageKey),
              rpeKgPerPoint: Value(rpe.kgPerPoint),
              rpeRepsPerPoint: Value(rpe.repsPerPoint),
              deloadEnabled: Value(deload.enabled),
              deloadAfter: Value(deload.after),
              deloadPercent: Value(deload.percent),
            ),
          );
      if (!pattern) {
        for (
          var weekday = DateTime.monday;
          weekday <= DateTime.sunday;
          weekday++
        ) {
          await _db
              .into(_db.routineWeekdays)
              .insert(
                RoutineWeekdaysCompanion.insert(
                  routineId: id,
                  weekday: weekday,
                  isRest: true,
                ),
              );
        }
      }
      return id;
    });
  }

  Future<void> deleteRoutine(int id) {
    return _db.transaction(() async {
      final currentId = await currentRoutineId();
      if (currentId == id) {
        await (_db.update(
          _db.appSettings,
        )..where((row) => row.id.equals(1))).write(
          const AppSettingsCompanion(currentRoutineId: Value<int?>(null)),
        );
      }

      final sessions = await (_db.select(
        _db.sessions,
      )..where((row) => row.routineId.equals(id))).get();
      for (final session in sessions) {
        await _deleteSession(session.id);
      }
      await (_db.delete(
        _db.nextAdjustments,
      )..where((row) => row.routineId.equals(id))).go();
      await (_db.delete(
        _db.trainingSlots,
      )..where((row) => row.routineId.equals(id))).go();
      await (_db.delete(
        _db.exerciseStarts,
      )..where((row) => row.routineId.equals(id))).go();
      await (_db.delete(
        _db.routineWeekdays,
      )..where((row) => row.routineId.equals(id))).go();
      await (_db.delete(
        _db.dayPicks,
      )..where((row) => row.routineId.equals(id))).go();
      await (_db.delete(
        _db.upcomingWorkouts,
      )..where((row) => row.routineId.equals(id))).go();
      await (_db.delete(
        _db.scheduleAdjustments,
      )..where((row) => row.routineId.equals(id))).go();
      await (_db.delete(
        _db.sessionNotes,
      )..where((row) => row.routineId.equals(id))).go();
      await (_db.delete(
        _db.dayPlanExercises,
      )..where((row) => row.routineId.equals(id))).go();
      await (_db.delete(
        _db.dayHistory,
      )..where((row) => row.routineId.equals(id))).go();

      final workouts = await (_db.select(
        _db.workouts,
      )..where((row) => row.routineId.equals(id))).get();
      for (final workout in workouts) {
        final exerciseRows = await (_db.select(
          _db.workoutExercises,
        )..where((row) => row.workoutId.equals(workout.id))).get();
        for (final exercise in exerciseRows) {
          await (_db.delete(
            _db.sprintIntervalTargets,
          )..where((row) => row.workoutExerciseId.equals(exercise.id))).go();
          await (_db.delete(
            _db.workoutSetTargets,
          )..where((row) => row.workoutExerciseId.equals(exercise.id))).go();
        }
        await (_db.delete(
          _db.workoutExercises,
        )..where((row) => row.workoutId.equals(workout.id))).go();
      }
      await (_db.delete(
        _db.workouts,
      )..where((row) => row.routineId.equals(id))).go();
      await (_db.delete(_db.routines)..where((row) => row.id.equals(id))).go();
    });
  }

  Future<void> setCurrentRoutine(int id) async {
    final routine = await (_db.select(
      _db.routines,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (routine == null) {
      throw ArgumentError('That routine is gone.');
    }
    await (_db.update(_db.appSettings)..where((row) => row.id.equals(1))).write(
      AppSettingsCompanion(currentRoutineId: Value(id)),
    );
  }

  Future<int> createFromTemplate({
    required String name,
    required DateTime anchorMonday,
    required Map<Exercise, double> startWeightsKg,
  }) {
    final cleanName = _requireName(name);
    final anchor = dateOnly(anchorMonday);
    if (anchor.weekday != DateTime.monday) {
      throw ArgumentError('Choose a Monday.');
    }
    final weights = <Exercise, double>{};
    for (final exercise in Exercise.strongLifts) {
      final weight = startWeightsKg[exercise];
      if (weight == null || weight < 0 || weight.isNaN || weight.isInfinite) {
        throw ArgumentError('Enter a weight for every exercise.');
      }
      weights[exercise] = roundKg(weight);
    }

    return _db.transaction(() async {
      final routineId = await _db
          .into(_db.routines)
          .insert(
            RoutinesCompanion.insert(
              name: cleanName,
              anchorMonday: Value(formatIsoDate(anchor)),
            ),
          );
      final workoutA = await _insertWorkout(
        routineId: routineId,
        name: 'Workout A',
        position: 0,
        exercises: const [
          Exercise.squat,
          Exercise.benchPress,
          Exercise.barbellRow,
        ],
        targetWeightsKg: weights,
      );
      final workoutB = await _insertWorkout(
        routineId: routineId,
        name: 'Workout B',
        position: 1,
        exercises: const [
          Exercise.squat,
          Exercise.overheadPress,
          Exercise.deadlift,
        ],
        targetWeightsKg: weights,
      );

      for (
        var weekday = DateTime.monday;
        weekday <= DateTime.sunday;
        weekday++
      ) {
        await _db
            .into(_db.routineWeekdays)
            .insert(
              RoutineWeekdaysCompanion.insert(
                routineId: routineId,
                weekday: weekday,
                isRest: !isTemplateTrainingWeekday(weekday),
              ),
            );
      }

      for (var sequence = 0; sequence < templateSessionCount; sequence++) {
        await _db
            .into(_db.trainingSlots)
            .insert(
              TrainingSlotsCompanion.insert(
                routineId: routineId,
                sequenceIndex: sequence,
                workoutId: sequence.isEven ? workoutA : workoutB,
              ),
            );
      }

      for (final exercise in Exercise.strongLifts) {
        await _db
            .into(_db.exerciseStarts)
            .insert(
              ExerciseStartsCompanion.insert(
                routineId: routineId,
                exercise: exercise,
                startWeightKg: weights[exercise]!,
              ),
            );
      }

      await setCurrentRoutine(routineId);
      return routineId;
    });
  }

  Future<RoutineDetails> routineDetails(int id) async {
    final routine = await (_db.select(
      _db.routines,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (routine == null) {
      throw ArgumentError('That routine is gone.');
    }
    final currentId = await currentRoutineId();
    final days =
        await (_db.select(_db.routineWeekdays)
              ..where((row) => row.routineId.equals(id))
              ..orderBy([(row) => OrderingTerm.asc(row.weekday)]))
            .get();
    final workouts =
        await (_db.select(_db.workouts)
              ..where((row) => row.routineId.equals(id))
              ..orderBy([(row) => OrderingTerm.asc(row.position)]))
            .get();
    final names = {for (final workout in workouts) workout.id: workout.name};
    final starts = await (_db.select(
      _db.exerciseStarts,
    )..where((row) => row.routineId.equals(id))).get();
    final kind = RoutineKind.fromStorage(routine.kind);
    final pattern = kind == RoutineKind.customPattern;
    final storedStart = routine.anchorMonday == null
        ? null
        : parseIsoDate(routine.anchorMonday!);
    final shifts = await _scheduleShifts(id);
    final weekStart = kind == RoutineKind.staticWeek && storedStart == null
        ? routine.weekStart
        : DateTime.monday;
    if (!pattern) {
      days.sort(
        (a, b) => weekOrder(
          a.weekday,
          weekStart,
        ).compareTo(weekOrder(b.weekday, weekStart)),
      );
    }

    return RoutineDetails(
      id: routine.id,
      name: routine.name,
      isCurrent: routine.id == currentId,
      anchorMonday: pattern ? null : storedStart,
      patternStart: pattern ? storedStart : null,
      kind: kind,
      increment: WeightIncrement(
        unit: IncrementUnit.fromStorage(routine.incrementUnit),
        amount: routine.incrementAmount,
      ),
      restSeconds: routine.restSeconds,
      exerciseRestSeconds: routine.exerciseRestSeconds,
      weekStart: weekStart,
      progressionMode: ProgressionMode.fromStorage(routine.progressionMode),
      volume: _volumeOf(routine),
      rpe: _rpeOf(routine),
      deload: _deloadOf(routine),
      days: [
        if (!pattern)
          for (final day in days)
            WeekdayRow(
              weekday: day.weekday,
              isRest: day.isRest,
              workoutId: day.workoutId,
              workoutName: day.workoutId == null ? null : names[day.workoutId!],
            ),
      ],
      pattern: [
        if (pattern)
          for (final day in days)
            PatternDayRow(
              position: day.weekday,
              isRest: day.isRest,
              workoutId: day.workoutId,
              workoutName: day.workoutId == null ? null : names[day.workoutId!],
            ),
      ],
      workouts: [
        for (final workout in workouts)
          WorkoutSummary(
            id: workout.id,
            name: workout.name,
            position: workout.position,
          ),
      ],
      startWeightsKg: {
        for (final start in starts) start.exercise: start.startWeightKg,
      },
      shifts: shifts,
    );
  }

  Future<List<ScheduleShift>> _scheduleShifts(int routineId) async {
    final rows =
        await (_db.select(_db.scheduleAdjustments)
              ..where((row) => row.routineId.equals(routineId))
              ..orderBy([
                (row) => OrderingTerm.asc(row.fromDay),
                (row) => OrderingTerm.asc(row.id),
              ]))
            .get();
    return [
      for (final row in rows)
        if (row.shiftDays != 0)
          ScheduleShift(
            // Rows from before postponing stored the day the user answered.
            // Their gap ends there.
            from: row.kind == _legacyShiftKind
                ? addCalendarDays(parseIsoDate(row.fromDay), -row.shiftDays)
                : parseIsoDate(row.fromDay),
            days: row.shiftDays,
          ),
    ];
  }

  /// Planned workout days since the last logged session that have no session.
  ///
  /// Dynamic routines pick a workout each day, so they never miss one.
  /// Nothing counts as missed before the first session of the routine.
  Future<List<MissedWorkout>> missedWorkouts(
    int routineId,
    DateTime now,
  ) async {
    final routine = await routineDetails(routineId);
    if (routine.isDynamic) {
      return const [];
    }
    final today = dateOnly(now);
    final logged = await _loggedIsoDates(routineId);
    final lastLogged = logged.isEmpty
        ? null
        : logged.map(parseIsoDate).reduce((a, b) => a.isAfter(b) ? a : b);
    // A hand-made offset is not an answer to missed workouts.
    final lastAnswer =
        await (_db.select(_db.scheduleAdjustments)
              ..where(
                (row) =>
                    row.routineId.equals(routineId) &
                    row.kind.equals(_offsetKind).not(),
              )
              ..orderBy([(row) => OrderingTerm.desc(row.fromDay)])
              ..limit(1))
            .getSingleOrNull();
    final slotWorkouts = <int, int>{};
    if (routine.anchorMonday != null) {
      for (final slot in await trainingSlots(routineId)) {
        slotWorkouts[slot.sequenceIndex] = slot.workoutId;
      }
    }
    final days = missedDays(
      from: missedWindowStart(
        lastLogged: lastLogged,
        lastAnswer: lastAnswer == null
            ? null
            : parseIsoDate(lastAnswer.fromDay),
      ),
      today: today,
      loggedIso: logged,
      shifts: routine.shifts,
      isTraining: (day) =>
          _plannedWorkoutId(routine, day, slotWorkouts) != null,
    );
    final names = {
      for (final workout in routine.workouts) workout.id: workout.name,
    };
    // A day swapped to rest was never due.
    final restIso = {
      for (final pick in await (_db.select(
        _db.dayPicks,
      )..where((row) => row.routineId.equals(routineId) & row.isRest)).get())
        pick.day,
    };
    return [
      for (final day in days)
        if (!restIso.contains(formatIsoDate(day)))
          MissedWorkout(
            date: day,
            workoutName:
                names[_plannedWorkoutId(
                  routine,
                  routine.scheduleDay(day)!,
                  slotWorkouts,
                )],
          ),
    ];
  }

  /// Answers the workouts missed before [now].
  ///
  /// [SkippedChoice.shift] opens a gap from the first missed day so today
  /// holds the first missed workout. [days] pushes the plan further; it is
  /// never less than that. [SkippedChoice.skip] leaves the calendar as it
  /// was. Either way the weights keep following the last logged session.
  Future<void> answerMissedWorkouts({
    required int routineId,
    required DateTime now,
    required SkippedChoice choice,
    int? days,
  }) async {
    final today = dateOnly(now);
    final missed = await missedWorkouts(routineId, today);
    if (missed.isEmpty) {
      return;
    }
    if (choice == SkippedChoice.skip) {
      await _addAdjustment(routineId, today, 0, _skipKind);
      return;
    }
    final first = missed.first.date;
    final needed = shiftDaysFor([first], today);
    await _addAdjustment(
      routineId,
      first,
      days == null || days < needed ? needed : days,
      _postponeKind,
    );
  }

  /// Shifts the whole calendar of [routineId] from [from]: with positive
  /// [days] those days become rest and the plan comes that many days later;
  /// with negative [days] the plan comes that many days earlier. Days moved
  /// or swapped by hand go along; logged days stay on their dates.
  Future<void> addRoutineOffset({
    required int routineId,
    required DateTime from,
    required int days,
  }) async {
    if (days == 0) {
      throw ArgumentError('Pick one day or more.');
    }
    final routine = await routineDetails(routineId);
    if (routine.isDynamic) {
      throw ArgumentError('This routine has no calendar to move.');
    }
    await _addAdjustment(routineId, dateOnly(from), days, _offsetKind);
  }

  /// Every shift of the calendar of [routineId], oldest first.
  Future<List<RoutineOffset>> routineOffsets(int routineId) async {
    final rows =
        await (_db.select(_db.scheduleAdjustments)
              ..where(
                (row) =>
                    row.routineId.equals(routineId) &
                    row.shiftDays.isNotValue(0),
              )
              ..orderBy([
                (row) => OrderingTerm.asc(row.fromDay),
                (row) => OrderingTerm.asc(row.id),
              ]))
            .get();
    return [
      for (final row in rows)
        RoutineOffset(
          id: row.id,
          from: row.kind == _legacyShiftKind
              ? addCalendarDays(parseIsoDate(row.fromDay), -row.shiftDays)
              : parseIsoDate(row.fromDay),
          days: row.shiftDays,
          kind: switch (row.kind) {
            _offsetKind => RoutineOffsetKind.offset,
            _pullKind => RoutineOffsetKind.pull,
            _ => RoutineOffsetKind.postpone,
          },
        ),
    ];
  }

  /// Takes back the calendar shift [id]. A shift that answered missed
  /// workouts stays as a skip, so those workouts aren't asked about again.
  Future<void> removeRoutineOffset(int id, {required DateTime now}) async {
    final row = await (_db.select(
      _db.scheduleAdjustments,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (row == null) {
      return;
    }
    final where = _db.update(_db.scheduleAdjustments)
      ..where((item) => item.id.equals(id));
    final from = row.kind == _legacyShiftKind
        ? addCalendarDays(parseIsoDate(row.fromDay), -row.shiftDays)
        : parseIsoDate(row.fromDay);
    final today = formatIsoDate(dateOnly(now));
    await _db.transaction(() async {
      await _shiftPicks(
        row.routineId,
        (day) =>
            dayBeforeShift(day, ScheduleShift(from: from, days: row.shiftDays)),
      );
      if (row.kind == _offsetKind) {
        await (_db.delete(
          _db.scheduleAdjustments,
        )..where((item) => item.id.equals(id))).go();
        return;
      }
      await where.write(
        ScheduleAdjustmentsCompanion(
          shiftDays: const Value(0),
          kind: const Value(_skipKind),
          fromDay: Value(
            row.fromDay.compareTo(today) > 0 ? row.fromDay : today,
          ),
        ),
      );
    });
  }

  /// Moves today's workout and the rest of the plan [days] days later.
  /// Today and the days until then become rest.
  Future<void> postponeToday({
    required int routineId,
    required DateTime now,
    required int days,
  }) async {
    if (days < 1) {
      throw ArgumentError('Postpone by one day or more.');
    }
    final today = dateOnly(now);
    await _requireOpenToday(routineId, today);
    await _addAdjustment(routineId, today, days, _postponeKind);
  }

  /// Skips today's workout and keeps the calendar as it is.
  Future<void> skipToday({
    required int routineId,
    required DateTime now,
  }) async {
    final today = dateOnly(now);
    await _requireOpenToday(routineId, today);
    // Missed days are counted from the latest answer, so this one starts
    // tomorrow and today is not asked about again.
    await _addAdjustment(
      routineId,
      addCalendarDays(today, 1),
      0,
      _skipTodayKind,
    );
  }

  /// Brings back a workout skipped with [skipToday].
  Future<void> undoSkipToday({
    required int routineId,
    required DateTime now,
  }) async {
    final tomorrow = formatIsoDate(addCalendarDays(dateOnly(now), 1));
    await (_db.delete(_db.scheduleAdjustments)..where(
          (row) =>
              row.routineId.equals(routineId) &
              row.fromDay.equals(tomorrow) &
              row.kind.equals(_skipTodayKind),
        ))
        .go();
  }

  Future<bool> _skippedToday(int routineId, DateTime today) async {
    final tomorrow = formatIsoDate(addCalendarDays(today, 1));
    final row =
        await (_db.select(_db.scheduleAdjustments)
              ..where(
                (row) =>
                    row.routineId.equals(routineId) &
                    row.fromDay.equals(tomorrow) &
                    row.kind.equals(_skipTodayKind),
              )
              ..limit(1))
            .getSingleOrNull();
    return row != null;
  }

  /// First planned workout after [now], looking up to [horizon] days ahead.
  Future<MissedWorkout?> nextWorkout(
    int routineId,
    DateTime now, {
    int horizon = 60,
  }) async {
    final routine = await routineDetails(routineId);
    if (routine.isDynamic) {
      return null;
    }
    final slotWorkouts = await _slotWorkouts(routine);
    final names = {
      for (final workout in routine.workouts) workout.id: workout.name,
    };
    final today = dateOnly(now);
    final picks = await _picksByDay(routineId);
    for (var offset = 1; offset <= horizon; offset++) {
      final day = addCalendarDays(today, offset);
      final workoutId = _workoutWithPicks(
        routine,
        day,
        slotWorkouts,
        picks,
        names,
      );
      if (workoutId != null) {
        return MissedWorkout(date: day, workoutName: names[workoutId]);
      }
    }
    return null;
  }

  /// Workout days of [routineId] from [start] for [days] days, with moves
  /// and swaps laid over the plan. Empty for dynamic routines.
  Future<List<MissedWorkout>> plannedWorkouts(
    int routineId,
    DateTime start, {
    int days = 7,
  }) async {
    final routine = await routineDetails(routineId);
    if (routine.isDynamic) {
      return const [];
    }
    final slotWorkouts = await _slotWorkouts(routine);
    final names = {
      for (final workout in routine.workouts) workout.id: workout.name,
    };
    final picks = await _picksByDay(routineId);
    return [
      for (var offset = 0; offset < days; offset++)
        if (_workoutWithPicks(
              routine,
              addCalendarDays(dateOnly(start), offset),
              slotWorkouts,
              picks,
              names,
            )
            case final id?)
          MissedWorkout(
            date: addCalendarDays(dateOnly(start), offset),
            workoutName: names[id],
          ),
    ];
  }

  Future<Map<String, DayPick>> _picksByDay(int routineId) async => {
    for (final pick in await (_db.select(
      _db.dayPicks,
    )..where((row) => row.routineId.equals(routineId))).get())
      pick.day: pick,
  };

  int? _workoutWithPicks(
    RoutineDetails routine,
    DateTime day,
    Map<int, int> slotWorkouts,
    Map<String, DayPick> picks,
    Map<int, String> names,
  ) {
    final pick = picks[formatIsoDate(day)];
    if (pick != null) {
      if (pick.isRest) {
        return null;
      }
      if (names.containsKey(pick.workoutId)) {
        return pick.workoutId;
      }
    }
    final plan = routine.scheduleDay(day);
    return plan == null ? null : _plannedWorkoutId(routine, plan, slotWorkouts);
  }

  /// Brings the next planned workout to today, and the rest of the plan
  /// with it. A workout planned for today is dropped. Returns the day rows
  /// it changed, for [undoPullNextWorkout].
  Future<DayAdjustment> pullNextWorkout({
    required int routineId,
    required DateTime now,
  }) async {
    final today = dateOnly(now);
    if (await _sessionOn(routineId, formatIsoDate(today)) != null) {
      throw ArgumentError('Today is already logged.');
    }
    final next = await nextWorkout(routineId, today);
    if (next == null) {
      throw ArgumentError('There is no workout coming up.');
    }
    // Skipping today first would leave a row that hides today's plan.
    await undoSkipToday(routineId: routineId, now: today);
    return _addAdjustment(
      routineId,
      today,
      -calendarDaysBetween(today, next.date),
      _pullKind,
    );
  }

  /// Takes back [pullNextWorkout] for today, with the [picks] it returned.
  Future<void> undoPullNextWorkout({
    required int routineId,
    required DateTime now,
    required DayAdjustment picks,
  }) async {
    await (_db.delete(_db.scheduleAdjustments)..where(
          (row) =>
              row.routineId.equals(routineId) &
              row.fromDay.equals(formatIsoDate(dateOnly(now))) &
              row.kind.equals(_pullKind),
        ))
        .go();
    await undoDayAdjustment(picks);
  }

  Future<Map<int, int>> _slotWorkouts(RoutineDetails routine) async {
    if (routine.anchorMonday == null) {
      return const {};
    }
    return {
      for (final slot in await trainingSlots(routine.id))
        slot.sequenceIndex: slot.workoutId,
    };
  }

  Future<void> _requireOpenToday(int routineId, DateTime today) async {
    final routine = await routineDetails(routineId);
    if (routine.isDynamic) {
      throw ArgumentError('This routine has no calendar to move.');
    }
    if (await _sessionOn(routineId, formatIsoDate(today)) != null) {
      throw ArgumentError('Today is already logged.');
    }
    if (await _skippedToday(routineId, today)) {
      throw ArgumentError('Today is already skipped.');
    }
    final view = await _resolveToday(routine, today);
    if (view is! TodayWorkout) {
      throw ArgumentError('There is no workout today.');
    }
  }

  /// Stores a calendar change and takes the days moved or swapped by hand
  /// along with the plan. Returns those day rows as they were.
  Future<DayAdjustment> _addAdjustment(
    int routineId,
    DateTime from,
    int days,
    String kind,
  ) {
    return _db.transaction(() async {
      await _db
          .into(_db.scheduleAdjustments)
          .insert(
            ScheduleAdjustmentsCompanion.insert(
              routineId: routineId,
              fromDay: formatIsoDate(from),
              shiftDays: days,
              kind: kind,
            ),
          );
      if (days == 0) {
        return DayAdjustment(routineId, const {});
      }
      return _shiftPicks(
        routineId,
        (day) => dayAfterShift(day, ScheduleShift(from: from, days: days)),
      );
    });
  }

  /// Moves the day rows of [routineId] to the date [move] gives, or drops
  /// them when it gives null. Without this, days changed by hand would keep
  /// the old plan while the rest of the calendar moves. Logged days stay.
  Future<DayAdjustment> _shiftPicks(
    int routineId,
    DateTime? Function(DateTime day) move,
  ) async {
    final picks = await _picksByDay(routineId);
    final logged = await _loggedIsoDates(routineId);
    String? target(String iso) {
      if (logged.contains(iso)) {
        return iso;
      }
      final day = move(parseIsoDate(iso));
      return day == null ? null : formatIsoDate(day);
    }

    final after = <String, DayPick>{};
    // Rows that keep their date win over the ones that land on it.
    for (final stays in [true, false]) {
      for (final pick in picks.values) {
        final iso = target(pick.day);
        if (iso == null || (iso == pick.day) != stays) {
          continue;
        }
        if (!stays && logged.contains(iso)) {
          continue;
        }
        final from = pick.movedFrom;
        after.putIfAbsent(
          iso,
          () => pick.copyWith(
            day: iso,
            movedFrom: Value(from == null ? null : target(from)),
          ),
        );
      }
    }
    final before = <String, DayPick?>{
      for (final iso in {...picks.keys, ...after.keys})
        if (picks[iso] != after[iso]) iso: picks[iso],
    };
    for (final iso in before.keys) {
      await (_db.delete(_db.dayPicks)..where(
            (row) => row.routineId.equals(routineId) & row.day.equals(iso),
          ))
          .go();
      if (after[iso] case final pick?) {
        await _db.into(_db.dayPicks).insert(pick);
      }
    }
    return DayAdjustment(routineId, before);
  }

  /// Workout planned on calendar date [day], or null on rest, an empty
  /// slot, or outside the plan.
  int? _plannedWorkoutId(
    RoutineDetails routine,
    DateTime day,
    Map<int, int> slotWorkouts,
  ) {
    if (routine.isDynamic) {
      return null;
    }
    if (routine.isPattern) {
      final step = routine.stepOn(day);
      return step == null || step.isRest ? null : step.workoutId;
    }
    WeekdayRow? weekday;
    for (final row in routine.days) {
      if (row.weekday == day.weekday) {
        weekday = row;
        break;
      }
    }
    if (weekday == null || weekday.isRest) {
      return null;
    }
    final anchor = routine.anchorMonday;
    if (anchor == null) {
      return weekday.workoutId;
    }
    if (templateWindow(anchor, day) != TemplateWindow.inside) {
      return null;
    }
    if (weekday.workoutId != null) {
      return weekday.workoutId;
    }
    final sequence = templateSequenceIndex(anchor, day);
    return sequence == null ? null : slotWorkouts[sequence];
  }

  Future<void> setWeekday({
    required int routineId,
    required int weekday,
    required bool isRest,
    int? workoutId,
  }) async {
    if (weekday < DateTime.monday || weekday > DateTime.sunday) {
      throw ArgumentError('Choose a day of the week.');
    }
    final int? linkedId = isRest ? null : workoutId;
    if (linkedId != null) {
      final workout = await (_db.select(
        _db.workouts,
      )..where((row) => row.id.equals(linkedId))).getSingleOrNull();
      if (workout == null || workout.routineId != routineId) {
        throw ArgumentError('That workout is not in this routine.');
      }
    }

    final updated =
        await (_db.update(_db.routineWeekdays)..where(
              (row) =>
                  row.routineId.equals(routineId) & row.weekday.equals(weekday),
            ))
            .write(
              RoutineWeekdaysCompanion(
                isRest: Value(isRest),
                workoutId: Value(linkedId),
              ),
            );
    if (updated == 0) {
      throw ArgumentError('That routine is gone.');
    }
  }

  Future<void> _requirePattern(int routineId) async {
    final routine = await (_db.select(
      _db.routines,
    )..where((row) => row.id.equals(routineId))).getSingleOrNull();
    if (routine == null) {
      throw ArgumentError('That routine is gone.');
    }
    if (RoutineKind.fromStorage(routine.kind) != RoutineKind.customPattern) {
      throw ArgumentError('This routine is not a custom pattern.');
    }
  }

  /// Appends a rest day. Positions stay contiguous and start at 1.
  Future<int> addPatternDay(int routineId) async {
    await _requirePattern(routineId);
    final rows = await (_db.select(
      _db.routineWeekdays,
    )..where((row) => row.routineId.equals(routineId))).get();
    final position = rows.isEmpty
        ? 1
        : rows
                  .map((row) => row.weekday)
                  .reduce((best, next) => next > best ? next : best) +
              1;
    await _db
        .into(_db.routineWeekdays)
        .insert(
          RoutineWeekdaysCompanion.insert(
            routineId: routineId,
            weekday: position,
            isRest: true,
          ),
        );
    return position;
  }

  Future<void> removePatternDay({
    required int routineId,
    required int position,
  }) async {
    await _requirePattern(routineId);
    await _db.transaction(() async {
      final removed =
          await (_db.delete(_db.routineWeekdays)..where(
                (row) =>
                    row.routineId.equals(routineId) &
                    row.weekday.equals(position),
              ))
              .go();
      if (removed == 0) {
        throw ArgumentError('That day is gone.');
      }
      final later =
          await (_db.select(_db.routineWeekdays)
                ..where(
                  (row) =>
                      row.routineId.equals(routineId) &
                      row.weekday.isBiggerThanValue(position),
                )
                ..orderBy([(row) => OrderingTerm.asc(row.weekday)]))
              .get();
      for (final row in later) {
        await (_db.update(_db.routineWeekdays)..where(
              (item) =>
                  item.routineId.equals(routineId) &
                  item.weekday.equals(row.weekday),
            ))
            .write(RoutineWeekdaysCompanion(weekday: Value(row.weekday - 1)));
      }
    });
  }

  Future<void> setPatternDay({
    required int routineId,
    required int position,
    required bool isRest,
    int? workoutId,
  }) async {
    await _requirePattern(routineId);
    if (position < 1) {
      throw ArgumentError('Choose a day.');
    }
    final int? linkedId = isRest ? null : workoutId;
    if (linkedId != null) {
      final workout = await (_db.select(
        _db.workouts,
      )..where((row) => row.id.equals(linkedId))).getSingleOrNull();
      if (workout == null || workout.routineId != routineId) {
        throw ArgumentError('That workout is not in this routine.');
      }
    }
    final updated =
        await (_db.update(_db.routineWeekdays)..where(
              (row) =>
                  row.routineId.equals(routineId) &
                  row.weekday.equals(position),
            ))
            .write(
              RoutineWeekdaysCompanion(
                isRest: Value(isRest),
                workoutId: Value(linkedId),
              ),
            );
    if (updated == 0) {
      throw ArgumentError('That day is gone.');
    }
  }

  /// Moves the content of day [from] to day [to] in a weekly or pattern plan.
  ///
  /// Day labels stay put: Monday is still Monday. The rest-or-workout of
  /// [from] lands on [to] and every day in between shifts one place toward
  /// [from]. Moving Monday to Wednesday leaves Tuesday's workout on Monday,
  /// Wednesday's on Tuesday and Monday's on Wednesday.
  ///
  /// Positions are weekdays (1–7) for a weekly plan and pattern positions
  /// (from 1) for a custom pattern. Logged sessions are not touched.
  Future<void> moveDay({
    required int routineId,
    required int from,
    required int to,
  }) async {
    final routine = await (_db.select(
      _db.routines,
    )..where((row) => row.id.equals(routineId))).getSingleOrNull();
    if (routine == null) {
      throw ArgumentError('That routine is gone.');
    }
    final kind = RoutineKind.fromStorage(routine.kind);
    if (kind == RoutineKind.dynamicDay) {
      throw ArgumentError('A dynamic routine has no fixed days.');
    }
    if (kind == RoutineKind.staticWeek && routine.anchorMonday != null) {
      throw ArgumentError('The days of a 12-week plan cannot be moved.');
    }
    if (from == to) {
      return;
    }
    await _db.transaction(() async {
      final rows =
          await (_db.select(_db.routineWeekdays)
                ..where((row) => row.routineId.equals(routineId))
                ..orderBy([(row) => OrderingTerm.asc(row.weekday)]))
              .get();
      if (kind == RoutineKind.staticWeek) {
        rows.sort(
          (a, b) => weekOrder(
            a.weekday,
            routine.weekStart,
          ).compareTo(weekOrder(b.weekday, routine.weekStart)),
        );
      }
      final positions = [for (final row in rows) row.weekday];
      final fromIndex = positions.indexOf(from);
      final toIndex = positions.indexOf(to);
      if (fromIndex < 0 || toIndex < 0) {
        throw ArgumentError('That day is gone.');
      }
      final contents = [
        for (final row in rows) (isRest: row.isRest, workoutId: row.workoutId),
      ];
      contents.insert(toIndex, contents.removeAt(fromIndex));
      final low = fromIndex < toIndex ? fromIndex : toIndex;
      final high = fromIndex < toIndex ? toIndex : fromIndex;
      for (var index = low; index <= high; index++) {
        await (_db.update(_db.routineWeekdays)..where(
              (row) =>
                  row.routineId.equals(routineId) &
                  row.weekday.equals(positions[index]),
            ))
            .write(
              RoutineWeekdaysCompanion(
                isRest: Value(contents[index].isRest),
                workoutId: Value(contents[index].workoutId),
              ),
            );
      }
    });
  }

  /// Starts a weekly routine's week on [weekday] (1 Monday … 7 Sunday).
  ///
  /// Each day keeps its workout. Only the order the week is shown in
  /// changes.
  Future<void> setWeekStart(int routineId, int weekday) async {
    if (weekday < DateTime.monday || weekday > DateTime.sunday) {
      throw ArgumentError('Choose a day of the week.');
    }
    final routine = await (_db.select(
      _db.routines,
    )..where((row) => row.id.equals(routineId))).getSingleOrNull();
    if (routine == null) {
      throw ArgumentError('That routine is gone.');
    }
    if (RoutineKind.fromStorage(routine.kind) != RoutineKind.staticWeek ||
        routine.anchorMonday != null) {
      throw ArgumentError(
        'Only a weekly routine can start its week on another day.',
      );
    }
    await (_db.update(_db.routines)..where((row) => row.id.equals(routineId)))
        .write(RoutinesCompanion(weekStart: Value(weekday)));
  }

  Future<void> setPatternStart({
    required int routineId,
    required DateTime start,
  }) async {
    await _requirePattern(routineId);
    final updated =
        await (_db.update(
          _db.routines,
        )..where((row) => row.id.equals(routineId))).write(
          RoutinesCompanion(
            anchorMonday: Value(formatIsoDate(dateOnly(start))),
          ),
        );
    if (updated == 0) {
      throw ArgumentError('That routine is gone.');
    }
  }

  Future<int> createWorkout({
    required int routineId,
    required String name,
    int? linkWeekday,
    int? linkPatternPosition,
  }) {
    final cleanName = _requireName(name);
    return _db.transaction(() async {
      final existing = await (_db.select(
        _db.workouts,
      )..where((row) => row.routineId.equals(routineId))).get();
      final position = existing.isEmpty
          ? 0
          : existing
                    .map((workout) => workout.position)
                    .reduce((best, next) => next > best ? next : best) +
                1;
      final id = await _db
          .into(_db.workouts)
          .insert(
            WorkoutsCompanion.insert(
              routineId: routineId,
              name: cleanName,
              position: position,
            ),
          );
      if (linkWeekday != null) {
        await setWeekday(
          routineId: routineId,
          weekday: linkWeekday,
          isRest: false,
          workoutId: id,
        );
      }
      if (linkPatternPosition != null) {
        await setPatternDay(
          routineId: routineId,
          position: linkPatternPosition,
          isRest: false,
          workoutId: id,
        );
      }
      return id;
    });
  }

  Future<WorkoutDetails> workoutDetails(int id) async {
    final workout = await (_db.select(
      _db.workouts,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (workout == null) {
      throw ArgumentError('That workout is gone.');
    }
    final exercises =
        await (_db.select(_db.workoutExercises)
              ..where((row) => row.workoutId.equals(id))
              ..orderBy([(row) => OrderingTerm.asc(row.position)]))
            .get();
    final ids = [for (final exercise in exercises) exercise.id];
    final intervals = await _intervalsByExercise(ids);
    final customSets = await _setTargetsByExercise(ids);
    return WorkoutDetails(
      id: workout.id,
      routineId: workout.routineId,
      name: workout.name,
      setRestSeconds: workout.setRestSeconds,
      exerciseRestSeconds: workout.exerciseRestSeconds,
      exercises: [
        for (final exercise in exercises)
          WorkoutExerciseDetails(
            id: exercise.id,
            exercise: exercise.exercise.asTimed(
              exercise.timed ?? exercise.exercise.timed,
            ),
            equipmentId: exercise.equipmentId,
            sets: exercise.sets,
            reps: exercise.reps,
            repsMax: exercise.repsMax,
            position: exercise.position,
            targetWeightKg: exercise.targetWeightKg,
            targetDurationSeconds: exercise.targetMinutes,
            targetSpeedKmh: exercise.targetSpeedKmh,
            restSeconds: exercise.restSeconds,
            increment: _incrementOverride(
              exercise.incrementAmount,
              exercise.incrementUnit,
            ),
            volumeStep: exercise.volumeStep,
            intervals: intervals[exercise.id] ?? const [],
            customSets: customSets[exercise.id] ?? const [],
            note: exercise.note,
            groupId: exercise.groupId,
            groupRestSeconds: exercise.groupRestSeconds,
          ),
      ],
    );
  }

  Future<void> renameWorkout(int id, String name) async {
    final cleanName = _requireName(name);
    final updated =
        await (_db.update(_db.workouts)..where((row) => row.id.equals(id)))
            .write(WorkoutsCompanion(name: Value(cleanName)));
    if (updated == 0) {
      throw ArgumentError('That workout is gone.');
    }
  }

  Future<void> addExercise({
    required int workoutId,
    required Exercise exercise,
    int sets = 5,
    int reps = 5,
    int? repsMax,
    double? targetWeightKg,
    int? targetDurationSeconds,
    double? targetSpeedKmh,
    int? restSeconds,
    WeightIncrement? increment,
    List<LoggedInterval> intervals = const [],
  }) async {
    final sprint = exercise.kind == ExerciseKind.sprinting
        ? _cleanIntervals(intervals)
        : const <LoggedInterval>[];
    if (exercise.kind == ExerciseKind.sprinting) {
      sets = sprint.length;
      reps = 1;
    }
    _requireCount(sets, 'sets');
    _requireCount(reps, 'reps');
    final top = exercise.kind == ExerciseKind.strength
        ? _cleanRepsMax(reps, repsMax)
        : null;
    if (restSeconds != null && restSeconds < 0) {
      throw ArgumentError('Enter the rest.');
    }
    final step = increment == null ? null : _requireIncrement(increment);
    final targets = _targetsFor(
      exercise,
      targetWeightKg: targetWeightKg,
      targetDurationSeconds: targetDurationSeconds,
      targetSpeedKmh: targetSpeedKmh,
    );
    final workout = await workoutDetails(workoutId);
    if (workout.exercises.any((row) => row.exercise == exercise)) {
      throw ArgumentError('That exercise is already in this workout.');
    }
    final position = workout.exercises.isEmpty
        ? 0
        : workout.exercises.last.position + 1;
    final exerciseId = await _db
        .into(_db.workoutExercises)
        .insert(
          WorkoutExercisesCompanion.insert(
            workoutId: workoutId,
            position: position,
            sets: sets,
            reps: reps,
            repsMax: Value(top),
            exercise: exercise,
            timed: Value(exercise.timedOverride),
            targetWeightKg: Value(targets.weightKg),
            targetMinutes: Value(targets.seconds),
            targetSpeedKmh: Value(targets.speedKmh),
            restSeconds: Value(restSeconds),
            incrementAmount: Value(step?.amount),
            incrementUnit: Value(step?.unit.storageKey),
          ),
        );
    await _writeIntervals(exerciseId, sprint);
  }

  Future<void> replaceSprintIntervals({
    required int id,
    required List<LoggedInterval> intervals,
  }) async {
    final sprint = _cleanIntervals(intervals);
    await _db.transaction(() async {
      final updated =
          await (_db.update(
            _db.workoutExercises,
          )..where((row) => row.id.equals(id))).write(
            WorkoutExercisesCompanion(
              sets: Value(sprint.length),
              reps: const Value(1),
            ),
          );
      if (updated == 0) {
        throw ArgumentError('That exercise is gone.');
      }
      await (_db.delete(
        _db.sprintIntervalTargets,
      )..where((row) => row.workoutExerciseId.equals(id))).go();
      await _writeIntervals(id, sprint);
    });
  }

  /// Puts [to] in place of [from] in [workoutId], keeping its sets, reps
  /// and rests. The weight starts from the last time [to] was logged, if it
  /// ever was.
  Future<void> replaceWorkoutExercise({
    required int workoutId,
    required Exercise from,
    required Exercise to,
  }) async {
    if (from == to) {
      return;
    }
    await _ensureCustom(to);
    final row =
        await (_db.select(_db.workoutExercises)..where(
              (row) =>
                  row.workoutId.equals(workoutId) &
                  row.exercise.equalsValue(from),
            ))
            .getSingleOrNull();
    if (row == null) {
      return;
    }
    final taken =
        await (_db.select(_db.workoutExercises)..where(
              (row) =>
                  row.workoutId.equals(workoutId) &
                  row.exercise.equalsValue(to),
            ))
            .getSingleOrNull();
    if (taken != null) {
      throw ArgumentError('That exercise is already in this workout.');
    }
    final last = await lastLoggedWeight(to);
    await (_db.update(
      _db.workoutExercises,
    )..where((other) => other.id.equals(row.id))).write(
      WorkoutExercisesCompanion(
        exercise: Value(to),
        targetWeightKg: last == null ? const Value.absent() : Value(last),
      ),
    );
    if (last != null) {
      // Per-set weights belonged to the old exercise.
      await (_db.update(_db.workoutSetTargets)..where(
            (target) =>
                target.workoutExerciseId.equals(row.id) &
                target.isWarmup.equals(false),
          ))
          .write(WorkoutSetTargetsCompanion(weightKg: Value(last)));
    }
  }

  /// Weight of the last work set of [exercise] ever logged, in any routine.
  Future<double?> lastLoggedWeight(Exercise exercise) async {
    final row = await _db
        .customSelect(
          'SELECT sl.weight_kg AS weight '
          'FROM set_logs sl '
          'INNER JOIN exercise_logs el ON el.id = sl.exercise_log_id '
          'INNER JOIN sessions s ON s.id = el.session_id '
          'WHERE el.exercise = ? AND sl.is_warmup = 0 AND sl.is_drop = 0 '
          'AND sl.weight_kg IS NOT NULL '
          'ORDER BY s.logged_on DESC, sl.set_index DESC LIMIT 1',
          variables: [Variable.withString(exercise.storageKey)],
        )
        .getSingleOrNull();
    return row?.read<double?>('weight');
  }

  Future<void> updateExercise({
    required int id,
    required int sets,
    required int reps,
    int? repsMax,
    double? targetWeightKg,
    int? targetDurationSeconds,
    double? targetSpeedKmh,
    int? restSeconds,
    WeightIncrement? increment,
    bool saveRepsMax = false,
    bool saveWeight = false,
    bool saveJog = false,
    bool saveRest = false,
    bool saveIncrement = false,
  }) async {
    _requireCount(sets, 'sets');
    _requireCount(reps, 'reps');
    final top = saveRepsMax ? _cleanRepsMax(reps, repsMax) : null;
    if (saveRest && restSeconds != null && restSeconds < 0) {
      throw ArgumentError('Enter the rest.');
    }
    final step = !saveIncrement || increment == null
        ? null
        : _requireIncrement(increment);
    final before = await (_db.select(
      _db.workoutExercises,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (before == null) {
      throw ArgumentError('That exercise is gone.');
    }
    final volumeChanged =
        sets != before.sets ||
        reps != before.reps ||
        (saveRepsMax && top != before.repsMax) ||
        (saveWeight && roundKg(targetWeightKg ?? -1) != before.targetWeightKg);
    final updated =
        await (_db.update(
          _db.workoutExercises,
        )..where((row) => row.id.equals(id))).write(
          WorkoutExercisesCompanion(
            sets: Value(sets),
            reps: Value(reps),
            repsMax: saveRepsMax ? Value(top) : const Value.absent(),
            targetWeightKg: saveWeight
                ? Value(
                    before.exercise.isBodyweight
                        ? _requireWeight(targetWeightKg ?? 0, signed: true)
                        : _requireWeight(targetWeightKg),
                  )
                : const Value.absent(),
            targetMinutes: saveJog
                ? Value(_requireDuration(targetDurationSeconds))
                : const Value.absent(),
            targetSpeedKmh: saveJog
                ? Value(_requireSpeed(targetSpeedKmh))
                : const Value.absent(),
            restSeconds: saveRest ? Value(restSeconds) : const Value.absent(),
            incrementAmount: saveIncrement
                ? Value(step?.amount)
                : const Value.absent(),
            incrementUnit: saveIncrement
                ? Value(step?.unit.storageKey)
                : const Value.absent(),
          ),
        );
    if (updated == 0) {
      throw ArgumentError('That exercise is gone.');
    }
    if (volumeChanged) {
      await _resetWorkingSets(id);
    }
  }

  /// Plans the sets of a strength exercise one by one, warm-ups first.
  ///
  /// The exercise keeps a summary of its working sets: how many, the reps of
  /// the first, and the weight of the last. Progression moves that last
  /// weight and shifts every other set by the same amount.
  Future<void> setExerciseSets({
    required int id,
    required List<PlannedSet> sets,
  }) async {
    final row = await (_db.select(
      _db.workoutExercises,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (row == null) {
      throw ArgumentError('That exercise is gone.');
    }
    if (row.exercise.kind != ExerciseKind.strength) {
      throw ArgumentError('That exercise is not a strength set.');
    }
    final rest = [
      for (final set in sets.where((set) => !set.warmup))
        _cleanSet(set, signed: row.exercise.isBodyweight),
    ];
    // A drop needs a set to drop from.
    while (rest.isNotEmpty && rest.first.drop) {
      rest.removeAt(0);
    }
    final clean = <PlannedSet>[
      for (final set in sets.where((set) => set.warmup))
        _cleanSet(set.copyWith(drop: false), signed: row.exercise.isBodyweight),
      ...rest,
    ];
    final working = [
      for (final set in clean)
        if (set.isWork) set,
    ];
    if (working.isEmpty) {
      throw ArgumentError('Add a working set.');
    }
    final first = working.first;
    final uniform = clean.every(
      (set) =>
          set.isWork &&
          set.reps == first.reps &&
          set.repsMax == first.repsMax &&
          set.weightKg == first.weightKg,
    );
    await _db.transaction(() async {
      await (_db.update(
        _db.workoutExercises,
      )..where((row) => row.id.equals(id))).write(
        WorkoutExercisesCompanion(
          sets: Value(working.length),
          reps: Value(first.reps),
          repsMax: Value(first.repsMax),
          targetWeightKg: Value(working.last.weightKg ?? row.targetWeightKg),
        ),
      );
      await (_db.delete(
        _db.workoutSetTargets,
      )..where((row) => row.workoutExerciseId.equals(id))).go();
      if (uniform) {
        return;
      }
      for (var index = 0; index < clean.length; index++) {
        final set = clean[index];
        await _db
            .into(_db.workoutSetTargets)
            .insert(
              WorkoutSetTargetsCompanion.insert(
                workoutExerciseId: id,
                setIndex: index,
                isWarmup: Value(set.warmup),
                isDrop: Value(set.drop),
                dropPercent: Value(set.dropPercent),
                weightKg: Value(set.weightKg),
                reps: set.reps,
                repsMax: Value(set.repsMax),
              ),
            );
      }
    });
  }

  /// Rebuilds the working sets of a planned exercise from its summary after
  /// sets, reps or weight change. Warm-ups stay.
  Future<void> _resetWorkingSets(int id) async {
    final custom = (await _setTargetsByExercise([id]))[id];
    if (custom == null) {
      return;
    }
    final row = await (_db.select(
      _db.workoutExercises,
    )..where((row) => row.id.equals(id))).getSingle();
    final warmups = [
      for (final set in custom)
        if (set.warmup) set,
    ];
    // Drops stay on the working set they followed, by its number.
    final drops = <int, List<PlannedSet>>{};
    var working = -1;
    for (final set in custom) {
      if (set.isWork) {
        working++;
      } else if (set.drop && working >= 0) {
        drops.putIfAbsent(working, () => []).add(set);
      }
    }
    await (_db.delete(
      _db.workoutSetTargets,
    )..where((row) => row.workoutExerciseId.equals(id))).go();
    if (warmups.isEmpty && drops.isEmpty) {
      return;
    }
    final sets = [
      ...warmups,
      for (var index = 0; index < row.sets; index++) ...[
        PlannedSet(
          reps: row.reps,
          repsMax: row.repsMax,
          weightKg: row.targetWeightKg,
        ),
        ...?drops[index],
      ],
    ];
    for (var index = 0; index < sets.length; index++) {
      await _db
          .into(_db.workoutSetTargets)
          .insert(
            WorkoutSetTargetsCompanion.insert(
              workoutExerciseId: id,
              setIndex: index,
              isWarmup: Value(sets[index].warmup),
              isDrop: Value(sets[index].drop),
              dropPercent: Value(sets[index].dropPercent),
              weightKg: Value(sets[index].weightKg),
              reps: sets[index].reps,
              repsMax: Value(sets[index].repsMax),
            ),
          );
    }
  }

  Future<void> removeExercise(int id) async {
    final row = await (_db.select(
      _db.workoutExercises,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    await (_db.delete(
      _db.sprintIntervalTargets,
    )..where((row) => row.workoutExerciseId.equals(id))).go();
    await (_db.delete(
      _db.workoutSetTargets,
    )..where((row) => row.workoutExerciseId.equals(id))).go();
    await (_db.delete(
      _db.workoutExercises,
    )..where((row) => row.id.equals(id))).go();
    if (row != null) {
      await _tidyGroups(row.workoutId);
    }
  }

  Future<List<WorkoutExercise>> _orderedExercises(int workoutId) {
    return (_db.select(_db.workoutExercises)
          ..where((row) => row.workoutId.equals(workoutId))
          ..orderBy([
            (row) => OrderingTerm.asc(row.position),
            (row) => OrderingTerm.asc(row.id),
          ]))
        .get();
  }

  Future<WorkoutExercise> _workoutExercise(int id) async {
    final row = await (_db.select(
      _db.workoutExercises,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (row == null) {
      throw ArgumentError('That exercise is gone.');
    }
    return row;
  }

  /// Puts exercise [id] in a superset with the one before it. When that
  /// one is already in a group, this one joins it and makes a circuit.
  Future<void> groupWithPrevious(int id) async {
    final row = await _workoutExercise(id);
    await _db.transaction(() async {
      final rows = await _orderedExercises(row.workoutId);
      final index = rows.indexWhere((other) => other.id == id);
      if (index < 1) {
        throw ArgumentError('There is no exercise before this one.');
      }
      final previous = rows[index - 1];
      if (row.exercise.kind != ExerciseKind.strength ||
          previous.exercise.kind != ExerciseKind.strength) {
        throw ArgumentError('Only strength exercises can be grouped.');
      }
      var group = previous.groupId;
      if (group == null) {
        final used = [
          for (final other in rows)
            if (other.groupId != null) other.groupId!,
        ];
        group = used.isEmpty ? 1 : used.reduce((a, b) => a > b ? a : b) + 1;
      }
      final rest = previous.groupRestSeconds;
      for (final member in [previous.id, id]) {
        await (_db.update(
          _db.workoutExercises,
        )..where((other) => other.id.equals(member))).write(
          WorkoutExercisesCompanion(
            groupId: Value(group),
            groupRestSeconds: Value(rest),
          ),
        );
      }
      await _tidyGroups(row.workoutId);
    });
  }

  /// Takes exercise [id] out of its group. It goes after the group, so the
  /// members left stay together.
  Future<void> ungroupExercise(int id) async {
    final row = await _workoutExercise(id);
    final group = row.groupId;
    if (group == null) {
      return;
    }
    await _db.transaction(() async {
      final rows = await _orderedExercises(row.workoutId);
      final others = [
        for (final other in rows)
          if (other.id != id) other,
      ];
      final lastMember = others.lastIndexWhere(
        (other) => other.groupId == group,
      );
      final order = [...others]
        ..insert(lastMember < 0 ? others.length : lastMember + 1, row);
      await _writeOrder(order);
      await (_db.update(
        _db.workoutExercises,
      )..where((other) => other.id.equals(id))).write(
        const WorkoutExercisesCompanion(
          groupId: Value(null),
          groupRestSeconds: Value(null),
        ),
      );
      await _tidyGroups(row.workoutId);
    });
  }

  /// Rest after each round of the group exercise [id] is in. Null uses the
  /// rest between exercises.
  Future<void> setGroupRest(int id, int? seconds) async {
    if (seconds != null && seconds < 0) {
      throw ArgumentError('Enter the rest.');
    }
    final row = await _workoutExercise(id);
    final group = row.groupId;
    if (group == null) {
      return;
    }
    await (_db.update(_db.workoutExercises)..where(
          (other) =>
              other.workoutId.equals(row.workoutId) &
              other.groupId.equals(group),
        ))
        .write(WorkoutExercisesCompanion(groupRestSeconds: Value(seconds)));
  }

  /// Moves exercise [id] one place up ([by] −1) or down (+1). A group moves
  /// whole, and passes a whole group.
  Future<void> moveExercise(int id, int by) async {
    final row = await _workoutExercise(id);
    await _db.transaction(() async {
      final rows = await _orderedExercises(row.workoutId);
      // Blocks: one exercise, or every member of a group.
      final blocks = <List<WorkoutExercise>>[];
      for (final other in rows) {
        final last = blocks.isEmpty ? null : blocks.last;
        if (last != null &&
            other.groupId != null &&
            last.first.groupId == other.groupId) {
          last.add(other);
        } else {
          blocks.add([other]);
        }
      }
      final index = blocks.indexWhere(
        (block) => block.any((other) => other.id == id),
      );
      final target = index + (by < 0 ? -1 : 1);
      if (index < 0 || target < 0 || target >= blocks.length) {
        return;
      }
      final moved = blocks.removeAt(index);
      blocks.insert(target, moved);
      await _writeOrder([for (final block in blocks) ...block]);
    });
  }

  Future<void> _writeOrder(List<WorkoutExercise> order) async {
    for (var position = 0; position < order.length; position++) {
      await (_db.update(_db.workoutExercises)
            ..where((other) => other.id.equals(order[position].id)))
          .write(WorkoutExercisesCompanion(position: Value(position)));
    }
  }

  /// A group left with one member, or split apart, is no group.
  Future<void> _tidyGroups(int workoutId) async {
    final rows = await _orderedExercises(workoutId);
    for (var i = 0; i < rows.length; i++) {
      final group = rows[i].groupId;
      if (group == null) {
        continue;
      }
      final joined = i > 0 && rows[i - 1].groupId == group;
      final next = i + 1 < rows.length && rows[i + 1].groupId == group;
      if (!joined && !next) {
        await (_db.update(
          _db.workoutExercises,
        )..where((other) => other.id.equals(rows[i].id))).write(
          const WorkoutExercisesCompanion(
            groupId: Value(null),
            groupRestSeconds: Value(null),
          ),
        );
      }
    }
  }

  Future<void> setRestSeconds(int id, int seconds) async {
    if (seconds < 0) {
      throw ArgumentError('Enter the rest.');
    }
    final updated =
        await (_db.update(_db.routines)..where((row) => row.id.equals(id)))
            .write(RoutinesCompanion(restSeconds: Value(seconds)));
    if (updated == 0) {
      throw ArgumentError('That routine is gone.');
    }
  }

  /// Makes workout exercise [id] held for time ([timed]) or done for reps.
  /// Its reps are then seconds. Only strength exercises can be timed.
  Future<void> setExerciseTimed(int id, bool timed) async {
    final row = await (_db.select(
      _db.workoutExercises,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (row == null) {
      throw ArgumentError('That exercise is gone.');
    }
    if (row.exercise.kind != ExerciseKind.strength) {
      throw ArgumentError('Only strength exercises can be timed.');
    }
    await _db.transaction(() async {
      await (_db.update(
        _db.workoutExercises,
      )..where((row) => row.id.equals(id))).write(
        WorkoutExercisesCompanion(
          timed: Value(row.exercise.asTimed(timed).timedOverride),
          // A hold has a length, not a rep range.
          repsMax: timed ? const Value(null) : const Value.absent(),
        ),
      );
      if (timed) {
        await (_db.update(_db.workoutSetTargets)
              ..where((row) => row.workoutExerciseId.equals(id)))
            .write(const WorkoutSetTargetsCompanion(repsMax: Value(null)));
      }
    });
  }

  /// Default rest between one exercise and the next.
  Future<void> setExerciseRestSeconds(int id, int seconds) async {
    if (seconds < 0) {
      throw ArgumentError('Enter the rest.');
    }
    final updated =
        await (_db.update(_db.routines)..where((row) => row.id.equals(id)))
            .write(RoutinesCompanion(exerciseRestSeconds: Value(seconds)));
    if (updated == 0) {
      throw ArgumentError('That routine is gone.');
    }
  }

  /// Rests for one workout. Null uses the routine default.
  Future<void> setWorkoutRests(
    int workoutId, {
    required int? setRestSeconds,
    required int? exerciseRestSeconds,
  }) async {
    if ((setRestSeconds ?? 0) < 0 || (exerciseRestSeconds ?? 0) < 0) {
      throw ArgumentError('Enter the rest.');
    }
    final updated =
        await (_db.update(
          _db.workouts,
        )..where((row) => row.id.equals(workoutId))).write(
          WorkoutsCompanion(
            setRestSeconds: Value(setRestSeconds),
            exerciseRestSeconds: Value(exerciseRestSeconds),
          ),
        );
    if (updated == 0) {
      throw ArgumentError('That workout is gone.');
    }
  }

  Future<void> setIncrement(int id, WeightIncrement increment) async {
    final step = _requireIncrement(increment);
    final updated =
        await (_db.update(
          _db.routines,
        )..where((row) => row.id.equals(id))).write(
          RoutinesCompanion(
            incrementAmount: Value(step.amount),
            incrementUnit: Value(step.unit.storageKey),
            incrementsEnabled: Value(step.amount > 0),
          ),
        );
    if (updated == 0) {
      throw ArgumentError('That routine is gone.');
    }
  }

  /// Settings of linear volume progression for this routine.
  Future<void> setVolumeSettings(int id, VolumeSettings settings) async {
    if (settings.step < 1) {
      throw ArgumentError('Enter a step.');
    }
    final top = settings.maxReps;
    if (top != null && top < 1) {
      throw ArgumentError('Enter the top of the rep range.');
    }
    final updated =
        await (_db.update(
          _db.routines,
        )..where((row) => row.id.equals(id))).write(
          RoutinesCompanion(
            volumeTarget: Value(settings.target.storageKey),
            volumeStep: Value(settings.step),
            volumeMaxReps: Value(top),
          ),
        );
    if (updated == 0) {
      throw ArgumentError('That routine is gone.');
    }
  }

  /// Volume step of one exercise. Null goes back to the routine step.
  Future<void> setExerciseVolumeStep(int workoutExerciseId, int? step) async {
    if (step != null && step < 1) {
      throw ArgumentError('Enter a step.');
    }
    final updated =
        await (_db.update(_db.workoutExercises)
              ..where((row) => row.id.equals(workoutExerciseId)))
            .write(WorkoutExercisesCompanion(volumeStep: Value(step)));
    if (updated == 0) {
      throw ArgumentError('That exercise is gone.');
    }
  }

  /// Changes the next [instances] sessions of [workoutId] for one exercise,
  /// starting with the first one logged after [afterDay]. The routine and
  /// its progression stay as they are; the change is added on top.
  Future<int> addNextAdjustment({
    required int routineId,
    required int workoutId,
    required Exercise exercise,
    required DateTime afterDay,
    required NextChange change,
    int instances = 1,
  }) async {
    if (instances < 1) {
      throw ArgumentError('Enter how many sessions.');
    }
    if (change.isEmpty) {
      throw ArgumentError('Change the weight, sets or reps.');
    }
    if (change.deltaKg.isNaN || change.deltaKg.isInfinite) {
      throw ArgumentError('Enter an amount.');
    }
    return _db
        .into(_db.nextAdjustments)
        .insert(
          NextAdjustmentsCompanion.insert(
            routineId: routineId,
            workoutId: workoutId,
            exercise: exercise,
            afterDay: formatIsoDate(afterDay),
            instances: instances,
            deltaKg: Value(roundKg(change.deltaKg)),
            deltaSets: Value(change.deltaSets),
            deltaReps: Value(change.deltaReps),
          ),
        );
  }

  /// Saved changes of a routine with sessions still to cover, newest first.
  Future<List<NextAdjustmentItem>> nextAdjustments(
    int routineId, {
    DateTime? now,
  }) async {
    final rows =
        await (_db.select(_db.nextAdjustments)
              ..where((row) => row.routineId.equals(routineId))
              ..orderBy([(row) => OrderingTerm.desc(row.id)]))
            .get();
    final workouts = await (_db.select(
      _db.workouts,
    )..where((row) => row.routineId.equals(routineId))).get();
    final names = {for (final workout in workouts) workout.id: workout.name};
    // Sessions logged today still count as pending, like on the home screen.
    final before = formatIsoDate(
      addCalendarDays(dateOnly(now ?? DateTime.now()), 1),
    );
    final items = <NextAdjustmentItem>[];
    for (final row in rows) {
      final used = await _sessionsBetween(
        routineId: routineId,
        workoutId: row.workoutId,
        afterIso: row.afterDay,
        beforeIso: before,
      );
      final remaining = row.instances - used;
      if (remaining <= 0) {
        continue;
      }
      items.add(
        NextAdjustmentItem(
          id: row.id,
          workoutId: row.workoutId,
          workoutName: names[row.workoutId] ?? '',
          exercise: row.exercise,
          change: NextChange(
            deltaKg: row.deltaKg,
            deltaSets: row.deltaSets,
            deltaReps: row.deltaReps,
          ),
          instances: row.instances,
          remaining: remaining,
          afterDay: parseIsoDate(row.afterDay),
        ),
      );
    }
    return items;
  }

  Future<void> deleteNextAdjustment(int id) async {
    await (_db.delete(
      _db.nextAdjustments,
    )..where((row) => row.id.equals(id))).go();
  }

  Future<NextChange> _nextChange({
    required int routineId,
    required int workoutId,
    required Exercise exercise,
    required DateTime day,
  }) async {
    final iso = formatIsoDate(day);
    final rows =
        await (_db.select(_db.nextAdjustments)..where(
              (row) =>
                  row.routineId.equals(routineId) &
                  row.workoutId.equals(workoutId) &
                  row.exercise.equalsValue(exercise) &
                  row.afterDay.isSmallerThanValue(iso),
            ))
            .get();
    var total = const NextChange();
    for (final row in rows) {
      final used = await _sessionsBetween(
        routineId: routineId,
        workoutId: workoutId,
        afterIso: row.afterDay,
        beforeIso: iso,
      );
      if (used < row.instances) {
        total =
            total +
            NextChange(
              deltaKg: row.deltaKg,
              deltaSets: row.deltaSets,
              deltaReps: row.deltaReps,
            );
      }
    }
    return total;
  }

  Future<int> _sessionsBetween({
    required int routineId,
    required int workoutId,
    required String afterIso,
    required String beforeIso,
  }) async {
    final count = _db.sessions.id.count();
    final row =
        await (_db.selectOnly(_db.sessions)
              ..addColumns([count])
              ..where(
                _db.sessions.routineId.equals(routineId) &
                    _db.sessions.workoutId.equals(workoutId) &
                    _db.sessions.loggedOn.isBiggerThanValue(afterIso) &
                    _db.sessions.loggedOn.isSmallerThanValue(beforeIso),
              ))
            .getSingle();
    return row.read(count) ?? 0;
  }

  /// Rules of RPE progression for this routine.
  Future<void> setDeloadSettings(int id, DeloadSettings settings) async {
    _checkDeload(settings);
    final updated =
        await (_db.update(
          _db.routines,
        )..where((row) => row.id.equals(id))).write(
          RoutinesCompanion(
            deloadEnabled: Value(settings.enabled),
            deloadAfter: Value(settings.after),
            deloadPercent: Value(settings.percent),
          ),
        );
    if (updated == 0) {
      throw ArgumentError('That routine is gone.');
    }
  }

  /// Lifts that will deload the next time the workout logged on [day] is
  /// done, because of how that session went. Empty when none will.
  Future<List<DeloadNotice>> upcomingDeloads(
    int routineId,
    DateTime day,
  ) async {
    final session = await _sessionOn(routineId, formatIsoDate(day));
    if (session == null) {
      return const [];
    }
    final routine = await routineDetails(routineId);
    if (routine.progressionMode != ProgressionMode.linearWeight ||
        !routine.deload.enabled) {
      return const [];
    }
    final next = await _workoutToday(
      routine: routine,
      workoutId: session.workoutId,
      day: dateOnly(day).add(const Duration(days: 1)),
    );
    return [
      for (final exercise in next.exercises)
        if (exercise.deloadFromKg != null && exercise.weightKg != null)
          DeloadNotice(
            workoutId: session.workoutId,
            exercise: exercise.exercise,
            fromKg: exercise.deloadFromKg!,
            toKg: exercise.weightKg!,
          ),
    ];
  }

  /// "Keep": the next session of that workout stays at the stalled weight.
  Future<void> keepDeloadWeight({
    required int routineId,
    required DeloadNotice notice,
    required DateTime afterDay,
  }) {
    return addNextAdjustment(
      routineId: routineId,
      workoutId: notice.workoutId,
      exercise: notice.exercise,
      afterDay: afterDay,
      change: NextChange(deltaKg: notice.fromKg - notice.toKg),
    );
  }

  /// Strength lifts of a routine with their own increment, or null where
  /// they use the routine default. In workout order, each lift once.
  Future<List<({Exercise exercise, WeightIncrement? increment})>>
  exerciseIncrements(int routineId) async {
    final rows = await _db
        .customSelect(
          '''
          SELECT we.exercise AS exercise, we.increment_amount AS amount,
                 we.increment_unit AS unit
          FROM workout_exercises we
          INNER JOIN workouts w ON w.id = we.workout_id
          WHERE w.routine_id = ?
          ORDER BY w.position, w.id, we.position
          ''',
          variables: [Variable.withInt(routineId)],
        )
        .get();
    final seen = <Exercise>{};
    final result = <({Exercise exercise, WeightIncrement? increment})>[];
    for (final row in rows) {
      final exercise = Exercise.fromStorage(row.read<String>('exercise'));
      if (exercise.kind != ExerciseKind.strength || !seen.add(exercise)) {
        continue;
      }
      final amount = row.readNullable<double>('amount');
      result.add((
        exercise: exercise,
        increment: amount == null
            ? null
            : WeightIncrement(
                unit: IncrementUnit.fromStorage(
                  row.readNullable<String>('unit'),
                ),
                amount: amount,
              ),
      ));
    }
    return result;
  }

  /// Sets the increment of one lift in every workout of a routine. Null
  /// goes back to the routine default.
  Future<void> setExerciseIncrement({
    required int routineId,
    required Exercise exercise,
    WeightIncrement? increment,
  }) async {
    final step = increment == null ? null : _requireIncrement(increment);
    await _db.customUpdate(
      '''
      UPDATE workout_exercises
      SET increment_amount = ?, increment_unit = ?
      WHERE exercise = ?
        AND workout_id IN (SELECT id FROM workouts WHERE routine_id = ?)
      ''',
      variables: [
        step == null ? const Variable(null) : Variable.withReal(step.amount),
        step == null
            ? const Variable(null)
            : Variable.withString(step.unit.storageKey),
        Variable.withString(exercise.storageKey),
        Variable.withInt(routineId),
      ],
      updates: {_db.workoutExercises},
    );
  }

  /// After a unit change, routines still on the old default increment
  /// (2.5 kg or 5 lb) move to the new one.
  Future<void> switchDefaultIncrements(WeightUnit from, WeightUnit to) async {
    final old = defaultIncrementKg(from);
    await _db.customUpdate(
      '''
      UPDATE routines SET increment_amount = ?
      WHERE increment_unit = 'kg' AND ABS(increment_amount - ?) < 0.001
      ''',
      variables: [
        Variable.withReal(defaultIncrementKg(to)),
        Variable.withReal(old),
      ],
      updates: {_db.routines},
    );
  }

  /// Saves the body weight of [day], replacing any entry of that day.
  Future<void> saveBodyWeight(DateTime day, double weightKg) async {
    if (weightKg.isNaN || weightKg <= 0 || weightKg > 500) {
      throw ArgumentError('Enter your weight.');
    }
    await _db
        .into(_db.bodyWeights)
        .insertOnConflictUpdate(
          BodyWeightsCompanion.insert(
            day: formatIsoDate(day),
            weightKg: roundKg(weightKg),
            source: const Value(bodyWeightManual),
          ),
        );
  }

  /// Adds body weights read from Health Connect: the last reading of each
  /// day. A day typed in the app keeps its weight. Returns the days written.
  Future<int> mergeHealthWeights(
    List<({DateTime at, double weightKg})> readings,
  ) async {
    final latest = <String, ({DateTime at, double weightKg})>{};
    for (final reading in readings) {
      if (reading.weightKg.isNaN ||
          reading.weightKg <= 0 ||
          reading.weightKg > 500) {
        continue;
      }
      final day = formatIsoDate(reading.at);
      final seen = latest[day];
      if (seen == null || reading.at.isAfter(seen.at)) {
        latest[day] = reading;
      }
    }
    if (latest.isEmpty) {
      return 0;
    }
    return _db.transaction(() async {
      final existing = {
        for (final row in await (_db.select(
          _db.bodyWeights,
        )..where((row) => row.day.isIn(latest.keys))).get())
          row.day: row,
      };
      var written = 0;
      for (final MapEntry(key: day, value: reading) in latest.entries) {
        final row = existing[day];
        final weight = roundKg(reading.weightKg);
        if (row != null &&
            (row.source == bodyWeightManual || row.weightKg == weight)) {
          continue;
        }
        await _db
            .into(_db.bodyWeights)
            .insertOnConflictUpdate(
              BodyWeightsCompanion.insert(
                day: day,
                weightKg: weight,
                source: const Value(bodyWeightHealth),
              ),
            );
        written++;
      }
      return written;
    });
  }

  /// Sessions finished after [after], oldest first, for Health Connect.
  Future<List<FinishedSession>> finishedSessionsAfter(DateTime after) async {
    final rows =
        await (_db.select(_db.sessions)
              ..where(
                (row) =>
                    row.startedAt.isNotNull() &
                    row.finishedAt.isBiggerThanValue(after),
              )
              ..orderBy([(row) => OrderingTerm.asc(row.finishedAt)]))
            .get();
    final result = <FinishedSession>[];
    for (final row in rows) {
      final workout = await (_db.select(
        _db.workouts,
      )..where((other) => other.id.equals(row.workoutId))).getSingleOrNull();
      final lifts = await (_db.select(
        _db.exerciseLogs,
      )..where((log) => log.sessionId.equals(row.id))).get();
      final cardio =
          lifts.isNotEmpty &&
          lifts.every((log) => log.exercise.kind != ExerciseKind.strength);
      result.add(
        FinishedSession(
          id: row.id,
          title: workout?.name ?? '',
          start: row.startedAt!,
          end: row.finishedAt!,
          running: cardio,
        ),
      );
    }
    return result;
  }

  /// Workouts done this week against the plan of the current routine, and
  /// how many weeks in a row had at least one workout. For the home widget.
  Future<WeekProgress> weekProgress(DateTime now) async {
    final today = dateOnly(now);
    final id = await currentRoutineId();
    var weekStart = DateTime.monday;
    int? planned;
    if (id != null) {
      final routine = await routineDetails(id);
      weekStart = routine.weekStart;
      final start = startOfWeek(today, weekStart);
      final end = addCalendarDays(start, 6);
      final days = [
        for (final day in await planDays(id, now))
          if (!day.date.isBefore(start) && !day.date.isAfter(end)) day,
      ];
      if (days.isNotEmpty) {
        planned = days.where((day) => !day.isRest || day.logged).length;
      }
    }
    final start = startOfWeek(today, weekStart);
    final rows = await _db.select(_db.sessions).get();
    final weeks = <DateTime>{
      for (final row in rows)
        startOfWeek(parseIsoDate(row.loggedOn), weekStart),
    };
    final done = rows.where((row) {
      final day = parseIsoDate(row.loggedOn);
      return !day.isBefore(start) &&
          !day.isAfter(addCalendarDays(start, 6)) &&
          (id == null || row.routineId == id);
    }).length;
    var cursor = weeks.contains(start) ? start : addCalendarDays(start, -7);
    var streak = 0;
    while (weeks.contains(cursor)) {
      streak++;
      cursor = addCalendarDays(cursor, -7);
    }
    return WeekProgress(done: done, planned: planned, streakWeeks: streak);
  }

  /// Puts back an entry just deleted, with the source it had.
  Future<void> restoreBodyWeight(BodyWeightEntry entry) => _db
      .into(_db.bodyWeights)
      .insertOnConflictUpdate(
        BodyWeightsCompanion.insert(
          day: formatIsoDate(entry.day),
          weightKg: entry.weightKg,
          source: Value(entry.fromHealth ? bodyWeightHealth : bodyWeightManual),
        ),
      );

  Future<void> deleteBodyWeight(DateTime day) async {
    await (_db.delete(
      _db.bodyWeights,
    )..where((row) => row.day.equals(formatIsoDate(day)))).go();
  }

  /// Every body weight entry, oldest first.
  Future<List<BodyWeightEntry>> bodyWeights() async {
    final rows = await (_db.select(
      _db.bodyWeights,
    )..orderBy([(row) => OrderingTerm.asc(row.day)])).get();
    return [
      for (final row in rows)
        BodyWeightEntry(
          day: parseIsoDate(row.day),
          weightKg: row.weightKg,
          fromHealth: row.source == bodyWeightHealth,
        ),
    ];
  }

  /// The latest body weight on or before [day], or null.
  Future<double?> bodyWeightOn(DateTime day) async {
    final row =
        await (_db.select(_db.bodyWeights)
              ..where(
                (row) => row.day.isSmallerOrEqualValue(formatIsoDate(day)),
              )
              ..orderBy([(row) => OrderingTerm.desc(row.day)])
              ..limit(1))
            .getSingleOrNull();
    return row?.weightKg;
  }

  /// Bar and plates of the user's gym.
  Future<GymSetup> gymSetup() async {
    final row = await (_db.select(
      _db.appSettings,
    )..where((row) => row.id.equals(1))).getSingle();
    return GymSetup(barKg: row.barKg, platesKg: parsePlates(row.platesKg));
  }

  Future<void> setGymSetup(GymSetup setup) async {
    if (setup.barKg.isNaN || setup.barKg < 0) {
      throw ArgumentError('Enter the bar weight.');
    }
    final plates = [
      for (final plate in setup.platesKg)
        if (plate > 0 && !plate.isNaN) plate,
    ]..sort((a, b) => b.compareTo(a));
    await (_db.update(_db.appSettings)..where((row) => row.id.equals(1))).write(
      AppSettingsCompanion(
        barKg: Value(setup.barKg),
        platesKg: Value(encodePlates(plates)),
      ),
    );
  }

  Future<void> setRpeSettings(int id, RpeSettings settings) async {
    if (settings.target.isNaN || settings.target < 1 || settings.target > 10) {
      throw ArgumentError('Enter an RPE from 1 to 10.');
    }
    if (settings.kgPerPoint < 0 || settings.kgPerPoint.isNaN) {
      throw ArgumentError('Enter an amount.');
    }
    if (settings.repsPerPoint < 0) {
      throw ArgumentError('Enter a step.');
    }
    final updated =
        await (_db.update(
          _db.routines,
        )..where((row) => row.id.equals(id))).write(
          RoutinesCompanion(
            rpeTarget: Value(settings.target),
            rpeAdjust: Value(settings.adjust.storageKey),
            rpeKgPerPoint: Value(roundKg(settings.kgPerPoint)),
            rpeRepsPerPoint: Value(settings.repsPerPoint),
          ),
        );
    if (updated == 0) {
      throw ArgumentError('That routine is gone.');
    }
  }

  /// Advanced mode shows RPE entry and RPE progression.
  Future<bool> advancedMode() async {
    final row = await (_db.select(
      _db.appSettings,
    )..where((row) => row.id.equals(1))).getSingle();
    return row.advancedMode;
  }

  Future<void> setAdvancedMode(bool enabled) async {
    await (_db.update(_db.appSettings)..where((row) => row.id.equals(1))).write(
      AppSettingsCompanion(advancedMode: Value(enabled)),
    );
  }

  /// Picks how this routine's lifts move forward. The calendar is untouched.
  Future<void> setProgressionMode(int id, ProgressionMode mode) async {
    final updated =
        await (_db.update(_db.routines)..where((row) => row.id.equals(id)))
            .write(RoutinesCompanion(progressionMode: Value(mode.storageKey)));
    if (updated == 0) {
      throw ArgumentError('That routine is gone.');
    }
  }

  Future<void> convertToDynamic(int id) {
    return setRoutineKind(id, RoutineKind.dynamicDay);
  }

  /// Switches among static, dynamic, and custom pattern. Workouts stay.
  /// Leaving a pattern turns its first seven steps into the week.
  Future<void> setRoutineKind(int id, RoutineKind kind) async {
    final routine = await (_db.select(
      _db.routines,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (routine == null) {
      throw ArgumentError('That routine is gone.');
    }
    final current = RoutineKind.fromStorage(routine.kind);
    if (current == kind) {
      return;
    }
    await _db.transaction(() async {
      if (current == RoutineKind.customPattern) {
        await _weekFromPattern(id);
      }
      final String? anchor;
      if (kind == RoutineKind.customPattern) {
        anchor =
            routine.anchorMonday ?? formatIsoDate(dateOnly(DateTime.now()));
      } else if (current == RoutineKind.customPattern) {
        anchor = null;
      } else {
        anchor = routine.anchorMonday;
      }
      final updated =
          await (_db.update(
            _db.routines,
          )..where((row) => row.id.equals(id))).write(
            RoutinesCompanion(
              kind: Value(kind.storageKey),
              anchorMonday: Value(anchor),
            ),
          );
      if (updated == 0) {
        throw ArgumentError('That routine is gone.');
      }
    });
  }

  Future<void> _weekFromPattern(int routineId) async {
    final rows = await (_db.select(
      _db.routineWeekdays,
    )..where((row) => row.routineId.equals(routineId))).get();
    final byDay = {for (final row in rows) row.weekday: row};
    await (_db.delete(
      _db.routineWeekdays,
    )..where((row) => row.routineId.equals(routineId))).go();
    for (var weekday = DateTime.monday; weekday <= DateTime.sunday; weekday++) {
      final previous = byDay[weekday];
      await _db
          .into(_db.routineWeekdays)
          .insert(
            RoutineWeekdaysCompanion.insert(
              routineId: routineId,
              weekday: weekday,
              isRest: previous?.isRest ?? true,
              workoutId: Value(previous?.workoutId),
            ),
          );
    }
  }

  Future<void> pickWorkout({
    required int routineId,
    required DateTime day,
    required int workoutId,
  }) async {
    final workout = await (_db.select(
      _db.workouts,
    )..where((row) => row.id.equals(workoutId))).getSingleOrNull();
    if (workout == null || workout.routineId != routineId) {
      throw ArgumentError('That workout is not in this routine.');
    }
    await _db
        .into(_db.dayPicks)
        .insertOnConflictUpdate(
          DayPicksCompanion.insert(
            routineId: routineId,
            day: formatIsoDate(day),
            workoutId: Value(workoutId),
            isRest: const Value(false),
          ),
        );
  }

  /// What the swap control of [day] can offer: the routine's workouts, the
  /// workout or rest the day has now, and whether that comes from a swap.
  Future<DaySwap> daySwap(int routineId, DateTime day) async {
    final routine = await routineDetails(routineId);
    final date = dateOnly(day);
    final iso = formatIsoDate(date);
    final view = await _resolveToday(routine, date);
    final pick = await _pickOn(routineId, iso);
    final session = await _sessionOn(routineId, iso);
    return DaySwap(
      routineId: routineId,
      day: date,
      workouts: routine.workouts,
      workoutId: view is TodayWorkout ? view.workoutId : null,
      isRest: view is TodayRest,
      swapped: pick != null,
      logged: session != null && await _sessionHasLogs(session.id),
    );
  }

  /// Does [workoutId] on [day] instead of what the plan says, or rest when
  /// [workoutId] is null. Only that day changes; the rest of the calendar
  /// stays as it is. A logged day can change to another workout and keeps
  /// its logged sets, which the log form fits to the new workout's
  /// exercises; it can't become rest while it has logs.
  Future<void> swapDay({
    required int routineId,
    required DateTime day,
    int? workoutId,
  }) async {
    final iso = formatIsoDate(dateOnly(day));
    if (workoutId != null) {
      final workout = await (_db.select(
        _db.workouts,
      )..where((row) => row.id.equals(workoutId))).getSingleOrNull();
      if (workout == null || workout.routineId != routineId) {
        throw ArgumentError('That workout is not in this routine.');
      }
      final session = await _sessionOn(routineId, iso);
      if (session != null && await _sessionHasLogs(session.id)) {
        await _db.transaction(() async {
          await (_db.update(
            _db.sessions,
          )..where((row) => row.id.equals(session.id))).write(
            SessionsCompanion(
              workoutId: Value(workoutId),
              trainingSlotId: const Value(null),
            ),
          );
          await _db
              .into(_db.dayPicks)
              .insertOnConflictUpdate(
                DayPicksCompanion.insert(
                  routineId: routineId,
                  day: iso,
                  workoutId: Value(workoutId),
                  isRest: const Value(false),
                ),
              );
        });
        return;
      }
    }
    await _requireSwappable(routineId, iso);
    await _db
        .into(_db.dayPicks)
        .insertOnConflictUpdate(
          DayPicksCompanion.insert(
            routineId: routineId,
            day: iso,
            workoutId: Value(workoutId),
            isRest: Value(workoutId == null),
          ),
        );
  }

  /// Takes back [swapDay], so [day] follows the plan again.
  Future<void> clearDaySwap({
    required int routineId,
    required DateTime day,
  }) async {
    final iso = formatIsoDate(dateOnly(day));
    await _requireSwappable(routineId, iso);
    await (_db.delete(_db.dayPicks)..where(
          (row) => row.routineId.equals(routineId) & row.day.equals(iso),
        ))
        .go();
  }

  /// Free days of [routineId] from [start] for [days] days: rest days not
  /// logged, where a workout can be moved.
  Future<List<DateTime>> freeDays(
    int routineId,
    DateTime start, {
    int days = 14,
  }) async {
    final routine = await routineDetails(routineId);
    final free = <DateTime>[];
    for (var offset = 0; offset < days; offset++) {
      final day = addCalendarDays(dateOnly(start), offset);
      if (await _resolveToday(routine, day) is TodayRest &&
          !await _isLogged(routineId, formatIsoDate(day))) {
        free.add(day);
      }
    }
    return free;
  }

  Future<bool> _isLogged(int routineId, String iso) async {
    final session = await _sessionOn(routineId, iso);
    return session != null && await _sessionHasLogs(session.id);
  }

  Future<RoutineDetails> _calendarRoutine(int routineId) async {
    final routine = await routineDetails(routineId);
    if (routine.isDynamic) {
      throw ArgumentError('This routine has no calendar to move.');
    }
    return routine;
  }

  /// The workout [day] holds now, or throws when it has none to move.
  Future<int> _movableWorkout(RoutineDetails routine, DateTime day) async {
    final iso = formatIsoDate(day);
    if (await _isLogged(routine.id, iso)) {
      throw ArgumentError('This day is already logged.');
    }
    final view = await _resolveToday(routine, day);
    if (view is! TodayWorkout) {
      throw ArgumentError('There is no workout that day.');
    }
    return view.workoutId;
  }

  /// Where the workout on [iso] first came from: itself, or the day it was
  /// moved from.
  Future<String> _originOf(int routineId, String iso) async {
    final pick = await _pickOn(routineId, iso);
    return pick?.movedFrom ?? iso;
  }

  /// Writes the plan of each day in [changes] (a workout id, or null for
  /// rest, with where it came from) and returns how to undo it. A day that
  /// ends up as the template has it loses its row.
  Future<DayAdjustment> _adjustDays(
    RoutineDetails routine,
    Map<String, ({int? workoutId, String? movedFrom})> changes,
  ) {
    return _db.transaction(() async {
      final before = <String, DayPick?>{};
      for (final iso in changes.keys) {
        before[iso] = await _pickOn(routine.id, iso);
      }
      for (final MapEntry(key: iso, value: change) in changes.entries) {
        await _requireSwappable(routine.id, iso);
        final template = await _resolveToday(
          routine,
          parseIsoDate(iso),
          picks: false,
        );
        final movedFrom = change.movedFrom == iso ? null : change.movedFrom;
        final plain =
            movedFrom == null &&
            (change.workoutId == null
                ? template is TodayRest
                : template is TodayWorkout &&
                      template.workoutId == change.workoutId);
        final where = _db.delete(_db.dayPicks)
          ..where(
            (row) => row.routineId.equals(routine.id) & row.day.equals(iso),
          );
        if (plain) {
          await where.go();
          continue;
        }
        await _db
            .into(_db.dayPicks)
            .insertOnConflictUpdate(
              DayPicksCompanion.insert(
                routineId: routine.id,
                day: iso,
                workoutId: Value(change.workoutId),
                isRest: Value(change.workoutId == null),
                movedFrom: Value(movedFrom),
              ),
            );
      }
      return DayAdjustment(routine.id, before);
    });
  }

  /// Takes back one of the day adjustments below.
  Future<void> undoDayAdjustment(DayAdjustment adjustment) {
    return _db.transaction(() async {
      for (final MapEntry(key: iso, value: pick) in adjustment.before.entries) {
        if (await _isLogged(adjustment.routineId, iso)) {
          continue;
        }
        await (_db.delete(_db.dayPicks)..where(
              (row) =>
                  row.routineId.equals(adjustment.routineId) &
                  row.day.equals(iso),
            ))
            .go();
        if (pick != null) {
          await _db.into(_db.dayPicks).insert(pick);
        }
      }
    });
  }

  /// Moves the workout of [from] to [to], only on those dates: [from]
  /// becomes rest and the rest of the plan stays. [to] must be a free
  /// (rest) day, also of a later week; with [replace] a workout day takes
  /// the moved one in place of its own. Logged days never move.
  Future<DayAdjustment> moveWorkoutTo({
    required int routineId,
    required DateTime from,
    required DateTime to,
    bool replace = false,
  }) async {
    final routine = await _calendarRoutine(routineId);
    final fromDay = dateOnly(from);
    final toDay = dateOnly(to);
    if (fromDay == toDay) {
      throw ArgumentError('Pick another day.');
    }
    final workoutId = await _movableWorkout(routine, fromDay);
    final toIso = formatIsoDate(toDay);
    if (await _isLogged(routineId, toIso)) {
      throw ArgumentError('This day is already logged.');
    }
    final target = await _resolveToday(routine, toDay);
    if (target is! TodayRest && !(replace && target is TodayWorkout)) {
      throw ArgumentError('Pick a free day.');
    }
    final fromIso = formatIsoDate(fromDay);
    return _adjustDays(routine, {
      fromIso: (workoutId: null, movedFrom: null),
      toIso: (
        workoutId: workoutId,
        movedFrom: await _originOf(routineId, fromIso),
      ),
    });
  }

  /// Brings the workout of [from] forward to [to] (a rest day, or with
  /// [replace] a workout day). Same as [moveWorkoutTo].
  Future<DayAdjustment> pullDay({
    required int routineId,
    required DateTime from,
    required DateTime to,
    bool replace = false,
  }) =>
      moveWorkoutTo(routineId: routineId, from: from, to: to, replace: replace);

  /// Pushes the workout of [from] and the ones after it one day later, up
  /// to the first rest day, which takes the last of them. [from] becomes
  /// rest. Can run into the next week.
  Future<DayAdjustment> pushUntilRest({
    required int routineId,
    required DateTime from,
    int horizon = 14,
  }) async {
    final routine = await _calendarRoutine(routineId);
    final start = dateOnly(from);
    final chain = <(String, int)>[
      (formatIsoDate(start), await _movableWorkout(routine, start)),
    ];
    String? rest;
    for (var offset = 1; offset <= horizon && rest == null; offset++) {
      final day = addCalendarDays(start, offset);
      final iso = formatIsoDate(day);
      if (await _isLogged(routineId, iso)) {
        throw ArgumentError('A logged day is in the way.');
      }
      final view = await _resolveToday(routine, day);
      if (view is TodayRest) {
        rest = iso;
      } else if (view is TodayWorkout) {
        chain.add((iso, view.workoutId));
      } else {
        break;
      }
    }
    if (rest == null) {
      throw ArgumentError('There is no rest day to push into.');
    }
    final changes = <String, ({int? workoutId, String? movedFrom})>{
      chain.first.$1: (workoutId: null, movedFrom: null),
    };
    final days = [for (final link in chain) link.$1, rest];
    for (var index = 0; index < chain.length; index++) {
      changes[days[index + 1]] = (
        workoutId: chain[index].$2,
        movedFrom: await _originOf(routineId, chain[index].$1),
      );
    }
    return _adjustDays(routine, changes);
  }

  /// Makes [day] rest without moving anything else.
  Future<DayAdjustment> skipDay({
    required int routineId,
    required DateTime day,
  }) async {
    final routine = await _calendarRoutine(routineId);
    await _movableWorkout(routine, dateOnly(day));
    return _adjustDays(routine, {
      formatIsoDate(dateOnly(day)): (workoutId: null, movedFrom: null),
    });
  }

  /// Puts the 7 days from [weekStart] back on the plan, with the moves
  /// that came into or went out of them. Logged days stay.
  Future<DayAdjustment> resetWeek({
    required int routineId,
    required DateTime weekStart,
  }) async {
    await _calendarRoutine(routineId);
    final start = dateOnly(weekStart);
    final week = {
      for (var offset = 0; offset < 7; offset++)
        formatIsoDate(addCalendarDays(start, offset)),
    };
    final picks = await (_db.select(
      _db.dayPicks,
    )..where((row) => row.routineId.equals(routineId))).get();
    final days = {...week};
    for (final pick in picks) {
      final from = pick.movedFrom;
      if (from != null && week.contains(from)) {
        days.add(pick.day);
      }
      if (from != null && week.contains(pick.day)) {
        days.add(from);
      }
    }
    return _db.transaction(() async {
      final before = <String, DayPick?>{};
      for (final iso in days) {
        if (await _isLogged(routineId, iso)) {
          continue;
        }
        final pick = await _pickOn(routineId, iso);
        if (pick == null) {
          continue;
        }
        before[iso] = pick;
        await (_db.delete(_db.dayPicks)..where(
              (row) => row.routineId.equals(routineId) & row.day.equals(iso),
            ))
            .go();
      }
      return DayAdjustment(routineId, before);
    });
  }

  /// Gives each of [days] what [sources] (same length, a reordering of
  /// [days]) held: the "This week" drag. Only those dates change; logged
  /// days must keep their place.
  Future<DayAdjustment> rearrangeDays({
    required int routineId,
    required List<DateTime> days,
    required List<DateTime> sources,
  }) async {
    final routine = await _calendarRoutine(routineId);
    if (days.length != sources.length) {
      throw ArgumentError('Every day needs a source.');
    }
    final contents = <({int? workoutId, String? movedFrom})>[];
    for (final source in sources) {
      final day = dateOnly(source);
      final iso = formatIsoDate(day);
      final view = await _resolveToday(routine, day);
      contents.add(switch (view) {
        TodayWorkout(:final workoutId) => (
          workoutId: workoutId,
          movedFrom: await _originOf(routineId, iso),
        ),
        TodayRest() => (workoutId: null, movedFrom: null),
        _ => throw ArgumentError('This day has no plan to move.'),
      });
    }
    final changes = <String, ({int? workoutId, String? movedFrom})>{};
    for (var index = 0; index < days.length; index++) {
      final day = dateOnly(days[index]);
      final source = dateOnly(sources[index]);
      final iso = formatIsoDate(day);
      final logged = await _isLogged(routineId, iso);
      if (day == source) {
        continue;
      }
      if (logged || await _isLogged(routineId, formatIsoDate(source))) {
        throw ArgumentError('This day is already logged.');
      }
      changes[iso] = contents[index];
    }
    if (changes.isEmpty) {
      return DayAdjustment(routineId, const {});
    }
    return _adjustDays(routine, changes);
  }

  /// Moves the session logged on [from] to [to], today or before, for a
  /// workout done on another day than the one it was logged on. Its sets,
  /// notes and the day's own plan go with it. [to] must have nothing
  /// logged; a workout planned there goes to [from], otherwise [from]
  /// becomes rest. The rest of the plan stays where it is.
  Future<LoggedMove> moveLoggedDay({
    required int routineId,
    required DateTime from,
    required DateTime to,
    required DateTime now,
  }) async {
    final routine = await _calendarRoutine(routineId);
    final fromDay = dateOnly(from);
    final toDay = dateOnly(to);
    if (fromDay == toDay) {
      throw ArgumentError('Pick another day.');
    }
    if (toDay.isAfter(dateOnly(now))) {
      throw ArgumentError('A logged workout cannot move to a future day.');
    }
    final fromIso = formatIsoDate(fromDay);
    final toIso = formatIsoDate(toDay);
    final session = await _sessionOn(routineId, fromIso);
    if (session == null || !await _sessionHasLogs(session.id)) {
      throw ArgumentError('This day has nothing logged.');
    }
    if (await _isLogged(routineId, toIso)) {
      throw ArgumentError('This day is already logged.');
    }
    final target = await _resolveToday(routine, toDay);
    final displaced = target is TodayWorkout ? target.workoutId : null;
    return _db.transaction(() async {
      final before = {
        fromIso: await _pickOn(routineId, fromIso),
        toIso: await _pickOn(routineId, toIso),
      };
      await _moveSessionRows(routineId, session.id, fromIso, toIso);
      await _writePick(routineId, toIso, session.workoutId, fromIso);
      await _writePick(
        routineId,
        fromIso,
        displaced,
        displaced == null ? null : toIso,
      );
      return LoggedMove(routineId, fromDay, toDay, before);
    });
  }

  /// Puts a session moved with [moveLoggedDay] back on its day.
  Future<void> undoLoggedMove(LoggedMove move) async {
    final fromIso = formatIsoDate(move.from);
    final toIso = formatIsoDate(move.to);
    final session = await _sessionOn(move.routineId, toIso);
    if (session == null || await _isLogged(move.routineId, fromIso)) {
      return;
    }
    await _db.transaction(() async {
      await _moveSessionRows(move.routineId, session.id, toIso, fromIso);
      for (final MapEntry(key: iso, value: pick) in move.before.entries) {
        await (_db.delete(_db.dayPicks)..where(
              (row) =>
                  row.routineId.equals(move.routineId) & row.day.equals(iso),
            ))
            .go();
        if (pick != null) {
          await _db.into(_db.dayPicks).insert(pick);
        }
      }
    });
  }

  /// Moves session [sessionId] and the rows kept by day from [fromIso] to
  /// [toIso], dropping what an unlogged [toIso] had of its own.
  Future<void> _moveSessionRows(
    int routineId,
    int sessionId,
    String fromIso,
    String toIso,
  ) async {
    final empty = await _sessionOn(routineId, toIso);
    if (empty != null) {
      await _deleteSession(empty.id);
    }
    await (_db.delete(_db.dayPlanExercises)..where(
          (row) => row.routineId.equals(routineId) & row.day.equals(toIso),
        ))
        .go();
    await (_db.delete(_db.dayHistory)..where(
          (row) => row.routineId.equals(routineId) & row.day.equals(toIso),
        ))
        .go();
    await (_db.delete(_db.sessionNotes)..where(
          (row) => row.routineId.equals(routineId) & row.day.equals(toIso),
        ))
        .go();
    await (_db.update(_db.sessions)..where((row) => row.id.equals(sessionId)))
        .write(SessionsCompanion(loggedOn: Value(toIso)));
    await (_db.update(_db.dayPlanExercises)..where(
          (row) => row.routineId.equals(routineId) & row.day.equals(fromIso),
        ))
        .write(DayPlanExercisesCompanion(day: Value(toIso)));
    await (_db.update(_db.dayHistory)..where(
          (row) => row.routineId.equals(routineId) & row.day.equals(fromIso),
        ))
        .write(DayHistoryCompanion(day: Value(toIso)));
    await (_db.update(_db.sessionNotes)..where(
          (row) => row.routineId.equals(routineId) & row.day.equals(fromIso),
        ))
        .write(SessionNotesCompanion(day: Value(toIso)));
    await (_db.update(_db.nextAdjustments)..where(
          (row) =>
              row.routineId.equals(routineId) & row.afterDay.equals(fromIso),
        ))
        .write(NextAdjustmentsCompanion(afterDay: Value(toIso)));
  }

  /// Sets the day row of [iso]: [workoutId] (null for rest) moved from
  /// [movedFrom].
  Future<void> _writePick(
    int routineId,
    String iso,
    int? workoutId,
    String? movedFrom,
  ) async {
    await _db
        .into(_db.dayPicks)
        .insertOnConflictUpdate(
          DayPicksCompanion.insert(
            routineId: routineId,
            day: iso,
            workoutId: Value(workoutId),
            isRest: Value(workoutId == null),
            movedFrom: Value(movedFrom),
          ),
        );
  }

  /// The 7 plan days from [weekStart], with moves and swaps.
  Future<List<PlanDay>> planWeek(
    int routineId,
    DateTime weekStart,
    DateTime now,
  ) async {
    final start = dateOnly(weekStart);
    final end = addCalendarDays(start, 6);
    final byIso = <String, PlanDay>{};
    for (final month in {
      DateTime(start.year, start.month),
      DateTime(end.year, end.month),
    }) {
      for (final day in await planMonth(routineId, month, now)) {
        byIso[formatIsoDate(day.date)] = day;
      }
    }
    return [
      for (var offset = 0; offset < 7; offset++)
        ?byIso[formatIsoDate(addCalendarDays(start, offset))],
    ];
  }

  Future<void> _requireSwappable(int routineId, String iso) async {
    final session = await _sessionOn(routineId, iso);
    if (session == null) {
      return;
    }
    if (await _sessionHasLogs(session.id)) {
      throw ArgumentError('This day is already logged.');
    }
    // An empty session would keep the old workout on the day.
    await _deleteSession(session.id);
  }

  Future<bool> _sessionHasLogs(int sessionId) async {
    final log =
        await (_db.select(_db.exerciseLogs)
              ..where((row) => row.sessionId.equals(sessionId))
              ..limit(1))
            .getSingleOrNull();
    return log != null;
  }

  Future<DayPick?> _pickOn(int routineId, String iso) {
    return (_db.select(_db.dayPicks)..where(
          (row) => row.routineId.equals(routineId) & row.day.equals(iso),
        ))
        .getSingleOrNull();
  }

  /// The day as swapped with [swapDay], or null when it follows the plan.
  /// A logged day keeps the workout it was logged with.
  Future<TodayView?> _swappedDay(RoutineDetails routine, DateTime day) async {
    final iso = formatIsoDate(day);
    final pick = await _pickOn(routine.id, iso);
    if (pick == null || await _sessionOn(routine.id, iso) != null) {
      return null;
    }
    if (pick.isRest) {
      return const TodayRest();
    }
    if (!routine.workouts.any((workout) => workout.id == pick.workoutId)) {
      return null;
    }
    return _workoutToday(
      routine: routine,
      workoutId: pick.workoutId!,
      day: day,
      choices: routine.isDynamic ? routine.workouts : const [],
    );
  }

  /// [days] with the swaps of [swapDay] laid over the plan.
  Future<List<PlanDay>> _withSwaps(
    RoutineDetails routine,
    List<PlanDay> days,
    DateTime today,
  ) async {
    if (days.isEmpty) {
      return days;
    }
    final picks = {
      for (final pick in await (_db.select(
        _db.dayPicks,
      )..where((row) => row.routineId.equals(routine.id))).get())
        pick.day: pick,
    };
    if (picks.isEmpty) {
      return days;
    }
    final names = {
      for (final workout in routine.workouts) workout.id: workout.name,
    };
    final movedTo = {
      for (final pick in picks.values)
        if (pick.movedFrom != null) pick.movedFrom!: parseIsoDate(pick.day),
    };
    return [
      for (final day in days)
        switch (picks[formatIsoDate(day.date)]) {
          final pick?
              when !day.logged &&
                  (pick.isRest || names.containsKey(pick.workoutId)) =>
            _swappedPlanDay(
              routine,
              day,
              pick.isRest ? null : names[pick.workoutId],
              today,
              movedFrom: pick.movedFrom == null
                  ? null
                  : parseIsoDate(pick.movedFrom!),
              movedTo: pick.isRest ? movedTo[pick.day] : null,
            ),
          _ => day,
        },
    ];
  }

  PlanDay _swappedPlanDay(
    RoutineDetails routine,
    PlanDay day,
    String? workoutName,
    DateTime today, {
    DateTime? movedFrom,
    DateTime? movedTo,
  }) {
    final isRest = workoutName == null;
    return PlanDay(
      date: day.date,
      isToday: day.isToday,
      isRest: isRest,
      needsWorkout: false,
      workoutName: workoutName,
      shortLabel: routine.isPattern
          ? patternCalendarLabel(
              isRest: isRest,
              needsWorkout: false,
              workoutName: workoutName,
            )
          : planShortLabel(
              isRest: isRest,
              needsWorkout: false,
              workoutName: workoutName,
            ),
      logged: false,
      canLog: !isRest && !day.date.isAfter(today),
      swapped: true,
      movedFrom: movedFrom,
      movedTo: movedTo,
    );
  }

  /// The routine as a template file. With [withLogs] it also carries
  /// everything logged on it, so importing it brings the history along.
  Future<String> exportRoutine(int id, {bool withLogs = false}) async {
    await loadCatalog();
    final details = await routineDetails(id);
    final workouts = <TemplateWorkout>[];
    for (final summary in details.workouts) {
      final workout = await workoutDetails(summary.id);
      workouts.add(
        TemplateWorkout(
          name: workout.name,
          setRestSeconds: workout.setRestSeconds,
          exerciseRestSeconds: workout.exerciseRestSeconds,
          exercises: [
            for (final exercise in workout.exercises)
              TemplateExercise(
                exercise: exercise.exercise,
                sets: exercise.sets,
                reps: exercise.reps,
                repsMax: exercise.repsMax,
                customSets: exercise.customSets,
                note: exercise.note,
                groupId: exercise.groupId,
                groupRestSeconds: exercise.groupRestSeconds,
                targetWeightKg: exercise.targetWeightKg,
                targetDurationSeconds: exercise.targetDurationSeconds,
                targetSpeedKmh: exercise.targetSpeedKmh,
                restSeconds: exercise.restSeconds,
                increment: exercise.increment,
                intervals: [
                  for (final interval in exercise.intervals)
                    TemplateInterval(
                      speedKmh: interval.speedKmh,
                      durationSeconds: interval.durationSeconds,
                      unit: interval.unit,
                    ),
                ],
              ),
          ],
        ),
      );
    }
    final names = {
      for (final workout in details.workouts) workout.id: workout.name,
    };
    final slots = await trainingSlots(id);
    final custom = <String, Exercise>{};
    void take(Exercise exercise) {
      if (exercise.custom) {
        custom[exercise.storageKey] = exercise;
      }
    }

    for (final workout in workouts) {
      for (final exercise in workout.exercises) {
        take(exercise.exercise);
      }
    }
    for (final exercise in details.startWeightsKg.keys) {
      take(exercise);
    }
    final history = withLogs ? await _exportHistory(id, names) : null;
    if (history != null) {
      for (final session in history.sessions) {
        for (final lift in session.lifts) {
          take(lift.exercise);
        }
      }
      for (final adjustment in history.nextAdjustments) {
        take(adjustment.exercise);
      }
    }
    final customExercises = custom.values.toList()
      ..sort((a, b) => a.storageKey.compareTo(b.storageKey));
    return encodeTemplate(
      TemplateFile(
        name: details.name,
        kind: details.kind,
        increment: details.increment,
        restSeconds: details.restSeconds,
        exerciseRestSeconds: details.exerciseRestSeconds,
        progressionMode: details.progressionMode,
        volume: details.volume,
        rpe: details.rpe,
        deload: details.deload,
        anchorMonday: details.anchorMonday == null
            ? null
            : formatIsoDate(details.anchorMonday!),
        weekStart: details.weekStart,
        startWeightsKg: details.startWeightsKg,
        customExercises: customExercises,
        weekdays: [
          for (final day in details.days)
            TemplateWeekday(
              weekday: day.weekday,
              isRest: day.isRest,
              workoutName: day.workoutName,
            ),
        ],
        workouts: workouts,
        slots: [
          for (final slot in slots)
            if (names.containsKey(slot.workoutId)) names[slot.workoutId]!,
        ],
        patternStart: details.patternStart == null
            ? null
            : formatIsoDate(details.patternStart!),
        pattern: [
          for (final day in details.pattern)
            TemplatePatternDay(
              position: day.position,
              isRest: day.isRest,
              workoutName: day.workoutName,
            ),
        ],
        history: history,
      ),
    );
  }

  Future<TemplateHistory> _exportHistory(
    int routineId,
    Map<int, String> workoutNames,
  ) async {
    final slots =
        await (_db.select(_db.trainingSlots)
              ..where((row) => row.routineId.equals(routineId))
              ..orderBy([(row) => OrderingTerm.asc(row.sequenceIndex)]))
            .get();
    final slotIndexes = <int, int>{};
    var index = 0;
    for (final slot in slots) {
      if (workoutNames.containsKey(slot.workoutId)) {
        slotIndexes[slot.id] = index++;
      }
    }
    final sessions =
        await (_db.select(_db.sessions)
              ..where((row) => row.routineId.equals(routineId))
              ..orderBy([(row) => OrderingTerm.asc(row.loggedOn)]))
            .get();
    final exported = <TemplateSession>[];
    for (final session in sessions) {
      final workoutName = workoutNames[session.workoutId];
      if (workoutName == null) {
        continue;
      }
      final logs =
          await (_db.select(_db.exerciseLogs)
                ..where((row) => row.sessionId.equals(session.id))
                ..orderBy([(row) => OrderingTerm.asc(row.id)]))
              .get();
      final lifts = <TemplateLift>[];
      for (final log in logs) {
        final sets =
            await (_db.select(_db.setLogs)
                  ..where((row) => row.exerciseLogId.equals(log.id))
                  ..orderBy([(row) => OrderingTerm.asc(row.setIndex)]))
                .get();
        lifts.add(
          TemplateLift(
            exercise: log.exercise,
            weightKg: log.weightKg,
            targetReps: log.targetReps,
            sets: [
              for (final set in sets)
                TemplateLoggedSet(
                  setIndex: set.setIndex,
                  reps: set.reps,
                  weightKg: set.weightKg,
                  speedKmh: set.speedKmh,
                  durationSeconds: set.durationSeconds,
                  durationUnit: set.durationUnit,
                  warmup: set.isWarmup,
                  drop: set.isDrop,
                  timed: set.isTimed,
                  rpe: set.rpe,
                  completedAt: set.completedAt,
                ),
            ],
          ),
        );
      }
      exported.add(
        TemplateSession(
          day: session.loggedOn,
          startedAt: session.startedAt,
          finishedAt: session.finishedAt,
          gymCrowd: session.gymCrowd,
          workoutName: workoutName,
          slotIndex: session.trainingSlotId == null
              ? null
              : slotIndexes[session.trainingSlotId!],
          lifts: lifts,
        ),
      );
    }
    final adjustments =
        await (_db.select(_db.scheduleAdjustments)
              ..where((row) => row.routineId.equals(routineId))
              ..orderBy([(row) => OrderingTerm.asc(row.id)]))
            .get();
    final picks =
        await (_db.select(_db.dayPicks)
              ..where((row) => row.routineId.equals(routineId))
              ..orderBy([(row) => OrderingTerm.asc(row.day)]))
            .get();
    final nexts =
        await (_db.select(_db.nextAdjustments)
              ..where((row) => row.routineId.equals(routineId))
              ..orderBy([(row) => OrderingTerm.asc(row.id)]))
            .get();
    final notes =
        await (_db.select(_db.sessionNotes)
              ..where((row) => row.routineId.equals(routineId))
              ..orderBy([(row) => OrderingTerm.asc(row.day)]))
            .get();
    return TemplateHistory(
      notes: [
        for (final note in notes)
          TemplateNote(
            day: note.day,
            body: note.body,
            exercise: note.exercise.isEmpty
                ? null
                : Exercise.fromStorage(note.exercise),
          ),
      ],
      sessions: exported,
      scheduleAdjustments: [
        for (final adjustment in adjustments)
          TemplateScheduleAdjustment(
            fromDay: adjustment.fromDay,
            shiftDays: adjustment.shiftDays,
            kind: adjustment.kind,
          ),
      ],
      dayPicks: [
        for (final pick in picks)
          if (pick.isRest)
            TemplateDayPick(day: pick.day, workoutName: null)
          else if (workoutNames.containsKey(pick.workoutId))
            TemplateDayPick(
              day: pick.day,
              workoutName: workoutNames[pick.workoutId]!,
              movedFrom: pick.movedFrom,
            ),
      ],
      nextAdjustments: [
        for (final next in nexts)
          if (workoutNames.containsKey(next.workoutId))
            TemplateNextAdjustment(
              workoutName: workoutNames[next.workoutId]!,
              exercise: next.exercise,
              afterDay: next.afterDay,
              instances: next.instances,
              deltaKg: next.deltaKg,
              deltaSets: next.deltaSets,
              deltaReps: next.deltaReps,
            ),
      ],
    );
  }

  Future<void> _importHistory(
    int routineId,
    TemplateHistory history,
    Map<String, int> workoutIds,
    List<int> slotIds,
  ) async {
    for (final session in history.sessions) {
      final workoutId = workoutIds[session.workoutName];
      if (workoutId == null) {
        continue;
      }
      final slotIndex = session.slotIndex;
      final sessionId = await _db
          .into(_db.sessions)
          .insert(
            SessionsCompanion.insert(
              routineId: routineId,
              loggedOn: session.day,
              trainingSlotId: Value(
                slotIndex != null &&
                        slotIndex >= 0 &&
                        slotIndex < slotIds.length
                    ? slotIds[slotIndex]
                    : null,
              ),
              workoutId: workoutId,
              startedAt: Value(session.startedAt),
              finishedAt: Value(session.finishedAt),
              gymCrowd: Value(session.gymCrowd),
            ),
            mode: InsertMode.insertOrIgnore,
          );
      if (sessionId == 0) {
        continue;
      }
      for (final lift in session.lifts) {
        final logId = await _db
            .into(_db.exerciseLogs)
            .insert(
              ExerciseLogsCompanion.insert(
                sessionId: sessionId,
                exercise: lift.exercise,
                weightKg: lift.weightKg,
                targetReps: Value(lift.targetReps),
              ),
            );
        for (final set in lift.sets) {
          await _db
              .into(_db.setLogs)
              .insert(
                SetLogsCompanion.insert(
                  exerciseLogId: logId,
                  setIndex: set.setIndex,
                  reps: set.reps,
                  weightKg: Value(set.weightKg),
                  speedKmh: Value(set.speedKmh),
                  durationSeconds: Value(set.durationSeconds),
                  durationUnit: Value(set.durationUnit),
                  isWarmup: Value(set.warmup),
                  isDrop: Value(set.drop),
                  isTimed: Value(set.timed || lift.exercise.timed),
                  rpe: Value(set.rpe),
                  completedAt: Value(set.completedAt),
                ),
              );
        }
      }
    }
    for (final adjustment in history.scheduleAdjustments) {
      await _db
          .into(_db.scheduleAdjustments)
          .insert(
            ScheduleAdjustmentsCompanion.insert(
              routineId: routineId,
              fromDay: adjustment.fromDay,
              shiftDays: adjustment.shiftDays,
              kind: adjustment.kind,
            ),
          );
    }
    for (final pick in history.dayPicks) {
      final workoutId = workoutIds[pick.workoutName];
      if (workoutId == null && !pick.isRest) {
        continue;
      }
      await _db
          .into(_db.dayPicks)
          .insertOnConflictUpdate(
            DayPicksCompanion.insert(
              routineId: routineId,
              day: pick.day,
              workoutId: Value(workoutId),
              isRest: Value(pick.isRest),
              movedFrom: Value(pick.movedFrom),
            ),
          );
    }
    for (final note in history.notes) {
      await _db
          .into(_db.sessionNotes)
          .insertOnConflictUpdate(
            SessionNotesCompanion.insert(
              routineId: routineId,
              day: note.day,
              exercise: Value(note.exercise?.storageKey ?? ''),
              body: note.body,
            ),
          );
    }
    for (final next in history.nextAdjustments) {
      final workoutId = workoutIds[next.workoutName];
      if (workoutId == null) {
        continue;
      }
      await _db
          .into(_db.nextAdjustments)
          .insert(
            NextAdjustmentsCompanion.insert(
              routineId: routineId,
              workoutId: workoutId,
              exercise: next.exercise,
              afterDay: next.afterDay,
              instances: next.instances,
              deltaKg: Value(next.deltaKg),
              deltaSets: Value(next.deltaSets),
              deltaReps: Value(next.deltaReps),
            ),
          );
    }
  }

  Future<int> importRoutine(String source) async {
    await loadCatalog();
    return importTemplate(decodeTemplate(source));
  }

  /// Creates [program] from the user's weights and makes it the current
  /// routine. See [ProgramTemplate.build].
  Future<int> createProgram(
    ProgramTemplate program, {
    required String name,
    required Map<Exercise, double> weightsKg,
    int? days,
    List<TemplateWeekday>? weekdays,
    String Function(String english) translate = _identity,
  }) async {
    final built = program.build(
      name: _requireName(name),
      weightsKg: weightsKg,
      days: days,
      translate: translate,
    );
    final id = await importTemplate(
      weekdays == null ? built : built.withWeekdays(weekdays),
    );
    await setCurrentRoutine(id);
    return id;
  }

  /// Creates a routine from [file], as an import or a program template.
  Future<int> importTemplate(TemplateFile file) async {
    await loadCatalog();
    return _db.transaction(() async {
      for (final exercise in file.customExercises) {
        await _ensureCustom(exercise);
      }
      final id = await createRoutine(
        file.name,
        kind: file.kind,
        increment: file.increment,
        restSeconds: file.restSeconds,
        progressionMode: file.progressionMode,
        volume: file.volume,
        rpe: file.rpe,
        deload: file.deload,
        anchorMonday: file.anchorMonday == null
            ? null
            : parseIsoDate(file.anchorMonday!),
        patternStart: file.patternStart == null
            ? null
            : parseIsoDate(file.patternStart!),
      );
      await setExerciseRestSeconds(id, file.exerciseRestSeconds);
      if (file.kind == RoutineKind.staticWeek &&
          file.anchorMonday == null &&
          file.weekStart != DateTime.monday) {
        await setWeekStart(id, file.weekStart);
      }
      final idsByName = <String, int>{};
      for (final workout in file.workouts) {
        final workoutId = await createWorkout(
          routineId: id,
          name: workout.name,
        );
        idsByName[workout.name] = workoutId;
        if (workout.setRestSeconds != null ||
            workout.exerciseRestSeconds != null) {
          await setWorkoutRests(
            workoutId,
            setRestSeconds: workout.setRestSeconds,
            exerciseRestSeconds: workout.exerciseRestSeconds,
          );
        }
        for (final exercise in workout.exercises) {
          await addExercise(
            workoutId: workoutId,
            exercise: exercise.exercise,
            sets: exercise.sets,
            reps: exercise.reps,
            repsMax: exercise.repsMax,
            targetWeightKg: exercise.targetWeightKg,
            targetDurationSeconds: exercise.targetDurationSeconds,
            targetSpeedKmh: exercise.targetSpeedKmh,
            restSeconds: exercise.restSeconds,
            increment: exercise.increment,
            intervals: [
              for (final interval in exercise.intervals)
                LoggedInterval(
                  speedKmh: interval.speedKmh,
                  durationSeconds: interval.durationSeconds,
                  unit: interval.unit,
                ),
            ],
          );
          if (exercise.note case final note?) {
            await setExerciseNote(
              workoutId: workoutId,
              exercise: exercise.exercise,
              note: note,
            );
          }
          if (exercise.customSets.isNotEmpty &&
              exercise.exercise.kind == ExerciseKind.strength) {
            final added = await workoutDetails(workoutId);
            await setExerciseSets(
              id: added.exercises.last.id,
              sets: exercise.customSets,
            );
          }
          if (exercise.groupId != null) {
            final added = await workoutDetails(workoutId);
            await (_db.update(
              _db.workoutExercises,
            )..where((row) => row.id.equals(added.exercises.last.id))).write(
              WorkoutExercisesCompanion(
                groupId: Value(exercise.groupId),
                groupRestSeconds: Value(exercise.groupRestSeconds),
              ),
            );
          }
        }
      }
      for (final day in file.weekdays) {
        final linked = day.workoutName == null
            ? null
            : idsByName[day.workoutName!];
        await setWeekday(
          routineId: id,
          weekday: day.weekday,
          isRest: day.isRest,
          workoutId: day.isRest ? null : linked,
        );
      }
      for (final entry in file.startWeightsKg.entries) {
        await _db
            .into(_db.exerciseStarts)
            .insert(
              ExerciseStartsCompanion.insert(
                routineId: id,
                exercise: entry.key,
                startWeightKg: roundKg(entry.value),
              ),
            );
      }
      final slotIds = <int>[];
      for (var index = 0; index < file.slots.length; index++) {
        final workoutId = idsByName[file.slots[index]];
        if (workoutId == null) {
          throw ArgumentError('That file is not a template.');
        }
        final slotId = await _db
            .into(_db.trainingSlots)
            .insert(
              TrainingSlotsCompanion.insert(
                routineId: id,
                sequenceIndex: index,
                workoutId: workoutId,
              ),
            );
        slotIds.add(slotId);
      }
      for (var index = 0; index < file.pattern.length; index++) {
        final day = file.pattern[index];
        await addPatternDay(id);
        final linked = day.workoutName == null
            ? null
            : idsByName[day.workoutName!];
        await setPatternDay(
          routineId: id,
          position: index + 1,
          isRest: day.isRest,
          workoutId: day.isRest ? null : linked,
        );
      }
      final history = file.history;
      if (history != null) {
        await _importHistory(id, history, idsByName, slotIds);
      }
      return id;
    });
  }

  Future<List<RoutineExerciseProgress>> routineProgress(int routineId) async {
    final rows = await _db
        .customSelect(
          '''
          SELECT we.exercise AS exercise, we.reps AS reps
          FROM workout_exercises we
          INNER JOIN workouts w ON w.id = we.workout_id
          WHERE w.routine_id = ?
          ORDER BY w.position, we.position, we.exercise
          ''',
          variables: [Variable.withInt(routineId)],
        )
        .get();
    final streams = <({Exercise exercise, int? targetReps})>[];
    final seen = <String>{};
    for (final row in rows) {
      final exercise = Exercise.fromStorage(row.read<String>('exercise'));
      final reps = exercise.kind == ExerciseKind.strength
          ? row.read<int>('reps')
          : null;
      if (seen.add('${exercise.storageKey}|$reps')) {
        streams.add((exercise: exercise, targetReps: reps));
      }
    }
    final counts = <Exercise, int>{};
    for (final stream in streams) {
      counts[stream.exercise] = (counts[stream.exercise] ?? 0) + 1;
    }
    final progressRows = <RoutineExerciseProgress>[];
    for (final stream in streams) {
      final progress = await exerciseProgress(
        routineId,
        stream.exercise,
        targetReps: stream.targetReps,
      );
      final series = progress.series.isEmpty ? null : progress.series.first;
      final latest = series == null || series.points.isEmpty
          ? null
          : series.points.last;
      final alone = (counts[stream.exercise] ?? 0) < 2;
      progressRows.add(
        RoutineExerciseProgress(
          exercise: stream.exercise,
          targetReps: stream.targetReps,
          title: alone || stream.targetReps == null
              ? stream.exercise.label
              : '${stream.exercise.label} · ${stream.targetReps} reps',
          sessions: series?.points.length ?? 0,
          latestLabel: latest == null
              ? null
              : _formatProgress(latest.value, series!.unit),
          latestValue: latest?.value,
          latestUnit: series?.unit,
          points: series?.points ?? const [],
        ),
      );
    }
    return progressRows;
  }

  Future<ExerciseProgress> exerciseProgress(
    int routineId,
    Exercise exercise, {
    int? targetReps,
  }) async {
    final rows = await _db
        .customSelect(
          '''
          SELECT s.logged_on AS logged_on,
                 el.weight_kg AS weight_kg,
                 MAX(sl.speed_kmh) AS peak_speed,
                 MAX(CASE WHEN sl.set_index = 0 THEN sl.speed_kmh END) AS first_speed,
                 MAX(CASE WHEN sl.set_index = 0 THEN sl.duration_seconds END)
                   AS first_duration
          FROM exercise_logs el
          INNER JOIN sessions s ON s.id = el.session_id
          LEFT JOIN set_logs sl ON sl.exercise_log_id = el.id
          WHERE s.routine_id = ?
            AND el.exercise = ?
            ${targetReps == null ? '' : 'AND (el.target_reps = ? OR el.target_reps IS NULL)'}
          GROUP BY el.id
          HAVING COUNT(sl.id) = 0
            OR SUM(sl.is_warmup = 0 AND sl.is_drop = 0) > 0
          ORDER BY s.logged_on ASC, el.id ASC
          ''',
          variables: [
            Variable.withInt(routineId),
            Variable.withString(exercise.storageKey),
            if (targetReps != null) Variable.withInt(targetReps),
          ],
        )
        .get();
    final days = [
      for (final row in rows) parseIsoDate(row.read<String>('logged_on')),
    ];
    return switch (exercise.kind) {
      ExerciseKind.strength => ExerciseProgress(
        exercise: exercise,
        series: [
          ProgressSeries(
            label: 'Weight',
            unit: 'kg',
            points: await _strengthPoints(
              routineId,
              exercise,
              targetReps: targetReps,
            ),
          ),
        ],
      ),
      ExerciseKind.jogging => ExerciseProgress(
        exercise: exercise,
        series: [
          ProgressSeries(
            label: 'Speed',
            unit: 'km/h',
            points: _optionalPoints(rows, days, 'first_speed'),
          ),
          ProgressSeries(
            label: 'Minutes',
            unit: 'min',
            points: [
              for (var index = 0; index < rows.length; index++)
                if (rows[index].data['first_duration'] != null)
                  ProgressPoint(
                    day: days[index],
                    value: _asInt(rows[index].data['first_duration']) / 60,
                  ),
            ],
          ),
        ],
      ),
      ExerciseKind.sprinting => ExerciseProgress(
        exercise: exercise,
        series: [
          ProgressSeries(
            label: 'Peak speed',
            unit: 'km/h',
            points: _optionalPoints(rows, days, 'peak_speed'),
          ),
        ],
      ),
    };
  }

  /// Weight points of a strength stream, one per logged exercise and
  /// equipment item. A log done with one item (or none) keeps its logged
  /// weight; a log split over several items gives each its heaviest work set.
  Future<List<ProgressPoint>> _strengthPoints(
    int routineId,
    Exercise exercise, {
    int? targetReps,
  }) async {
    final rows = await _db
        .customSelect(
          '''
          SELECT el.id AS log_id,
                 s.logged_on AS logged_on,
                 el.weight_kg AS weight_kg,
                 sl.equipment_id AS equipment_id,
                 MAX(CASE WHEN sl.is_warmup = 0 AND sl.is_drop = 0
                   THEN sl.weight_kg END) AS top_kg
          FROM exercise_logs el
          INNER JOIN sessions s ON s.id = el.session_id
          LEFT JOIN set_logs sl ON sl.exercise_log_id = el.id
          WHERE s.routine_id = ?
            AND el.exercise = ?
            ${targetReps == null ? '' : 'AND (el.target_reps = ? OR el.target_reps IS NULL)'}
          GROUP BY el.id, sl.equipment_id
          HAVING COUNT(sl.id) = 0
            OR SUM(sl.is_warmup = 0 AND sl.is_drop = 0) > 0
          ORDER BY s.logged_on ASC, el.id ASC, sl.equipment_id ASC
          ''',
          variables: [
            Variable.withInt(routineId),
            Variable.withString(exercise.storageKey),
            if (targetReps != null) Variable.withInt(targetReps),
          ],
        )
        .get();
    final perLog = <int, int>{};
    for (final row in rows) {
      final id = row.read<int>('log_id');
      perLog[id] = (perLog[id] ?? 0) + 1;
    }
    return [
      for (final row in rows)
        ProgressPoint(
          day: parseIsoDate(row.read<String>('logged_on')),
          value:
              perLog[row.read<int>('log_id')]! > 1 && row.data['top_kg'] != null
              ? _asDouble(row.data['top_kg'])
              : _asDouble(row.data['weight_kg']),
          equipmentId: row.readNullable<int>('equipment_id'),
        ),
    ];
  }

  Future<List<({int sequenceIndex, int workoutId})>> trainingSlots(
    int routineId,
  ) async {
    final rows =
        await (_db.select(_db.trainingSlots)
              ..where((row) => row.routineId.equals(routineId))
              ..orderBy([(row) => OrderingTerm.asc(row.sequenceIndex)]))
            .get();
    return [
      for (final row in rows)
        (sequenceIndex: row.sequenceIndex, workoutId: row.workoutId),
    ];
  }

  Future<double?> prescribedWeight({
    required int routineId,
    required Exercise exercise,
    required DateTime day,
    int? targetReps,
    double? targetWeightKg,
    WeightIncrement? increment,
  }) async {
    final next = await _prescription(
      routineId: routineId,
      exercise: exercise,
      day: day,
      sets: 5,
      reps: targetReps ?? 5,
      matchReps: targetReps,
      targetWeightKg: targetWeightKg,
      increment: increment,
    );
    return next.weightKg;
  }

  /// Runs the routine's progression strategy for one lift on [day].
  Future<Prescription> _prescription({
    required int routineId,
    required Exercise exercise,
    required DateTime day,
    required int sets,
    required int reps,
    int? matchReps,
    double? targetWeightKg,
    WeightIncrement? increment,
    ProgressionMode? mode,
    VolumeSettings? volume,
    PreviousPerformance? previous,
    bool previousLoaded = false,
    int? equipmentId,
  }) async {
    final routine = await (_db.select(
      _db.routines,
    )..where((row) => row.id.equals(routineId))).getSingle();
    final step =
        increment ??
        WeightIncrement(
          unit: IncrementUnit.fromStorage(routine.incrementUnit),
          amount: routine.incrementAmount,
        );
    var chosen = mode ?? ProgressionMode.fromStorage(routine.progressionMode);
    var volumeRules = volume ?? _volumeOf(routine);
    if ((exercise.isBodyweight || exercise.timed) &&
        (chosen == ProgressionMode.linearWeight ||
            chosen == ProgressionMode.wave)) {
      // Bodyweight lifts add reps up to the top of the range, then
      // ballast; timed sets add seconds. See `bodyweightVolume`.
      chosen = ProgressionMode.linearVolume;
      volumeRules = bodyweightVolume(exercise, volumeRules.maxReps);
    }
    final strategy = progressionStrategy(chosen);
    final start = targetWeightKg ?? await _startWeight(routineId, exercise);
    final last = previousLoaded
        ? previous
        : await _previousLog(
            routineId: routineId,
            exercise: exercise,
            beforeIso: formatIsoDate(day),
            targetReps: matchReps,
            equipmentId: equipmentId,
          );
    final deload = _deloadOf(routine);
    final linear = strategy is LinearWeightProgression;
    final recent = linear && deload.enabled && last != null && deload.after > 1
        ? await _recentLogs(
            routineId: routineId,
            exercise: exercise,
            beforeIso: formatIsoDate(day),
            targetReps: matchReps,
            equipmentId: equipmentId,
            limit: deload.after,
          )
        : <PreviousPerformance>[?last];
    return strategy.next(
      ProgressionInput(
        plannedSets: sets,
        plannedReps: reps,
        startWeightKg: start,
        previous: last,
        increment: step,
        volume: volumeRules,
        rpe: _rpeOf(routine),
        recent: recent,
        deload: deload,
        sessionsBefore: strategy is WaveProgression
            ? await _sessionsBefore(
                routineId: routineId,
                exercise: exercise,
                beforeIso: formatIsoDate(day),
              )
            : 0,
      ),
    );
  }

  /// Logged sessions with work sets of one lift in a routine before a day.
  Future<int> _sessionsBefore({
    required int routineId,
    required Exercise exercise,
    required String beforeIso,
  }) async {
    final row = await _db
        .customSelect(
          '''
          SELECT COUNT(DISTINCT el.id) AS n
          FROM exercise_logs el
          INNER JOIN sessions s ON s.id = el.session_id
          INNER JOIN set_logs sl ON sl.exercise_log_id = el.id
          WHERE s.routine_id = ? AND el.exercise = ? AND s.logged_on < ?
            AND sl.is_warmup = 0 AND sl.is_drop = 0
          ''',
          variables: [
            Variable.withInt(routineId),
            Variable.withString(exercise.storageKey),
            Variable.withString(beforeIso),
          ],
        )
        .getSingle();
    return row.read<int>('n');
  }

  Future<void> logSession({
    required int routineId,
    required DateTime loggedOn,
    required int workoutId,
    int? trainingSlotId,
    required List<LoggedLift> lifts,
  }) {
    final seen = <Exercise>{};
    final cleanLifts = <LoggedLift>[];
    for (final lift in lifts) {
      if (!seen.add(lift.exercise)) {
        throw ArgumentError('Each exercise is logged once.');
      }
      cleanLifts.add(_cleanLift(lift));
    }

    final iso = formatIsoDate(loggedOn);
    return _db.transaction(() async {
      final workout = await (_db.select(
        _db.workouts,
      )..where((row) => row.id.equals(workoutId))).getSingleOrNull();
      if (workout == null || workout.routineId != routineId) {
        throw ArgumentError('That workout is not in this routine.');
      }
      if (trainingSlotId != null) {
        final slot = await (_db.select(
          _db.trainingSlots,
        )..where((row) => row.id.equals(trainingSlotId))).getSingleOrNull();
        if (slot == null ||
            slot.routineId != routineId ||
            slot.workoutId != workoutId) {
          throw ArgumentError('That training day is not in this routine.');
        }
      }

      final existing = await _sessionOn(routineId, iso);
      if (existing != null) {
        await _deleteSession(existing.id);
      }
      final sessionId = await _db
          .into(_db.sessions)
          .insert(
            SessionsCompanion.insert(
              routineId: routineId,
              loggedOn: iso,
              trainingSlotId: Value(trainingSlotId),
              workoutId: workoutId,
            ),
          );
      for (final lift in cleanLifts) {
        final logId = await _db
            .into(_db.exerciseLogs)
            .insert(
              ExerciseLogsCompanion.insert(
                sessionId: sessionId,
                exercise: lift.exercise,
                weightKg: lift.weightKg,
                targetReps: Value(lift.targetReps),
              ),
            );
        switch (lift.exercise.kind) {
          case ExerciseKind.strength:
            for (var index = 0; index < lift.reps.length; index++) {
              await _db
                  .into(_db.setLogs)
                  .insert(
                    SetLogsCompanion.insert(
                      exerciseLogId: logId,
                      setIndex: index,
                      reps: lift.reps[index],
                      isWarmup: Value(index < lift.warmupCount),
                      isTimed: Value(lift.exercise.timed),
                      weightKg: Value(
                        lift.setWeights != null &&
                                index < lift.setWeights!.length &&
                                lift.setWeights![index] != null
                            ? lift.setWeights![index]!
                            : lift.weightKg,
                      ),
                      rpe: Value(
                        lift.setRpe != null && index < lift.setRpe!.length
                            ? _cleanRpe(lift.setRpe![index])
                            : null,
                      ),
                    ),
                  );
            }
          case ExerciseKind.jogging:
            await _db
                .into(_db.setLogs)
                .insert(
                  SetLogsCompanion.insert(
                    exerciseLogId: logId,
                    setIndex: 0,
                    reps: 0,
                    speedKmh: Value(lift.speedKmh),
                    durationSeconds: Value(lift.durationSeconds),
                    durationUnit: const Value<String?>('min'),
                  ),
                );
          case ExerciseKind.sprinting:
            for (var index = 0; index < lift.intervals.length; index++) {
              final interval = lift.intervals[index];
              await _db
                  .into(_db.setLogs)
                  .insert(
                    SetLogsCompanion.insert(
                      exerciseLogId: logId,
                      setIndex: index,
                      reps: 0,
                      speedKmh: Value(interval.speedKmh),
                      durationSeconds: Value(interval.durationSeconds),
                      durationUnit: Value<String?>(interval.unit.storageKey),
                    ),
                  );
            }
        }
      }
    });
  }

  Future<void> saveStrengthSet({
    required int routineId,
    required DateTime loggedOn,
    required int workoutId,
    int? trainingSlotId,
    required Exercise exercise,
    required int targetReps,
    required int setIndex,
    required double weightKg,
    required int reps,
    bool warmup = false,
    bool drop = false,
    double? rpe,
    RepRange? range,
    DateTime? completedAt,
    DateTime? startedAt,
    int? equipmentId,
  }) {
    final cleanRpe = _cleanRpe(rpe);
    final aimed = warmup || drop ? null : range;
    if (exercise.kind != ExerciseKind.strength) {
      throw ArgumentError('That exercise is not a strength set.');
    }
    if (setIndex < 0 || reps < 0) {
      throw ArgumentError('Enter reps for every set.');
    }
    if ((weightKg < 0 && !exercise.isBodyweight) ||
        weightKg.isNaN ||
        weightKg.isInfinite) {
      throw ArgumentError('Enter a weight for every exercise.');
    }
    final cleanWeight = roundKg(weightKg);
    final iso = formatIsoDate(loggedOn);
    return _db.transaction(() async {
      final sessionId = await _ensureSession(
        routineId: routineId,
        iso: iso,
        workoutId: workoutId,
        trainingSlotId: trainingSlotId,
      );
      if (startedAt != null) {
        await (_db.update(_db.sessions)..where(
              (row) => row.id.equals(sessionId) & row.startedAt.isNull(),
            ))
            .write(SessionsCompanion(startedAt: Value(startedAt)));
      }
      final logId = await _ensureExerciseLog(
        sessionId: sessionId,
        exercise: exercise,
        weightKg: cleanWeight,
        targetReps: targetReps,
      );
      final previous =
          await (_db.select(_db.setLogs)..where(
                (row) =>
                    row.exerciseLogId.equals(logId) &
                    row.setIndex.equals(setIndex),
              ))
              .getSingleOrNull();
      await (_db.delete(_db.setLogs)..where(
            (row) =>
                row.exerciseLogId.equals(logId) & row.setIndex.equals(setIndex),
          ))
          .go();
      await _db
          .into(_db.setLogs)
          .insert(
            SetLogsCompanion.insert(
              exerciseLogId: logId,
              setIndex: setIndex,
              reps: reps,
              weightKg: Value(cleanWeight),
              isWarmup: Value(warmup),
              isDrop: Value(drop && !warmup),
              isTimed: Value(exercise.timed),
              equipmentId: Value(equipmentId),
              rpe: Value(cleanRpe),
              repsMin: Value(aimed?.min),
              repsMax: Value(aimed?.max),
              // Editing a set keeps the time it was first ticked off.
              completedAt: Value(previous?.completedAt ?? completedAt),
            ),
          );
      await _refreshExerciseWeight(logId);
    });
  }

  /// Sets the fixed note of [exercise] in [workoutId]. Blank clears it.
  Future<void> setExerciseNote({
    required int workoutId,
    required Exercise exercise,
    required String? note,
  }) async {
    final clean = note?.trim();
    await (_db.update(_db.workoutExercises)..where(
          (row) =>
              row.workoutId.equals(workoutId) &
              row.exercise.equalsValue(exercise),
        ))
        .write(
          WorkoutExercisesCompanion(
            note: Value(clean == null || clean.isEmpty ? null : clean),
          ),
        );
  }

  /// Sets the note of the session of [routineId] on [day], or of one
  /// [exercise] in it. Blank removes it.
  Future<void> setSessionNote({
    required int routineId,
    required DateTime day,
    Exercise? exercise,
    required String note,
  }) async {
    final iso = formatIsoDate(day);
    final key = exercise?.storageKey ?? '';
    final clean = note.trim();
    if (clean.isEmpty) {
      await (_db.delete(_db.sessionNotes)..where(
            (row) =>
                row.routineId.equals(routineId) &
                row.day.equals(iso) &
                row.exercise.equals(key),
          ))
          .go();
      return;
    }
    await _db
        .into(_db.sessionNotes)
        .insertOnConflictUpdate(
          SessionNotesCompanion.insert(
            routineId: routineId,
            day: iso,
            exercise: Value(key),
            body: clean,
          ),
        );
  }

  /// Notes of the session of [routineId] on [day], keyed by exercise
  /// storage key, with the empty key for the whole session.
  Future<Map<String, String>> sessionNotes(int routineId, DateTime day) async {
    final rows =
        await (_db.select(_db.sessionNotes)..where(
              (row) =>
                  row.routineId.equals(routineId) &
                  row.day.equals(formatIsoDate(day)),
            ))
            .get();
    return {for (final row in rows) row.exercise: row.body};
  }

  /// Stamps the end of the session on [loggedOn], if there is one.
  Future<void> finishSession({
    required int routineId,
    required DateTime loggedOn,
    required DateTime at,
  }) async {
    final session = await _sessionOn(routineId, formatIsoDate(loggedOn));
    if (session == null) {
      return;
    }
    await (_db.update(_db.sessions)..where((row) => row.id.equals(session.id)))
        .write(SessionsCompanion(finishedAt: Value(at)));
  }

  /// Saves how full the gym was during the session on [day]. Null clears it.
  Future<void> setGymCrowd({
    required int routineId,
    required DateTime day,
    required GymCrowd? crowd,
  }) async {
    final session = await _sessionOn(routineId, formatIsoDate(day));
    if (session == null) {
      return;
    }
    await (_db.update(_db.sessions)..where((row) => row.id.equals(session.id)))
        .write(SessionsCompanion(gymCrowd: Value(crowd?.value)));
  }

  /// How full the gym was during the session on [day], if it was asked.
  Future<GymCrowd?> gymCrowd(int routineId, DateTime day) async {
    final session = await _sessionOn(routineId, formatIsoDate(day));
    return GymCrowd.fromValue(session?.gymCrowd);
  }

  /// How long past finished workouts took, newest first, for the time
  /// left in [workoutId] of [routineId]. Leaves out the session on
  /// [day] and later ones. Start is the Train stamp or the first set
  /// ticked off.
  Future<DurationHistory> durationHistory({
    required int routineId,
    required int workoutId,
    required DateTime day,
  }) async {
    final rows =
        await (_db.select(_db.sessions)
              ..where(
                (row) =>
                    row.finishedAt.isNotNull() &
                    row.loggedOn.isSmallerThanValue(formatIsoDate(day)),
              )
              ..orderBy([(row) => OrderingTerm.desc(row.loggedOn)])
              ..limit(40))
            .get();
    final past = <PastWorkout>[];
    for (final row in rows) {
      final sets = await (_db.select(_db.setLogs).join([
        innerJoin(
          _db.exerciseLogs,
          _db.exerciseLogs.id.equalsExp(_db.setLogs.exerciseLogId),
        ),
      ])..where(_db.exerciseLogs.sessionId.equals(row.id))).get();
      final strength = [
        for (final joined in sets)
          if (joined.readTable(_db.exerciseLogs).exercise.kind ==
              ExerciseKind.strength)
            joined.readTable(_db.setLogs),
      ];
      DateTime? start = row.startedAt;
      for (final set in strength) {
        final at = set.completedAt;
        if (at != null && (start == null || at.isBefore(start))) {
          start = at;
        }
      }
      if (start == null) {
        continue;
      }
      past.add(
        PastWorkout(
          duration: row.finishedAt!.difference(start),
          sets: strength.length,
          sameWorkout: row.routineId == routineId && row.workoutId == workoutId,
        ),
      );
    }
    return DurationHistory.from(past);
  }

  /// Removes set [setIndex] of [exercise] from the session on [loggedOn].
  /// The sets after it move up one place, so the log has no gap.
  Future<void> deleteStrengthSet({
    required int routineId,
    required DateTime loggedOn,
    required Exercise exercise,
    required int setIndex,
  }) => clearStrengthSet(
    routineId: routineId,
    loggedOn: loggedOn,
    exercise: exercise,
    setIndex: setIndex,
    closeGap: true,
  );

  /// Moves the logged set at [from] to [to] in this session's sets of
  /// [exercise]; the sets in between shift by one. Sets without a log keep
  /// their place in the numbering.
  Future<void> moveStrengthSet({
    required int routineId,
    required DateTime loggedOn,
    required Exercise exercise,
    required int from,
    required int to,
  }) {
    final iso = formatIsoDate(loggedOn);
    return _db.transaction(() async {
      final session = await _sessionOn(routineId, iso);
      if (session == null || from == to) {
        return;
      }
      final log =
          await (_db.select(_db.exerciseLogs)..where(
                (row) =>
                    row.sessionId.equals(session.id) &
                    row.exercise.equalsValue(exercise),
              ))
              .getSingleOrNull();
      if (log == null) {
        return;
      }
      final rows = await (_db.select(
        _db.setLogs,
      )..where((row) => row.exerciseLogId.equals(log.id))).get();
      int moved(int index) {
        if (index == from) {
          return to;
        }
        if (from < to && index > from && index <= to) {
          return index - 1;
        }
        if (from > to && index >= to && index < from) {
          return index + 1;
        }
        return index;
      }

      for (final row in rows) {
        final index = moved(row.setIndex);
        if (index != row.setIndex) {
          await (_db.update(_db.setLogs)..where((r) => r.id.equals(row.id)))
              .write(SetLogsCompanion(setIndex: Value(index)));
        }
      }
    });
  }

  Future<void> clearStrengthSet({
    required int routineId,
    required DateTime loggedOn,
    required Exercise exercise,
    required int setIndex,
    bool closeGap = false,
  }) {
    final iso = formatIsoDate(loggedOn);
    return _db.transaction(() async {
      final session = await _sessionOn(routineId, iso);
      if (session == null) {
        return;
      }
      final log =
          await (_db.select(_db.exerciseLogs)..where(
                (row) =>
                    row.sessionId.equals(session.id) &
                    row.exercise.equalsValue(exercise),
              ))
              .getSingleOrNull();
      if (log == null) {
        return;
      }
      await (_db.delete(_db.setLogs)..where(
            (row) =>
                row.exerciseLogId.equals(log.id) &
                row.setIndex.equals(setIndex),
          ))
          .go();
      if (closeGap) {
        await _db.customUpdate(
          'UPDATE set_logs SET set_index = set_index - 1 '
          'WHERE exercise_log_id = ? AND set_index > ?',
          variables: [Variable.withInt(log.id), Variable.withInt(setIndex)],
          updates: {_db.setLogs},
        );
      }
      final remaining = await (_db.select(
        _db.setLogs,
      )..where((row) => row.exerciseLogId.equals(log.id))).get();
      if (remaining.isEmpty) {
        await (_db.delete(
          _db.exerciseLogs,
        )..where((row) => row.id.equals(log.id))).go();
        final others = await (_db.select(
          _db.exerciseLogs,
        )..where((row) => row.sessionId.equals(session.id))).get();
        if (others.isEmpty) {
          await (_db.delete(
            _db.sessions,
          )..where((row) => row.id.equals(session.id))).go();
        }
      } else {
        await _refreshExerciseWeight(log.id);
      }
    });
  }

  /// Writes jogging and sprint logs without removing strength sets.
  Future<void> saveLifts({
    required int routineId,
    required DateTime loggedOn,
    required int workoutId,
    int? trainingSlotId,
    required List<LoggedLift> lifts,
  }) {
    final seen = <Exercise>{};
    final cleanLifts = <LoggedLift>[];
    for (final lift in lifts) {
      if (lift.exercise.kind == ExerciseKind.strength) {
        continue;
      }
      if (!seen.add(lift.exercise)) {
        throw ArgumentError('Each exercise is logged once.');
      }
      cleanLifts.add(_cleanLift(lift));
    }
    final iso = formatIsoDate(loggedOn);
    return _db.transaction(() async {
      final sessionId = await _ensureSession(
        routineId: routineId,
        iso: iso,
        workoutId: workoutId,
        trainingSlotId: trainingSlotId,
      );
      for (final lift in cleanLifts) {
        final existing =
            await (_db.select(_db.exerciseLogs)..where(
                  (row) =>
                      row.sessionId.equals(sessionId) &
                      row.exercise.equalsValue(lift.exercise),
                ))
                .getSingleOrNull();
        if (existing != null) {
          await (_db.delete(
            _db.setLogs,
          )..where((row) => row.exerciseLogId.equals(existing.id))).go();
          await (_db.delete(
            _db.exerciseLogs,
          )..where((row) => row.id.equals(existing.id))).go();
        }
        final logId = await _db
            .into(_db.exerciseLogs)
            .insert(
              ExerciseLogsCompanion.insert(
                sessionId: sessionId,
                exercise: lift.exercise,
                weightKg: lift.weightKg,
                targetReps: Value(lift.targetReps),
              ),
            );
        switch (lift.exercise.kind) {
          case ExerciseKind.strength:
            break;
          case ExerciseKind.jogging:
            await _db
                .into(_db.setLogs)
                .insert(
                  SetLogsCompanion.insert(
                    exerciseLogId: logId,
                    setIndex: 0,
                    reps: 0,
                    speedKmh: Value(lift.speedKmh),
                    durationSeconds: Value(lift.durationSeconds),
                    durationUnit: const Value<String?>('min'),
                  ),
                );
          case ExerciseKind.sprinting:
            for (var index = 0; index < lift.intervals.length; index++) {
              final interval = lift.intervals[index];
              await _db
                  .into(_db.setLogs)
                  .insert(
                    SetLogsCompanion.insert(
                      exerciseLogId: logId,
                      setIndex: index,
                      reps: 0,
                      speedKmh: Value(interval.speedKmh),
                      durationSeconds: Value(interval.durationSeconds),
                      durationUnit: Value<String?>(interval.unit.storageKey),
                    ),
                  );
            }
        }
      }
    });
  }

  Future<int> _ensureSession({
    required int routineId,
    required String iso,
    required int workoutId,
    int? trainingSlotId,
  }) async {
    final workout = await (_db.select(
      _db.workouts,
    )..where((row) => row.id.equals(workoutId))).getSingleOrNull();
    if (workout == null || workout.routineId != routineId) {
      throw ArgumentError('That workout is not in this routine.');
    }
    if (trainingSlotId != null) {
      final slot = await (_db.select(
        _db.trainingSlots,
      )..where((row) => row.id.equals(trainingSlotId))).getSingleOrNull();
      if (slot == null ||
          slot.routineId != routineId ||
          slot.workoutId != workoutId) {
        throw ArgumentError('That training day is not in this routine.');
      }
    }
    final existing = await _sessionOn(routineId, iso);
    if (existing != null) {
      return existing.id;
    }
    return _db
        .into(_db.sessions)
        .insert(
          SessionsCompanion.insert(
            routineId: routineId,
            loggedOn: iso,
            trainingSlotId: Value(trainingSlotId),
            workoutId: workoutId,
          ),
        );
  }

  Future<int> _ensureExerciseLog({
    required int sessionId,
    required Exercise exercise,
    required double weightKg,
    required int targetReps,
  }) async {
    final existing =
        await (_db.select(_db.exerciseLogs)..where(
              (row) =>
                  row.sessionId.equals(sessionId) &
                  row.exercise.equalsValue(exercise),
            ))
            .getSingleOrNull();
    if (existing != null) {
      return existing.id;
    }
    return _db
        .into(_db.exerciseLogs)
        .insert(
          ExerciseLogsCompanion.insert(
            sessionId: sessionId,
            exercise: exercise,
            weightKg: weightKg,
            targetReps: Value(targetReps),
          ),
        );
  }

  Future<void> _refreshExerciseWeight(int logId) async {
    final sets =
        await (_db.select(_db.setLogs)
              ..where(
                (row) =>
                    row.exerciseLogId.equals(logId) &
                    row.isWarmup.equals(false) &
                    row.isDrop.equals(false),
              )
              ..orderBy([(row) => OrderingTerm.desc(row.setIndex)]))
            .get();
    if (sets.isEmpty) {
      return;
    }
    final weight = sets.first.weightKg;
    if (weight == null) {
      return;
    }
    await (_db.update(_db.exerciseLogs)..where((row) => row.id.equals(logId)))
        .write(ExerciseLogsCompanion(weightKg: Value(weight)));
  }

  Future<List<LoggedLift>> sessionLifts(int routineId, DateTime day) async {
    final session = await _sessionOn(routineId, formatIsoDate(day));
    if (session == null) {
      return const [];
    }
    final logs = await (_db.select(
      _db.exerciseLogs,
    )..where((row) => row.sessionId.equals(session.id))).get();
    final lifts = <LoggedLift>[];
    for (final log in logs) {
      final sets =
          await (_db.select(_db.setLogs)
                ..where((row) => row.exerciseLogId.equals(log.id))
                ..orderBy([(row) => OrderingTerm.asc(row.setIndex)]))
              .get();
      lifts.add(_liftFrom(log.exercise, log.weightKg, sets, log.targetReps));
    }
    return lifts;
  }

  /// Plan for the whole weeks (Monday to Sunday) that cover [month].
  Future<List<PlanDay>> planMonth(
    int routineId,
    DateTime month,
    DateTime now,
  ) async {
    final routine = await routineDetails(routineId);
    final today = dateOnly(now);
    final loggedOn = await _loggedIsoDates(routineId);
    final range = monthGridRange(month);
    final dates = [
      for (
        var date = range.start;
        !date.isAfter(range.end);
        date = addCalendarDays(date, 1)
      )
        date,
    ];
    if (routine.isPattern) {
      return _keepLoggedWorkouts(
        routine,
        await _withSwaps(routine, [
          for (final date in dates)
            _patternPlanDay(
              routine: routine,
              date: date,
              today: today,
              logged: loggedOn.contains(formatIsoDate(date)),
            ),
        ], today),
      );
    }
    return _keepLoggedWorkouts(
      routine,
      await _withSwaps(
        routine,
        await _weeklyPlanDays(routine, dates, today, loggedOn),
        today,
      ),
    );
  }

  /// Logged days show the workout they were logged with, not whatever the
  /// plan puts on that date now (after moving days or reordering workouts).
  Future<List<PlanDay>> _keepLoggedWorkouts(
    RoutineDetails routine,
    List<PlanDay> days,
  ) async {
    final rows = await _db
        .customSelect(
          '''
          SELECT s.logged_on AS logged_on, w.name AS workout_name
          FROM sessions s
          INNER JOIN workouts w ON w.id = s.workout_id
          WHERE s.routine_id = ?
          ''',
          variables: [Variable.withInt(routine.id)],
        )
        .get();
    final names = <String, String>{
      for (final row in rows)
        row.read<String>('logged_on'): row.read<String>('workout_name'),
    };
    return [
      for (final day in days)
        if (names[formatIsoDate(day.date)] case final name?)
          PlanDay(
            date: day.date,
            isToday: day.isToday,
            isRest: false,
            needsWorkout: false,
            workoutName: name,
            shortLabel: routine.isPattern
                ? patternCalendarLabel(
                    isRest: false,
                    needsWorkout: false,
                    workoutName: name,
                  )
                : planShortLabel(
                    isRest: false,
                    needsWorkout: false,
                    workoutName: name,
                  ),
            logged: true,
            canLog: true,
          )
        else
          day,
    ];
  }

  Future<List<PlanDay>> _weeklyPlanDays(
    RoutineDetails routine,
    List<DateTime> dates,
    DateTime today,
    Set<String> loggedOn,
  ) async {
    final names = {
      for (final workout in routine.workouts) workout.id: workout.name,
    };
    final byWeekday = {for (final day in routine.days) day.weekday: day};
    final slotWorkouts = <int, int>{};
    if (routine.anchorMonday != null) {
      for (final slot in await trainingSlots(routine.id)) {
        slotWorkouts[slot.sequenceIndex] = slot.workoutId;
      }
    }
    return [
      for (final date in dates)
        _planDay(
          routine: routine,
          date: date,
          today: today,
          weekday: byWeekday[routine.scheduleDay(date)?.weekday],
          names: names,
          slotWorkouts: slotWorkouts,
          logged: loggedOn.contains(formatIsoDate(date)),
        ),
    ];
  }

  Future<List<PlanDay>> planDays(int routineId, DateTime now) async {
    final routine = await routineDetails(routineId);
    final today = dateOnly(now);
    final loggedOn = await _loggedIsoDates(routineId);
    if (routine.isPattern) {
      return _keepLoggedWorkouts(
        routine,
        await _withSwaps(
          routine,
          _patternPlanDays(routine, today, loggedOn),
          today,
        ),
      );
    }
    final shifted = routine.shifts.fold<int>(
      0,
      (sum, shift) => sum + shift.days,
    );
    final dates = routine.anchorMonday == null
        ? [
            for (var offset = 0; offset < 7; offset++)
              addCalendarDays(startOfWeek(today, routine.weekStart), offset),
          ]
        : [
            // Whole weeks, so the plan grid never cuts a week short.
            for (
              var offset = 0;
              offset < _wholeWeeks(templateLengthDays + shifted);
              offset++
            )
              addCalendarDays(routine.anchorMonday!, offset),
          ];

    return _keepLoggedWorkouts(
      routine,
      await _withSwaps(
        routine,
        await _weeklyPlanDays(routine, dates, today, loggedOn),
        today,
      ),
    );
  }

  PlanDay _planDay({
    required RoutineDetails routine,
    required DateTime date,
    required DateTime today,
    required WeekdayRow? weekday,
    required Map<int, String> names,
    required Map<int, int> slotWorkouts,
    required bool logged,
  }) {
    final isToday = date == today;
    final plan = routine.scheduleDay(date) ?? date;
    var isRest = true;
    var needsWorkout = false;
    int? workoutId;

    if (routine.scheduleDay(date) == null) {
      // A gap left by a postponed workout is rest.
    } else if (weekday != null && routine.anchorMonday != null) {
      if (templateWindow(routine.anchorMonday!, plan) ==
              TemplateWindow.inside &&
          !weekday.isRest) {
        isRest = false;
        workoutId = weekday.workoutId;
        if (workoutId == null) {
          final sequence = templateSequenceIndex(routine.anchorMonday!, plan);
          workoutId = sequence == null ? null : slotWorkouts[sequence];
          if (workoutId == null) {
            isRest = true;
          }
        }
      }
    } else if (weekday != null && !weekday.isRest) {
      isRest = false;
      workoutId = weekday.workoutId;
      needsWorkout = workoutId == null;
    }

    final workoutName = workoutId == null ? null : names[workoutId];
    return PlanDay(
      date: date,
      isToday: isToday,
      isRest: isRest,
      needsWorkout: needsWorkout,
      workoutName: workoutName,
      shortLabel: planShortLabel(
        isRest: isRest,
        needsWorkout: needsWorkout,
        workoutName: workoutName,
      ),
      logged: logged && !isRest,
      canLog: !date.isAfter(today) && workoutId != null,
    );
  }

  List<PlanDay> _patternPlanDays(
    RoutineDetails routine,
    DateTime today,
    Set<String> loggedOn,
  ) {
    final monday = addCalendarDays(today, DateTime.monday - today.weekday);
    final dates = [
      for (var offset = 0; offset < templateLengthDays; offset++)
        addCalendarDays(monday, offset),
    ];
    return [
      for (final date in dates)
        _patternPlanDay(
          routine: routine,
          date: date,
          today: today,
          logged: loggedOn.contains(formatIsoDate(date)),
        ),
    ];
  }

  PlanDay _patternPlanDay({
    required RoutineDetails routine,
    required DateTime date,
    required DateTime today,
    required bool logged,
  }) {
    final isToday = date == today;
    final plan = routine.scheduleDay(date);
    if (plan == null) {
      return PlanDay(
        date: date,
        isToday: isToday,
        isRest: true,
        needsWorkout: false,
        workoutName: null,
        shortLabel: patternCalendarLabel(
          isRest: true,
          needsWorkout: false,
          workoutName: null,
        ),
        logged: false,
        canLog: false,
      );
    }
    final step = routine.stepOn(plan);
    if (step == null) {
      return PlanDay(
        date: date,
        isToday: isToday,
        isRest: false,
        needsWorkout: true,
        workoutName: null,
        shortLabel: '?',
        logged: false,
        canLog: false,
      );
    }
    final needsWorkout = !step.isRest && step.workoutId == null;
    final workoutName = step.isRest || needsWorkout
        ? null
        : (step.workoutName ?? 'Workout');
    return PlanDay(
      date: date,
      isToday: isToday,
      isRest: step.isRest,
      needsWorkout: needsWorkout,
      workoutName: workoutName,
      shortLabel: patternCalendarLabel(
        isRest: step.isRest,
        needsWorkout: needsWorkout,
        workoutName: step.workoutName,
      ),
      logged: logged && workoutName != null,
      canLog: !date.isAfter(today) && workoutName != null,
    );
  }

  Future<Set<String>> _loggedIsoDates(int routineId) async {
    final rows = await (_db.select(
      _db.sessions,
    )..where((row) => row.routineId.equals(routineId))).get();
    return {for (final row in rows) row.loggedOn};
  }

  Future<HomeData> loadHome(DateTime now, {int? routineId}) async {
    final day = dateOnly(now);
    final id = routineId ?? await currentRoutineId();
    if (id == null) {
      return HomeData(
        day: day,
        routineId: null,
        routineName: null,
        today: const TodayNone(),
      );
    }
    final routine = await routineDetails(id);
    return HomeData(
      day: day,
      routineId: routine.id,
      routineName: routine.name,
      today: await _resolveToday(routine, day),
      kind: routine.kind,
      missed: await missedWorkouts(routine.id, day),
      skippedToday: await _skippedToday(routine.id, day),
      nextWorkout: await nextWorkout(routine.id, day),
    );
  }

  Future<TodayView> loadDay(int routineId, DateTime day) async {
    final routine = await routineDetails(routineId);
    return _resolveToday(routine, dateOnly(day));
  }

  /// The log form for [day], or for today when [day] is null. Past days can
  /// be logged too; the future cannot. The later sessions are not stored, so
  /// their prescription follows whatever is logged before them, and a later
  /// day that is already logged keeps its own sets.
  Future<LogFormData?> loadLogForm(
    DateTime now, {
    int? routineId,
    DateTime? day,
  }) async {
    final today = dateOnly(now);
    final target = day == null ? today : dateOnly(day);
    if (target.isAfter(today)) {
      return null;
    }
    final id = routineId ?? await currentRoutineId();
    if (id == null) {
      return null;
    }
    final view = await loadDay(id, target);
    return _logForm(id, target, view);
  }

  Future<LogFormData?> _logForm(
    int routineId,
    DateTime day,
    TodayView view,
  ) async {
    final today = view;
    if (today is! TodayWorkout) {
      return null;
    }
    final logs = await sessionLifts(routineId, day);
    final plan = await dayPlan(routineId, day, workoutId: today.workoutId);
    if (plan != null) {
      return LogFormData(
        routineId: routineId,
        workoutId: today.workoutId,
        trainingSlotId: today.trainingSlotId,
        day: day,
        workoutName: today.workoutName,
        updating: logs.isNotEmpty,
        exercises: _planSeeds(today.exercises, plan, logs),
      );
    }
    final assigned = _assignLogs(today.exercises, logs);
    return LogFormData(
      routineId: routineId,
      workoutId: today.workoutId,
      trainingSlotId: today.trainingSlotId,
      day: day,
      workoutName: today.workoutName,
      updating: logs.isNotEmpty,
      exercises: [
        for (var index = 0; index < today.exercises.length; index++)
          _seedExercise(
            today.exercises[index],
            assigned[index],
            substitute:
                assigned[index] != null &&
                    assigned[index]!.exercise != today.exercises[index].exercise
                ? assigned[index]!.exercise
                : null,
          ),
      ],
    );
  }

  /// The log form of a day with its own plan: the plan's exercises and
  /// sets, each with the rests and progression of the workout exercise it
  /// stands for, and what was logged for it.
  List<LogExerciseSeed> _planSeeds(
    List<PrescribedExercise> prescribed,
    List<DayPlanExercise> plan,
    List<LoggedLift> logs,
  ) {
    final unused = [...logs];
    LoggedLift? take(Exercise exercise) {
      final at = unused.indexWhere((lift) => lift.exercise == exercise);
      return at < 0 ? null : unused.removeAt(at);
    }

    final strength = [
      for (final exercise in prescribed)
        if (exercise.exercise.kind == ExerciseKind.strength) exercise,
    ];
    final seeds = <LogExerciseSeed>[];
    for (final entry in plan) {
      PrescribedExercise? base;
      for (final exercise in prescribed) {
        if (exercise.exercise.storageKey == entry.origin) {
          base = exercise;
          break;
        }
      }
      if (entry.exercise.kind != ExerciseKind.strength) {
        if (base != null) {
          seeds.add(_seedExercise(base, take(base.exercise)));
        }
        continue;
      }
      final work = [
        for (final set in entry.sets)
          if (set.isWork) set,
      ];
      final same = base != null && base.exercise == entry.exercise;
      final rests = base ?? strength.firstOrNull;
      final first = work.firstOrNull ?? entry.sets.firstOrNull;
      final planned = PrescribedExercise(
        exercise: same ? base.exercise : entry.exercise,
        sets: work.length,
        reps: base?.reps ?? first?.reps ?? 0,
        repsMax: base?.repsMax ?? first?.repsMax,
        weightKg: work.lastOrNull?.weightKg ?? base?.weightKg,
        restSeconds: rests?.restSeconds ?? defaultRestSeconds,
        exerciseRestSeconds:
            rests?.exerciseRestSeconds ?? defaultExerciseRestSeconds,
        previousKg: same ? base.previousKg : null,
        previousReps: same ? base.previousReps : null,
        plannedSets: entry.sets,
        groupId: entry.groupId,
        groupRestSeconds: base?.groupRestSeconds,
        planReps: base?.planReps ?? first?.reps,
        equipmentId: same ? base.equipmentId : null,
      );
      seeds.add(
        _seedExercise(
          planned,
          take(entry.exercise),
          origin: entry.origin,
          added: entry.origin == null,
        ),
      );
    }
    return seeds;
  }

  /// The day's own plan of [routineId] on [day], or null when the day
  /// follows the routine. With [workoutId], a plan saved for another
  /// workout (the day was swapped since) counts as none.
  Future<List<DayPlanExercise>?> dayPlan(
    int routineId,
    DateTime day, {
    int? workoutId,
  }) async {
    final rows =
        await (_db.select(_db.dayPlanExercises)
              ..where(
                (row) =>
                    row.routineId.equals(routineId) &
                    row.day.equals(formatIsoDate(day)),
              )
              ..orderBy([(row) => OrderingTerm.asc(row.position)]))
            .get();
    if (rows.isEmpty ||
        (workoutId != null && rows.any((row) => row.workoutId != workoutId))) {
      return null;
    }
    return [
      for (final row in rows)
        DayPlanExercise(
          exercise: row.exercise,
          origin: row.origin,
          groupId: row.groupId,
          sets: DayPlanExercise.decodeSets(row.sets),
        ),
    ];
  }

  /// Saves [plan] as the structure of [workoutId] on [day], for this day
  /// only. The routine is left alone.
  Future<void> saveDayPlan({
    required int routineId,
    required DateTime day,
    required int workoutId,
    required List<DayPlanExercise> plan,
  }) {
    final iso = formatIsoDate(day);
    final seen = <Exercise>{};
    for (final entry in plan) {
      if (!seen.add(entry.exercise)) {
        throw ArgumentError('Each exercise is logged once.');
      }
    }
    return _db.transaction(() async {
      for (final entry in plan) {
        await _ensureCustom(entry.exercise);
      }
      await (_db.delete(_db.dayPlanExercises)..where(
            (row) => row.routineId.equals(routineId) & row.day.equals(iso),
          ))
          .go();
      for (final (position, entry) in plan.indexed) {
        await _db
            .into(_db.dayPlanExercises)
            .insert(
              DayPlanExercisesCompanion.insert(
                routineId: routineId,
                day: iso,
                workoutId: workoutId,
                position: position,
                exercise: entry.exercise,
                origin: Value(entry.origin),
                groupId: Value(entry.groupId),
                sets: DayPlanExercise.encodeSets(entry.sets),
              ),
            );
      }
    });
  }

  /// Most changes a day keeps to undo.
  static const dayHistoryLimit = 100;

  /// Runs [action], a change to the workout of [routineId] on [day], and
  /// keeps the day as it was before it so [undoDayChange] can bring it
  /// back. [label] says what the change did and [exercise] what it was
  /// about. Nothing is kept when [action] throws.
  Future<T> recordDayChange<T>({
    required int routineId,
    required DateTime day,
    required String label,
    Exercise? exercise,
    required Future<T> Function() action,
  }) async {
    final iso = formatIsoDate(day);
    final snapshot = await _daySnapshot(routineId, iso);
    final id = await _db
        .into(_db.dayHistory)
        .insert(
          DayHistoryCompanion.insert(
            routineId: routineId,
            day: iso,
            label: label,
            detail: Value(exercise?.storageKey ?? ''),
            at: DateTime.now(),
            snapshot: snapshot,
          ),
        );
    try {
      final result = await action();
      final old =
          await (_db.select(_db.dayHistory)
                ..where(
                  (row) =>
                      row.routineId.equals(routineId) & row.day.equals(iso),
                )
                ..orderBy([(row) => OrderingTerm.desc(row.id)])
                ..limit(1, offset: dayHistoryLimit))
              .getSingleOrNull();
      if (old != null) {
        await (_db.delete(_db.dayHistory)..where(
              (row) =>
                  row.routineId.equals(routineId) &
                  row.day.equals(iso) &
                  row.id.isSmallerOrEqualValue(old.id),
            ))
            .go();
      }
      return result;
    } catch (_) {
      await (_db.delete(
        _db.dayHistory,
      )..where((row) => row.id.equals(id))).go();
      rethrow;
    }
  }

  /// Changes made to the workout of [routineId] on [day], newest first.
  Future<List<DayChange>> dayHistory(int routineId, DateTime day) async {
    final rows =
        await (_db.select(_db.dayHistory)
              ..where(
                (row) =>
                    row.routineId.equals(routineId) &
                    row.day.equals(formatIsoDate(day)),
              )
              ..orderBy([(row) => OrderingTerm.desc(row.id)]))
            .get();
    return [
      for (final row in rows)
        DayChange(id: row.id, label: row.label, detail: row.detail, at: row.at),
    ];
  }

  /// Undoes change [id] of [routineId] on [day] and every change after it:
  /// the day's strength logs and plan go back to how they were before it.
  /// Null [id] undoes the last change. Returns the change undone, or null
  /// when there was nothing to undo.
  Future<DayChange?> undoDayChange({
    required int routineId,
    required DateTime day,
    int? id,
  }) {
    final iso = formatIsoDate(day);
    return _db.transaction(() async {
      final query = _db.select(_db.dayHistory)
        ..where(
          (row) =>
              row.routineId.equals(routineId) &
              row.day.equals(iso) &
              (id == null ? const Constant(true) : row.id.equals(id)),
        )
        ..orderBy([(row) => OrderingTerm.desc(row.id)])
        ..limit(1);
      final row = await query.getSingleOrNull();
      if (row == null) {
        return null;
      }
      await _restoreDay(routineId, iso, row.snapshot);
      await (_db.delete(_db.dayHistory)..where(
            (other) =>
                other.routineId.equals(routineId) &
                other.day.equals(iso) &
                other.id.isBiggerOrEqualValue(row.id),
          ))
          .go();
      return DayChange(
        id: row.id,
        label: row.label,
        detail: row.detail,
        at: row.at,
      );
    });
  }

  /// The strength logs and plan of a day, as JSON.
  Future<String> _daySnapshot(int routineId, String iso) async {
    final plan =
        await (_db.select(_db.dayPlanExercises)
              ..where(
                (row) => row.routineId.equals(routineId) & row.day.equals(iso),
              )
              ..orderBy([(row) => OrderingTerm.asc(row.position)]))
            .get();
    final session = await _sessionOn(routineId, iso);
    final logs = <Map<String, Object?>>[];
    if (session != null) {
      final rows = await (_db.select(
        _db.exerciseLogs,
      )..where((row) => row.sessionId.equals(session.id))).get();
      for (final log in rows) {
        if (log.exercise.kind != ExerciseKind.strength) {
          continue;
        }
        final sets = await (_db.select(
          _db.setLogs,
        )..where((row) => row.exerciseLogId.equals(log.id))).get();
        logs.add({
          'exercise': log.exercise.storageKey,
          'weightKg': log.weightKg,
          'targetReps': log.targetReps,
          'sets': [for (final set in sets) set.toJson()],
        });
      }
    }
    return jsonEncode({
      'plan': [
        for (final row in plan)
          {
            'workoutId': row.workoutId,
            'exercise': row.exercise.storageKey,
            'origin': row.origin,
            'groupId': row.groupId,
            'sets': row.sets,
          },
      ],
      'session': session == null
          ? null
          : {
              'workoutId': session.workoutId,
              'trainingSlotId': session.trainingSlotId,
              'startedAt': session.startedAt?.millisecondsSinceEpoch,
              'finishedAt': session.finishedAt?.millisecondsSinceEpoch,
              'gymCrowd': session.gymCrowd,
            },
      'logs': logs,
    });
  }

  /// Puts back a day saved by [_daySnapshot]. Cardio logs stay as they are.
  Future<void> _restoreDay(int routineId, String iso, String text) async {
    final data = jsonDecode(text) as Map<String, Object?>;
    await (_db.delete(_db.dayPlanExercises)..where(
          (row) => row.routineId.equals(routineId) & row.day.equals(iso),
        ))
        .go();
    for (final (position, item) in (data['plan'] as List).indexed) {
      final entry = item as Map<String, Object?>;
      await _db
          .into(_db.dayPlanExercises)
          .insert(
            DayPlanExercisesCompanion.insert(
              routineId: routineId,
              day: iso,
              workoutId: entry['workoutId'] as int,
              position: position,
              exercise: Exercise.fromStorage(entry['exercise'] as String),
              origin: Value(entry['origin'] as String?),
              groupId: Value(entry['groupId'] as int?),
              sets: entry['sets'] as String,
            ),
          );
    }
    var session = await _sessionOn(routineId, iso);
    if (session != null) {
      final rows = await (_db.select(
        _db.exerciseLogs,
      )..where((row) => row.sessionId.equals(session.id))).get();
      for (final log in rows) {
        if (log.exercise.kind != ExerciseKind.strength) {
          continue;
        }
        await (_db.delete(
          _db.setLogs,
        )..where((row) => row.exerciseLogId.equals(log.id))).go();
        await (_db.delete(
          _db.exerciseLogs,
        )..where((row) => row.id.equals(log.id))).go();
      }
    }
    final saved = data['session'] as Map<String, Object?>?;
    if (saved == null) {
      if (session != null && !await _sessionHasLogs(session.id)) {
        await (_db.delete(
          _db.sessions,
        )..where((row) => row.id.equals(session.id))).go();
      }
      return;
    }
    DateTime? time(Object? millis) =>
        millis is int ? DateTime.fromMillisecondsSinceEpoch(millis) : null;
    final values = SessionsCompanion(
      workoutId: Value(saved['workoutId'] as int),
      trainingSlotId: Value(saved['trainingSlotId'] as int?),
      startedAt: Value(time(saved['startedAt'])),
      finishedAt: Value(time(saved['finishedAt'])),
      gymCrowd: Value(saved['gymCrowd'] as int?),
    );
    final int sessionId;
    if (session == null) {
      sessionId = await _db
          .into(_db.sessions)
          .insert(
            values.copyWith(routineId: Value(routineId), loggedOn: Value(iso)),
          );
    } else {
      sessionId = session.id;
      await (_db.update(
        _db.sessions,
      )..where((row) => row.id.equals(sessionId))).write(values);
    }
    for (final item in data['logs'] as List) {
      final log = item as Map<String, Object?>;
      final logId = await _db
          .into(_db.exerciseLogs)
          .insert(
            ExerciseLogsCompanion.insert(
              sessionId: sessionId,
              exercise: Exercise.fromStorage(log['exercise'] as String),
              weightKg: (log['weightKg'] as num).toDouble(),
              targetReps: Value(log['targetReps'] as int?),
            ),
          );
      for (final set in log['sets'] as List) {
        final row = SetLog.fromJson(set as Map<String, Object?>)
            .copyWith(exerciseLogId: logId);
        await _db
            .into(_db.setLogs)
            .insert(row.toCompanion(true).copyWith(id: const Value.absent()));
      }
    }
  }

  /// Turns logged set [setIndex] of [exercise] on [loggedOn] into a warm-up,
  /// or back into a work set. A warm-up aims at no rep range.
  Future<void> setLoggedWarmup({
    required int routineId,
    required DateTime loggedOn,
    required Exercise exercise,
    required int setIndex,
    required bool warmup,
  }) async {
    final session = await _sessionOn(routineId, formatIsoDate(loggedOn));
    if (session == null) {
      return;
    }
    final log =
        await (_db.select(_db.exerciseLogs)..where(
              (row) =>
                  row.sessionId.equals(session.id) &
                  row.exercise.equalsValue(exercise),
            ))
            .getSingleOrNull();
    if (log == null) {
      return;
    }
    await (_db.update(_db.setLogs)..where(
          (row) =>
              row.exerciseLogId.equals(log.id) & row.setIndex.equals(setIndex),
        ))
        .write(
          SetLogsCompanion(
            isWarmup: Value(warmup),
            rpe: warmup ? const Value(null) : const Value.absent(),
            repsMin: warmup ? const Value(null) : const Value.absent(),
            repsMax: warmup ? const Value(null) : const Value.absent(),
          ),
        );
    await _refreshExerciseWeight(log.id);
  }

  /// Makes room for a set at [setIndex] of [exercise] on [loggedOn]: logged
  /// sets from that place on move one down.
  Future<void> openSetSlot({
    required int routineId,
    required DateTime loggedOn,
    required Exercise exercise,
    required int setIndex,
  }) async {
    final session = await _sessionOn(routineId, formatIsoDate(loggedOn));
    if (session == null) {
      return;
    }
    final log =
        await (_db.select(_db.exerciseLogs)..where(
              (row) =>
                  row.sessionId.equals(session.id) &
                  row.exercise.equalsValue(exercise),
            ))
            .getSingleOrNull();
    if (log == null) {
      return;
    }
    // Two steps so the unique (log, index) pairs never collide.
    await _db.customUpdate(
      'UPDATE set_logs SET set_index = -set_index - 1 '
      'WHERE exercise_log_id = ? AND set_index >= ?',
      variables: [Variable.withInt(log.id), Variable.withInt(setIndex)],
      updates: {_db.setLogs},
    );
    await _db.customUpdate(
      'UPDATE set_logs SET set_index = -set_index '
      'WHERE exercise_log_id = ? AND set_index < 0',
      variables: [Variable.withInt(log.id)],
      updates: {_db.setLogs},
    );
  }

  List<LoggedLift?> _assignLogs(
    List<PrescribedExercise> planned,
    List<LoggedLift> logs,
  ) {
    final unused = [...logs];
    final assigned = List<LoggedLift?>.filled(planned.length, null);
    for (var index = 0; index < planned.length; index++) {
      final match = unused.indexWhere(
        (lift) => lift.exercise == planned[index].exercise,
      );
      if (match >= 0) {
        assigned[index] = unused.removeAt(match);
      }
    }
    for (var index = 0; index < planned.length; index++) {
      if (assigned[index] != null) {
        continue;
      }
      final exercise = planned[index];
      final match = unused.indexWhere(
        (lift) =>
            lift.exercise.kind == exercise.exercise.kind &&
            (lift.targetReps == null || lift.targetReps == exercise.planReps),
      );
      if (match >= 0) {
        assigned[index] = unused.removeAt(match);
      }
    }
    // A day moved to another workout: its sets still fill the slots of the
    // same kind, whatever the reps.
    for (var index = 0; index < planned.length; index++) {
      if (assigned[index] != null) {
        continue;
      }
      final match = unused.indexWhere(
        (lift) => lift.exercise.kind == planned[index].exercise.kind,
      );
      if (match >= 0) {
        assigned[index] = unused.removeAt(match);
      }
    }
    return assigned;
  }

  Future<TodayView> _resolveToday(
    RoutineDetails routine,
    DateTime day, {
    bool picks = true,
  }) async {
    if (!routine.isDynamic) {
      final logged = await _loggedToday(routine, day);
      if (logged != null) {
        return logged;
      }
    }
    final swapped = picks ? await _swappedDay(routine, day) : null;
    if (swapped != null) {
      return swapped;
    }
    if (routine.isPattern) {
      return _resolvePattern(routine, day);
    }
    if (routine.isDynamic) {
      return _resolveDynamic(routine, day);
    }
    final plan = routine.scheduleDay(day);
    if (plan == null) {
      return const TodayRest();
    }
    WeekdayRow? weekday;
    for (final row in routine.days) {
      if (row.weekday == plan.weekday) {
        weekday = row;
        break;
      }
    }
    if (weekday == null) {
      return const TodayRest();
    }

    if (routine.anchorMonday != null) {
      if (templateWindow(routine.anchorMonday!, plan) !=
          TemplateWindow.inside) {
        return const TodayNoSession();
      }
      if (weekday.isRest) {
        return const TodayRest();
      }
      if (weekday.workoutId != null) {
        return _workoutToday(
          routine: routine,
          workoutId: weekday.workoutId!,
          day: day,
        );
      }
      final sequence = templateSequenceIndex(routine.anchorMonday!, plan);
      if (sequence == null) {
        return const TodayRest();
      }
      final slot =
          await (_db.select(_db.trainingSlots)..where(
                (row) =>
                    row.routineId.equals(routine.id) &
                    row.sequenceIndex.equals(sequence),
              ))
              .getSingle();
      return _workoutToday(
        routine: routine,
        workoutId: slot.workoutId,
        day: day,
        trainingSlotId: slot.id,
      );
    }

    if (weekday.isRest) {
      return const TodayRest();
    }
    if (weekday.workoutId == null) {
      return const TodayNeedsWorkout();
    }
    return _workoutToday(
      routine: routine,
      workoutId: weekday.workoutId!,
      day: day,
    );
  }

  /// A logged day keeps the workout it was logged with, even after the
  /// schedule moved or the workouts were reordered.
  Future<TodayWorkout?> _loggedToday(
    RoutineDetails routine,
    DateTime day,
  ) async {
    final session = await _sessionOn(routine.id, formatIsoDate(day));
    if (session == null) {
      return null;
    }
    int? slotId = session.trainingSlotId;
    if (slotId != null) {
      final slot = await (_db.select(
        _db.trainingSlots,
      )..where((row) => row.id.equals(slotId!))).getSingleOrNull();
      if (slot == null || slot.workoutId != session.workoutId) {
        slotId = null;
      }
    }
    return _workoutToday(
      routine: routine,
      workoutId: session.workoutId,
      day: day,
      trainingSlotId: slotId,
    );
  }

  Future<TodayView> _resolvePattern(
    RoutineDetails routine,
    DateTime day,
  ) async {
    final plan = routine.scheduleDay(day);
    if (plan == null) {
      return const TodayRest();
    }
    final step = routine.stepOn(plan);
    if (step == null) {
      return const TodayNeedsWorkout();
    }
    if (step.isRest) {
      return const TodayRest();
    }
    if (step.workoutId == null) {
      return const TodayNeedsWorkout();
    }
    return _workoutToday(
      routine: routine,
      workoutId: step.workoutId!,
      day: day,
    );
  }

  Future<TodayView> _resolveDynamic(
    RoutineDetails routine,
    DateTime day,
  ) async {
    if (routine.workouts.isEmpty) {
      return const TodayNeedsWorkout();
    }
    final iso = formatIsoDate(day);
    final session = await _sessionOn(routine.id, iso);
    final int workoutId;
    if (session != null) {
      workoutId = session.workoutId;
    } else {
      final pick =
          await (_db.select(_db.dayPicks)..where(
                (row) => row.routineId.equals(routine.id) & row.day.equals(iso),
              ))
              .getSingleOrNull();
      final picked = pick == null
          ? null
          : routine.workouts.where((workout) => workout.id == pick.workoutId);
      if (picked != null && picked.isNotEmpty) {
        workoutId = pick!.workoutId!;
      } else {
        workoutId = await _suggestedWorkoutId(routine, day);
      }
    }
    return _workoutToday(
      routine: routine,
      workoutId: workoutId,
      day: day,
      choices: routine.workouts,
    );
  }

  Future<int> _suggestedWorkoutId(RoutineDetails routine, DateTime day) async {
    final queue = await _queueBefore(routine, formatIsoDate(day));
    if (queue.isNotEmpty) {
      return queue.first;
    }
    return _rotationAfterLast(routine, day);
  }

  /// What is left of the order set with [setUpcomingOrder] before [dayIso]:
  /// each session logged since then takes its workout off the list.
  Future<List<int>> _queueBefore(RoutineDetails routine, String dayIso) async {
    final rows =
        await (_db.select(_db.upcomingWorkouts)
              ..where((row) => row.routineId.equals(routine.id))
              ..orderBy([(row) => OrderingTerm.asc(row.position)]))
            .get();
    if (rows.isEmpty) {
      return const [];
    }
    final known = {for (final workout in routine.workouts) workout.id};
    final remaining = [
      for (final row in rows)
        if (known.contains(row.workoutId)) row.workoutId,
    ];
    final sessions =
        await (_db.select(_db.sessions)
              ..where(
                (row) =>
                    row.routineId.equals(routine.id) &
                    row.loggedOn.isBiggerOrEqualValue(rows.first.since) &
                    row.loggedOn.isSmallerThanValue(dayIso),
              )
              ..orderBy([
                (row) => OrderingTerm.asc(row.loggedOn),
                (row) => OrderingTerm.asc(row.id),
              ]))
            .get();
    for (final session in sessions) {
      remaining.remove(session.workoutId);
    }
    return remaining;
  }

  /// The first day the upcoming list of a dynamic routine starts on: today,
  /// or tomorrow once today is logged.
  Future<DateTime> _upcomingStart(int routineId, DateTime now) async {
    final today = dateOnly(now);
    return await _isLogged(routineId, formatIsoDate(today))
        ? addCalendarDays(today, 1)
        : today;
  }

  /// The next workouts of a dynamic routine, in the order they come up: the
  /// order the lifter set, then the rotation. [count] defaults to one lap.
  Future<List<WorkoutSummary>> upcomingWorkouts(
    int routineId,
    DateTime now, {
    int? count,
  }) async {
    final routine = await routineDetails(routineId);
    final workouts = routine.workouts;
    if (workouts.isEmpty) {
      return const [];
    }
    final start = await _upcomingStart(routineId, now);
    final ids = [...await _queueBefore(routine, formatIsoDate(start))];
    if (ids.isEmpty) {
      ids.add(await _rotationAfterLast(routine, start));
    }
    final total = count ?? workouts.length;
    while (ids.length < total) {
      final at = workouts.indexWhere((workout) => workout.id == ids.last);
      ids.add(workouts[(at + 1) % workouts.length].id);
    }
    final byId = {for (final workout in workouts) workout.id: workout};
    return [for (final id in ids.take(total)) byId[id]!];
  }

  /// Sets the order of the next workouts of a dynamic routine. Returns the
  /// order it replaced, for [restoreUpcoming].
  Future<List<UpcomingWorkoutRow>> setUpcomingOrder(
    int routineId,
    DateTime now,
    List<int> workoutIds,
  ) async {
    final routine = await routineDetails(routineId);
    if (!routine.isDynamic) {
      throw ArgumentError('Only dynamic routines have a rotation.');
    }
    final known = {for (final workout in routine.workouts) workout.id};
    if (workoutIds.any((id) => !known.contains(id))) {
      throw ArgumentError('That workout is not in this routine.');
    }
    final since = formatIsoDate(await _upcomingStart(routineId, now));
    return _db.transaction(() async {
      final before = await (_db.select(
        _db.upcomingWorkouts,
      )..where((row) => row.routineId.equals(routineId))).get();
      await (_db.delete(
        _db.upcomingWorkouts,
      )..where((row) => row.routineId.equals(routineId))).go();
      for (var index = 0; index < workoutIds.length; index++) {
        await _db
            .into(_db.upcomingWorkouts)
            .insert(
              UpcomingWorkoutsCompanion.insert(
                routineId: routineId,
                position: index,
                workoutId: workoutIds[index],
                since: since,
              ),
            );
      }
      return before;
    });
  }

  /// Skips the next workout of a dynamic routine: the rotation moves on to
  /// the one after it.
  Future<List<UpcomingWorkoutRow>> skipNextWorkout(
    int routineId,
    DateTime now,
  ) async {
    final upcoming = await upcomingWorkouts(routineId, now);
    if (upcoming.length < 2) {
      throw ArgumentError('There is no other workout to do.');
    }
    return setUpcomingOrder(routineId, now, [
      for (final workout in upcoming.skip(1)) workout.id,
    ]);
  }

  /// Drops the order set by hand: the rotation goes on from the last
  /// logged workout.
  Future<List<UpcomingWorkoutRow>> resetRotation(int routineId) {
    return _db.transaction(() async {
      final before = await (_db.select(
        _db.upcomingWorkouts,
      )..where((row) => row.routineId.equals(routineId))).get();
      await (_db.delete(
        _db.upcomingWorkouts,
      )..where((row) => row.routineId.equals(routineId))).go();
      return before;
    });
  }

  /// Puts back an order returned by the methods above.
  Future<void> restoreUpcoming(int routineId, List<UpcomingWorkoutRow> rows) {
    return _db.transaction(() async {
      await (_db.delete(
        _db.upcomingWorkouts,
      )..where((row) => row.routineId.equals(routineId))).go();
      for (final row in rows) {
        await _db.into(_db.upcomingWorkouts).insert(row);
      }
    });
  }

  /// Whether the next workouts follow an order set by hand.
  Future<bool> hasUpcomingOrder(int routineId) async {
    final row =
        await (_db.select(_db.upcomingWorkouts)
              ..where((row) => row.routineId.equals(routineId))
              ..limit(1))
            .getSingleOrNull();
    return row != null;
  }

  Future<int> _rotationAfterLast(RoutineDetails routine, DateTime day) async {
    final rows = await _db
        .customSelect(
          '''
          SELECT workout_id AS workout_id
          FROM sessions
          WHERE routine_id = ? AND logged_on < ?
          ORDER BY logged_on DESC, id DESC
          LIMIT 1
          ''',
          variables: [
            Variable.withInt(routine.id),
            Variable.withString(formatIsoDate(day)),
          ],
        )
        .get();
    if (rows.isEmpty) {
      return routine.workouts.first.id;
    }
    final lastId = rows.first.read<int>('workout_id');
    final index = routine.workouts.indexWhere(
      (workout) => workout.id == lastId,
    );
    if (index < 0) {
      return routine.workouts.first.id;
    }
    return routine.workouts[(index + 1) % routine.workouts.length].id;
  }

  Future<TodayWorkout> _workoutToday({
    required RoutineDetails routine,
    required int workoutId,
    required DateTime day,
    int? trainingSlotId,
    List<WorkoutSummary> choices = const [],
  }) async {
    final workout = await workoutDetails(workoutId);
    final logged = await _sessionOn(routine.id, formatIsoDate(day));
    final setRest = workout.setRestSeconds ?? routine.restSeconds;
    final exerciseRest =
        workout.exerciseRestSeconds ?? routine.exerciseRestSeconds;
    final exercises = <PrescribedExercise>[];
    final itemSteps = {
      for (final item in await _db.select(_db.equipmentItems).get())
        if (item.incrementKg != null) item.id: item.incrementKg!,
    };
    for (final exercise in workout.exercises) {
      final strength = exercise.exercise.kind == ExerciseKind.strength;
      final equipment = exercise.equipmentId;
      final itemStep = itemSteps[equipment];
      final previous = strength
          ? await _previousLog(
              routineId: routine.id,
              exercise: exercise.exercise,
              beforeIso: formatIsoDate(day),
              targetReps: exercise.reps,
              equipmentId: equipment,
            )
          : null;
      final suggested = strength
          ? await _prescription(
              routineId: routine.id,
              exercise: exercise.exercise,
              day: day,
              sets: exercise.sets,
              reps: exercise.reps,
              matchReps: exercise.reps,
              targetWeightKg: exercise.targetWeightKg,
              increment:
                  exercise.increment ??
                  (itemStep == null
                      ? routine.increment
                      : WeightIncrement(
                          unit: IncrementUnit.kilograms,
                          amount: itemStep,
                        )),
              mode: routine.progressionMode,
              volume: VolumeSettings(
                target: routine.volume.target,
                step: exercise.volumeStep ?? routine.volume.step,
                maxReps: exercise.repsMax ?? routine.volume.maxReps,
              ),
              previous: previous,
              previousLoaded: true,
              equipmentId: equipment,
            )
          : null;
      final change = suggested == null
          ? null
          : await _nextChange(
              routineId: routine.id,
              workoutId: workout.id,
              exercise: exercise.exercise,
              day: day,
            );
      final adjusted = change != null && !change.isEmpty;
      final next = adjusted ? change.apply(suggested!) : suggested;
      exercises.add(
        PrescribedExercise(
          exercise: exercise.exercise,
          sets: next?.sets ?? exercise.sets,
          reps: next?.reps ?? exercise.reps,
          repsMax: exercise.repsMax,
          planReps: exercise.reps,
          adjusted: adjusted,
          deloadFromKg: adjusted ? null : suggested?.deloadFromKg,
          groupId: exercise.groupId,
          groupRestSeconds: exercise.groupRestSeconds,
          equipmentId: equipment,
          previousKg: previous?.weightKg,
          previousReps: previous?.totalReps,
          weightKg: next?.weightKg,
          plannedSets: strength && next?.setPlan != null
              ? [
                  for (final set in exercise.plannedSets)
                    if (set.warmup) set,
                  ...next!.setPlan!,
                ]
              : strength
              ? _progressSets(
                  _shiftSets(
                    exercise.plannedSets,
                    exercise.targetWeightKg,
                    next?.weightKg,
                  ),
                  planReps: exercise.reps,
                  reps: next?.reps ?? exercise.reps,
                  sets: next?.sets ?? exercise.sets,
                )
              : const [],
          targetDurationSeconds: exercise.targetDurationSeconds,
          targetSpeedKmh: exercise.targetSpeedKmh,
          restSeconds: exercise.restSeconds ?? setRest,
          exerciseRestSeconds: exerciseRest,
          intervals: exercise.intervals,
        ),
      );
    }
    return TodayWorkout(
      workoutId: workout.id,
      workoutName: workout.name,
      trainingSlotId: trainingSlotId,
      logged: logged != null,
      exercises: exercises,
      choices: choices,
    );
  }

  Future<List<ActivityDay>> activityDays(int routineId, DateTime now) {
    final today = dateOnly(now);
    final thisMonday = addCalendarDays(today, DateTime.monday - today.weekday);
    return _activityRange(
      routineId,
      today,
      addCalendarDays(thisMonday, -11 * 7),
      addCalendarDays(thisMonday, 6),
    );
  }

  /// Whole weeks (Monday to Sunday) that cover the month of [month].
  Future<List<ActivityDay>> activityMonth(
    int routineId,
    DateTime month,
    DateTime now,
  ) {
    final range = monthGridRange(month);
    return _activityRange(routineId, dateOnly(now), range.start, range.end);
  }

  Future<List<ActivityDay>> _activityRange(
    int routineId,
    DateTime today,
    DateTime start,
    DateTime end,
  ) async {
    final rows = await _db
        .customSelect(
          '''
          SELECT s.logged_on AS logged_on, w.name AS workout_name
          FROM sessions s
          INNER JOIN workouts w ON w.id = s.workout_id
          WHERE s.routine_id = ?
            AND s.logged_on >= ?
            AND s.logged_on <= ?
          ''',
          variables: [
            Variable.withInt(routineId),
            Variable.withString(formatIsoDate(start)),
            Variable.withString(formatIsoDate(end)),
          ],
        )
        .get();
    final names = <String, String>{
      for (final row in rows)
        row.read<String>('logged_on'): row.read<String>('workout_name'),
    };
    final schedule = await _patternSchedule(routineId);
    final shifts = await _scheduleShifts(routineId);
    final days = <ActivityDay>[];
    for (
      var date = start;
      !date.isAfter(end);
      date = addCalendarDays(date, 1)
    ) {
      final iso = formatIsoDate(date);
      final mark = inScheduleGap(date, shifts)
          ? (name: null, rest: true, needsWorkout: false)
          : _patternMark(
              schedule.start,
              schedule.steps,
              scheduleDate(date, shifts),
            );
      days.add(
        ActivityDay(
          date: date,
          logged: names.containsKey(iso),
          isToday: date == today,
          workoutName: names[iso],
          // A logged day shows the workout it was logged with.
          planName: names.containsKey(iso) && mark != null
              ? names[iso]
              : mark?.name,
          planRest: !names.containsKey(iso) && (mark?.rest ?? false),
          planNeedsWorkout:
              !names.containsKey(iso) && (mark?.needsWorkout ?? false),
        ),
      );
    }
    return days;
  }

  Future<({DateTime? start, List<PatternDayRow> steps})> _patternSchedule(
    int routineId,
  ) async {
    final routine = await (_db.select(
      _db.routines,
    )..where((row) => row.id.equals(routineId))).getSingleOrNull();
    if (routine == null ||
        RoutineKind.fromStorage(routine.kind) != RoutineKind.customPattern ||
        routine.anchorMonday == null) {
      return (start: null, steps: const <PatternDayRow>[]);
    }
    final rows =
        await (_db.select(_db.routineWeekdays)
              ..where((row) => row.routineId.equals(routineId))
              ..orderBy([(row) => OrderingTerm.asc(row.weekday)]))
            .get();
    if (rows.isEmpty) {
      return (start: null, steps: const <PatternDayRow>[]);
    }
    final workouts = await (_db.select(
      _db.workouts,
    )..where((row) => row.routineId.equals(routineId))).get();
    final names = {for (final workout in workouts) workout.id: workout.name};
    return (
      start: parseIsoDate(routine.anchorMonday!),
      steps: [
        for (final row in rows)
          PatternDayRow(
            position: row.weekday,
            isRest: row.isRest,
            workoutId: row.workoutId,
            workoutName: row.workoutId == null ? null : names[row.workoutId],
          ),
      ],
    );
  }

  ({String? name, bool rest, bool needsWorkout})? _patternMark(
    DateTime? start,
    List<PatternDayRow> steps,
    DateTime date,
  ) {
    if (start == null || steps.isEmpty) {
      return null;
    }
    final step =
        steps[patternIndex(start: start, day: date, length: steps.length)];
    if (step.isRest) {
      return (name: null, rest: true, needsWorkout: false);
    }
    if (step.workoutId == null) {
      return (name: null, rest: false, needsWorkout: true);
    }
    return (
      name: step.workoutName ?? 'Workout',
      rest: false,
      needsWorkout: false,
    );
  }

  Future<int> _insertWorkout({
    required int routineId,
    required String name,
    required int position,
    required List<Exercise> exercises,
    Map<Exercise, double> targetWeightsKg = const {},
  }) async {
    final workoutId = await _db
        .into(_db.workouts)
        .insert(
          WorkoutsCompanion.insert(
            routineId: routineId,
            name: name,
            position: position,
          ),
        );
    for (var index = 0; index < exercises.length; index++) {
      await _db
          .into(_db.workoutExercises)
          .insert(
            WorkoutExercisesCompanion.insert(
              workoutId: workoutId,
              position: index,
              sets: 5,
              reps: 5,
              exercise: exercises[index],
              targetWeightKg: Value(targetWeightsKg[exercises[index]]),
            ),
          );
    }
    return workoutId;
  }

  Future<Session?> _sessionOn(int routineId, String iso) {
    return (_db.select(_db.sessions)..where(
          (row) => row.routineId.equals(routineId) & row.loggedOn.equals(iso),
        ))
        .getSingleOrNull();
  }

  Future<void> _deleteSession(int sessionId) async {
    final logs = await (_db.select(
      _db.exerciseLogs,
    )..where((row) => row.sessionId.equals(sessionId))).get();
    for (final log in logs) {
      await (_db.delete(
        _db.setLogs,
      )..where((row) => row.exerciseLogId.equals(log.id))).go();
    }
    await (_db.delete(
      _db.exerciseLogs,
    )..where((row) => row.sessionId.equals(sessionId))).go();
    await (_db.delete(
      _db.sessions,
    )..where((row) => row.id.equals(sessionId))).go();
  }

  Future<PreviousPerformance?> _previousLog({
    required int routineId,
    required Exercise exercise,
    required String beforeIso,
    int? targetReps,
    int? equipmentId,
  }) async {
    final logs = await _recentLogs(
      routineId: routineId,
      exercise: exercise,
      beforeIso: beforeIso,
      targetReps: targetReps,
      equipmentId: equipmentId,
      limit: 1,
    );
    return logs.isEmpty ? null : logs.first;
  }

  /// Up to [limit] logged sessions of one lift before [beforeIso], newest
  /// first. Sessions with only warm-ups are left out. With [equipmentId],
  /// sessions done with another equipment item are left out too (untagged
  /// ones count).
  Future<List<PreviousPerformance>> _recentLogs({
    required int routineId,
    required Exercise exercise,
    required String beforeIso,
    int? targetReps,
    int? equipmentId,
    required int limit,
  }) async {
    final rows = await _db
        .customSelect(
          '''
          SELECT el.id AS id, el.weight_kg AS weight_kg
          FROM exercise_logs el
          INNER JOIN sessions s ON s.id = el.session_id
          LEFT JOIN set_logs sl ON sl.exercise_log_id = el.id
          WHERE s.routine_id = ?
            AND el.exercise = ?
            AND s.logged_on < ?
            ${targetReps == null ? '' : 'AND (el.target_reps = ? OR el.target_reps IS NULL)'}
            ${equipmentId == null ? '' : 'AND NOT EXISTS (SELECT 1 FROM set_logs other WHERE other.exercise_log_id = el.id AND other.equipment_id IS NOT NULL AND other.equipment_id != ?)'}
          GROUP BY el.id
          HAVING COUNT(sl.id) = 0
            OR SUM(sl.is_warmup = 0 AND sl.is_drop = 0) > 0
          ORDER BY s.logged_on DESC, s.id DESC
          LIMIT ?
          ''',
          variables: [
            Variable.withInt(routineId),
            Variable.withString(exercise.storageKey),
            Variable.withString(beforeIso),
            if (targetReps != null) Variable.withInt(targetReps),
            if (equipmentId != null) Variable.withInt(equipmentId),
            Variable.withInt(limit),
          ],
        )
        .get();
    final logs = <PreviousPerformance>[];
    for (final row in rows) {
      final logId = _asInt(row.data['id']);
      final sets =
          await (_db.select(_db.setLogs)
                ..where(
                  (row) =>
                      row.exerciseLogId.equals(logId) &
                      row.isWarmup.equals(false) &
                      row.isDrop.equals(false),
                )
                ..orderBy([(row) => OrderingTerm.asc(row.setIndex)]))
              .get();
      logs.add(
        PreviousPerformance(
          weightKg: _asDouble(row.data['weight_kg']),
          reps: [for (final set in sets) set.reps],
          rpe: [for (final set in sets) set.rpe],
        ),
      );
    }
    return logs;
  }

  Future<double?> _startWeight(int routineId, Exercise exercise) async {
    final row =
        await (_db.select(_db.exerciseStarts)..where(
              (row) =>
                  row.routineId.equals(routineId) &
                  row.exercise.equalsValue(exercise),
            ))
            .getSingleOrNull();
    return row?.startWeightKg;
  }

  LoggedLift _cleanLift(LoggedLift lift) {
    switch (lift.exercise.kind) {
      case ExerciseKind.strength:
        if ((lift.weightKg < 0 && !lift.exercise.isBodyweight) ||
            lift.weightKg.isNaN ||
            lift.weightKg.isInfinite) {
          throw ArgumentError('Enter a weight for every exercise.');
        }
        for (final reps in lift.reps) {
          if (reps < 0) {
            throw ArgumentError('Enter reps for every set.');
          }
        }
        return LoggedLift(
          exercise: lift.exercise,
          weightKg: roundKg(lift.weightKg),
          reps: List<int>.of(lift.reps),
          setWeights: lift.setWeights,
          setRpe: lift.setRpe,
          warmupCount: lift.warmupCount.clamp(0, lift.reps.length),
          targetReps: lift.targetReps,
        );
      case ExerciseKind.jogging:
        final speed = lift.speedKmh;
        final duration = lift.durationSeconds;
        if (speed == null || speed < 0 || speed.isNaN || speed.isInfinite) {
          throw ArgumentError('Enter a speed.');
        }
        if (duration == null || duration <= 0) {
          throw ArgumentError('Enter a duration.');
        }
        return LoggedLift(
          exercise: lift.exercise,
          weightKg: 0,
          reps: const [0],
          targetReps: lift.targetReps,
          speedKmh: roundKg(speed),
          durationSeconds: duration,
        );
      case ExerciseKind.sprinting:
        if (lift.intervals.isEmpty) {
          throw ArgumentError('Enter a duration for every interval.');
        }
        final intervals = <LoggedInterval>[];
        for (final interval in lift.intervals) {
          if (interval.speedKmh < 0 ||
              interval.speedKmh.isNaN ||
              interval.speedKmh.isInfinite) {
            throw ArgumentError('Enter a speed for every interval.');
          }
          if (interval.durationSeconds <= 0) {
            throw ArgumentError('Enter a duration for every interval.');
          }
          intervals.add(
            LoggedInterval(
              speedKmh: roundKg(interval.speedKmh),
              durationSeconds: interval.durationSeconds,
              unit: interval.unit,
            ),
          );
        }
        return LoggedLift(
          exercise: lift.exercise,
          weightKg: 0,
          reps: List<int>.filled(intervals.length, 0),
          targetReps: lift.targetReps,
          intervals: intervals,
        );
    }
  }

  LoggedLift _liftFrom(
    Exercise exercise,
    double weightKg,
    List<SetLog> sets,
    int? targetReps,
  ) {
    switch (exercise.kind) {
      case ExerciseKind.strength:
        return LoggedLift(
          exercise: sets.isEmpty
              ? exercise
              : exercise.asTimed(sets.any((set) => set.isTimed)),
          weightKg: weightKg,
          reps: [for (final set in sets) set.reps],
          setWeights: [for (final set in sets) set.weightKg],
          setRpe: [for (final set in sets) set.rpe],
          setIndexes: [for (final set in sets) set.setIndex],
          setEquipment: [for (final set in sets) set.equipmentId],
          setRanges: [
            for (final set in sets)
              set.repsMin == null
                  ? null
                  : RepRange.of(set.repsMin!, set.repsMax),
          ],
          warmupCount: sets.where((set) => set.isWarmup).length,
          targetReps: targetReps,
        );
      case ExerciseKind.jogging:
        final set = sets.isEmpty ? null : sets.first;
        return LoggedLift(
          exercise: exercise,
          weightKg: 0,
          reps: const [],
          targetReps: targetReps,
          speedKmh: set?.speedKmh,
          durationSeconds: set?.durationSeconds,
        );
      case ExerciseKind.sprinting:
        return LoggedLift(
          exercise: exercise,
          weightKg: 0,
          reps: const [],
          targetReps: targetReps,
          intervals: [
            for (final set in sets)
              LoggedInterval(
                speedKmh: set.speedKmh ?? 0,
                durationSeconds: set.durationSeconds ?? 0,
                unit: DurationUnit.fromStorage(set.durationUnit),
              ),
          ],
        );
    }
  }

  LogExerciseSeed _seedExercise(
    PrescribedExercise exercise,
    LoggedLift? logged, {
    Exercise? substitute,
    String? origin,
    bool added = false,
  }) {
    final kind = exercise.exercise.kind;
    return LogExerciseSeed(
      exercise: exercise.exercise,
      substitute: substitute,
      origin: origin,
      added: added,
      sets: exercise.sets,
      targetReps: exercise.planReps,
      weightKg: kind == ExerciseKind.strength
          ? (logged?.weightKg ?? exercise.weightKg)
          : null,
      reps: kind == ExerciseKind.strength
          ? _seedReps(logged, exercise.sets, exercise.reps)
          : const [],
      speedKmh: kind == ExerciseKind.jogging
          ? (logged?.speedKmh ?? exercise.targetSpeedKmh)
          : null,
      durationSeconds: kind == ExerciseKind.jogging
          ? (logged?.durationSeconds ?? exercise.targetDurationSeconds)
          : null,
      plan: kind == ExerciseKind.sprinting ? exercise.intervals : const [],
      completed:
          kind == ExerciseKind.sprinting &&
              logged != null &&
              logged.intervals.isNotEmpty
          ? logged.intervals
          : null,
      strengthSets: kind == ExerciseKind.strength
          ? _strengthSets(exercise, logged)
          : const [],
      restSeconds: exercise.restSeconds,
      exerciseRestSeconds: exercise.exerciseRestSeconds,
      groupId: exercise.groupId,
      groupRestSeconds: exercise.groupRestSeconds,
      repsMax: exercise.repsMax,
      previousKg: substitute == null ? exercise.previousKg : null,
      previousReps: substitute == null ? exercise.previousReps : null,
      equipmentId: logged?.equipmentId ?? exercise.equipmentId,
    );
  }

  Future<Map<int, List<PlannedSet>>> _setTargetsByExercise(
    List<int> ids,
  ) async {
    if (ids.isEmpty) {
      return const {};
    }
    final rows =
        await (_db.select(_db.workoutSetTargets)
              ..where((row) => row.workoutExerciseId.isIn(ids))
              ..orderBy([(row) => OrderingTerm.asc(row.setIndex)]))
            .get();
    final grouped = <int, List<PlannedSet>>{};
    for (final row in rows) {
      grouped
          .putIfAbsent(row.workoutExerciseId, () => [])
          .add(
            PlannedSet(
              reps: row.reps,
              repsMax: row.repsMax,
              weightKg: row.weightKg,
              warmup: row.isWarmup,
              drop: row.isDrop,
              dropPercent: row.dropPercent,
            ),
          );
    }
    return grouped;
  }

  Future<Map<int, List<LoggedInterval>>> _intervalsByExercise(
    List<int> ids,
  ) async {
    if (ids.isEmpty) {
      return const {};
    }
    final rows =
        await (_db.select(_db.sprintIntervalTargets)
              ..where((row) => row.workoutExerciseId.isIn(ids))
              ..orderBy([(row) => OrderingTerm.asc(row.intervalIndex)]))
            .get();
    final grouped = <int, List<LoggedInterval>>{};
    for (final row in rows) {
      grouped
          .putIfAbsent(row.workoutExerciseId, () => [])
          .add(
            LoggedInterval(
              speedKmh: row.speedKmh,
              durationSeconds: row.durationSeconds,
              unit: DurationUnit.fromStorage(row.durationUnit),
            ),
          );
    }
    return grouped;
  }

  Future<void> _writeIntervals(
    int exerciseId,
    List<LoggedInterval> intervals,
  ) async {
    for (var index = 0; index < intervals.length; index++) {
      final interval = intervals[index];
      await _db
          .into(_db.sprintIntervalTargets)
          .insert(
            SprintIntervalTargetsCompanion.insert(
              workoutExerciseId: exerciseId,
              intervalIndex: index,
              speedKmh: interval.speedKmh,
              durationSeconds: interval.durationSeconds,
              durationUnit: interval.unit.storageKey,
            ),
          );
    }
  }

  List<StrengthSet> _strengthSets(
    PrescribedExercise exercise,
    LoggedLift? logged,
  ) {
    final placeholder = exercise.weightKg ?? 0;
    var planned = exercise.plannedSets.isEmpty
        ? [
            for (var index = 0; index < exercise.sets; index++)
              PlannedSet(
                reps: exercise.reps,
                repsMax: exercise.repsMax,
                weightKg: placeholder,
              ),
          ]
        : exercise.plannedSets;
    // Logged sets by their place in the session. A set left open while a
    // later one was logged leaves a gap, so positions in the logged lists
    // are not set numbers.
    final slots = <int, int>{
      if (logged != null)
        for (var position = 0; position < logged.reps.length; position++)
          logged.setIndexes?.elementAtOrNull(position) ?? position: position,
    };
    // Warm-ups added during the session (autopilot) sit after the planned
    // warm-ups and before the work sets, as logged.
    final plannedWarmups = planned.where((set) => set.warmup).length;
    final extra = logged == null
        ? 0
        : (logged.warmupCount - plannedWarmups).clamp(0, logged.reps.length);
    if (extra > 0) {
      planned = [
        ...planned.take(plannedWarmups),
        for (var index = 0; index < extra; index++)
          PlannedSet(
            reps: logged!.reps[slots[plannedWarmups + index] ?? 0],
            weightKg: logged.setWeights?.elementAtOrNull(
              slots[plannedWarmups + index] ?? 0,
            ),
            warmup: true,
          ),
        ...planned.skip(plannedWarmups),
      ];
    }
    // Sets logged past the plan (added during the session) still show.
    final last = slots.keys.fold(-1, (top, index) => index > top ? index : top);
    if (last >= planned.length) {
      planned = [
        ...planned,
        for (var index = planned.length; index <= last; index++)
          PlannedSet(
            reps: slots[index] == null
                ? exercise.reps
                : logged!.reps[slots[index]!],
            weightKg: slots[index] == null
                ? placeholder
                : logged!.setWeights?.elementAtOrNull(slots[index]!),
          ),
      ];
    }
    return [
      for (var index = 0; index < planned.length; index++)
        _strengthSet(planned[index], placeholder, logged, slots[index]),
    ];
  }

  /// One set of the log form: the plan, and what was logged at [position]
  /// of [logged], if anything.
  StrengthSet _strengthSet(
    PlannedSet planned,
    double placeholder,
    LoggedLift? logged,
    int? position,
  ) {
    final done = logged != null && position != null;
    return StrengthSet(
      placeholderKg: planned.weightKg ?? placeholder,
      placeholderReps: planned.reps,
      placeholderRepsMax: planned.repsMax,
      warmup: planned.warmup,
      drop: planned.drop,
      loggedKg: done
          ? (logged.setWeights?.elementAtOrNull(position) ?? logged.weightKg)
          : null,
      loggedReps: done ? logged.reps[position] : null,
      loggedRpe: done ? logged.setRpe?.elementAtOrNull(position) : null,
      loggedRange: done ? logged.setRanges?.elementAtOrNull(position) : null,
      loggedEquipmentId: done
          ? logged.setEquipment?.elementAtOrNull(position)
          : null,
    );
  }

  List<int> _seedReps(LoggedLift? logged, int sets, int targetReps) {
    if (logged == null) {
      return List<int>.filled(sets, targetReps);
    }
    return [
      for (var index = 0; index < sets; index++)
        index < logged.reps.length ? logged.reps[index] : targetReps,
    ];
  }

  Future<void> _ensureCustom(Exercise exercise) async {
    if (!exercise.custom) {
      return;
    }
    await _db
        .into(_db.customExercises)
        .insert(
          CustomExercisesCompanion.insert(
            storageKey: exercise.storageKey,
            name: exercise.label,
            muscleGroup: exercise.muscleGroup.name,
            equipment: exercise.equipment.name,
            kind: Value(exercise.kind.name),
          ),
          mode: InsertMode.insertOrIgnore,
        );
    Exercise.register(exercise);
  }
}

String _customKey(String name) {
  final slug = name
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  final base = 'custom_${slug.isEmpty ? 'exercise' : slug}';
  var key = base;
  var suffix = 2;
  while (Exercise.known(key)) {
    key = '${base}_$suffix';
    suffix++;
  }
  return key;
}

String _requireName(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) {
    throw ArgumentError('Enter a name.');
  }
  return trimmed;
}

/// Null when [repsMax] is missing or not above [reps].
int? _cleanRepsMax(int reps, int? repsMax) {
  if (repsMax == null || repsMax <= reps) {
    return null;
  }
  return repsMax;
}

PlannedSet _cleanSet(PlannedSet set, {bool signed = false}) {
  _requireCount(set.reps, 'reps');
  final weight = set.weightKg;
  return PlannedSet(
    reps: set.reps,
    repsMax: _cleanRepsMax(set.reps, set.repsMax),
    weightKg: weight == null ? null : _requireWeight(weight, signed: signed),
    warmup: set.warmup,
    drop: set.drop && !set.warmup,
    dropPercent: set.drop && set.dropPercent != null && set.dropPercent! > 0
        ? set.dropPercent
        : null,
  );
}

/// Today's sets: every weight moves by what progression added to the
/// target, so a pyramid keeps its shape. Warm-ups move too.
List<PlannedSet> _shiftSets(
  List<PlannedSet> sets,
  double? targetKg,
  double? todayKg,
) {
  final shift = targetKg == null || todayKg == null ? 0.0 : todayKg - targetKg;
  final shifted = <PlannedSet>[];
  double? mother;
  for (final set in sets) {
    final percent = set.dropPercent;
    if (set.drop && percent != null && mother != null) {
      // A drop by percent follows its set wherever progression took it.
      shifted.add(set.copyWith(weightKg: () => dropWeight(mother!, percent)));
      continue;
    }
    final next = set.copyWith(
      weightKg: () {
        final base = set.weightKg ?? targetKg ?? todayKg;
        if (base == null) {
          return null;
        }
        final moved = base + shift;
        return roundKg(moved < 0 ? 0 : moved);
      },
    );
    if (!set.warmup) {
      mother = next.weightKg;
    }
    shifted.add(next);
  }
  return shifted;
}

/// Moves the working sets to the reps and set count progression chose.
/// Warm-ups stay as planned. Extra sets copy the last working set.
List<PlannedSet> _progressSets(
  List<PlannedSet> planned, {
  required int planReps,
  required int reps,
  required int sets,
}) {
  // Each working set with the drops that follow it.
  final working = <List<PlannedSet>>[];
  for (final set in planned) {
    if (set.isWork) {
      working.add([set]);
    } else if (set.drop && working.isNotEmpty) {
      working.last.add(set);
    }
  }
  if (working.isEmpty || (reps == planReps && sets == working.length)) {
    return planned;
  }
  final shift = reps - planReps;
  final moved = [
    for (final chain in working)
      [
        chain.first.copyWith(
          reps: (chain.first.reps + shift) < 1 ? 1 : chain.first.reps + shift,
          repsMax: () => chain.first.repsMax,
        ),
        ...chain.skip(1),
      ],
  ];
  while (moved.length < sets) {
    moved.add(moved.last);
  }
  return [
    for (final set in planned)
      if (set.warmup) set,
    for (final chain in moved.take(sets < 1 ? 1 : sets)) ...chain,
  ];
}

void _requireCount(int value, String label) {
  if (value < 1) {
    throw ArgumentError('Enter $label.');
  }
}

({double? weightKg, int? seconds, double? speedKmh}) _targetsFor(
  Exercise exercise, {
  required double? targetWeightKg,
  required int? targetDurationSeconds,
  required double? targetSpeedKmh,
}) {
  switch (exercise.kind) {
    case ExerciseKind.strength:
      return (
        weightKg: exercise.isBodyweight
            ? _requireWeight(targetWeightKg ?? 0, signed: true)
            : _requireWeight(targetWeightKg),
        seconds: null,
        speedKmh: null,
      );
    case ExerciseKind.jogging:
      return (
        weightKg: null,
        seconds: _requireDuration(targetDurationSeconds),
        speedKmh: _requireSpeed(targetSpeedKmh),
      );
    case ExerciseKind.sprinting:
      return (weightKg: null, seconds: null, speedKmh: null);
  }
}

/// Bodyweight lifts are [signed]: a negative weight is assistance.
double _requireWeight(double? weightKg, {bool signed = false}) {
  if (weightKg == null ||
      (weightKg < 0 && !signed) ||
      weightKg.isNaN ||
      weightKg.isInfinite) {
    throw ArgumentError('Enter a weight.');
  }
  return roundKg(weightKg);
}

DeloadSettings _deloadOf(Routine routine) {
  return DeloadSettings(
    enabled: routine.deloadEnabled,
    after: routine.deloadAfter,
    percent: routine.deloadPercent,
  );
}

void _checkDeload(DeloadSettings settings) {
  if (settings.after < 1 || settings.after > 20) {
    throw ArgumentError('Enter how many failed sessions.');
  }
  if (settings.percent.isNaN ||
      settings.percent <= 0 ||
      settings.percent >= 100) {
    throw ArgumentError('Enter a percent.');
  }
}

RpeSettings _rpeOf(Routine routine) {
  return RpeSettings(
    target: routine.rpeTarget,
    adjust: RpeAdjust.fromStorage(routine.rpeAdjust),
    kgPerPoint: routine.rpeKgPerPoint,
    repsPerPoint: routine.rpeRepsPerPoint,
  );
}

/// RPE runs from 1 to 10 in half points. Anything else is rejected.
double? _cleanRpe(double? rpe) {
  if (rpe == null) {
    return null;
  }
  if (rpe.isNaN || rpe < 1 || rpe > 10) {
    throw ArgumentError('Enter an RPE from 1 to 10.');
  }
  return (rpe * 2).round() / 2;
}

VolumeSettings _volumeOf(Routine routine) {
  return VolumeSettings(
    target: VolumeTarget.fromStorage(routine.volumeTarget),
    step: routine.volumeStep,
    maxReps: routine.volumeMaxReps,
  );
}

WeightIncrement _requireIncrement(WeightIncrement increment) {
  if (increment.amount < 0 ||
      increment.amount.isNaN ||
      increment.amount.isInfinite) {
    throw ArgumentError('Enter an amount.');
  }
  return WeightIncrement(
    unit: increment.unit,
    amount: roundKg(increment.amount),
  );
}

WeightIncrement? _incrementOverride(double? amount, String? unit) {
  if (amount == null || unit == null) {
    return null;
  }
  return WeightIncrement(unit: IncrementUnit.fromStorage(unit), amount: amount);
}

int _requireDuration(int? seconds) {
  if (seconds == null || seconds < 1) {
    throw ArgumentError('Enter a duration.');
  }
  return seconds;
}

double _requireSpeed(double? speedKmh) {
  if (speedKmh == null ||
      speedKmh < 0 ||
      speedKmh.isNaN ||
      speedKmh.isInfinite) {
    throw ArgumentError('Enter a speed.');
  }
  return roundKg(speedKmh);
}

List<LoggedInterval> _cleanIntervals(List<LoggedInterval> intervals) {
  if (intervals.isEmpty) {
    throw ArgumentError('Add a warm-up interval.');
  }
  final clean = <LoggedInterval>[];
  for (final interval in intervals) {
    if (interval.speedKmh < 0 ||
        interval.speedKmh.isNaN ||
        interval.speedKmh.isInfinite) {
      throw ArgumentError('Enter a speed for every interval.');
    }
    if (interval.durationSeconds <= 0) {
      throw ArgumentError('Enter a duration for every interval.');
    }
    clean.add(
      LoggedInterval(
        speedKmh: roundKg(interval.speedKmh),
        durationSeconds: interval.durationSeconds,
        unit: interval.unit,
      ),
    );
  }
  return clean;
}

List<ProgressPoint> _optionalPoints(
  List<QueryRow> rows,
  List<DateTime> days,
  String column,
) {
  return [
    for (var index = 0; index < rows.length; index++)
      if (rows[index].data[column] != null)
        ProgressPoint(
          day: days[index],
          value: _asDouble(rows[index].data[column]),
        ),
  ];
}

String _formatProgress(double value, String unit) {
  final shown = unit == 'min' ? value.round().toString() : formatKg(value);
  return '$shown $unit';
}

double _asDouble(Object? value) {
  if (value is double) {
    return value;
  }
  if (value is int) {
    return value.toDouble();
  }
  throw StateError('Expected a weight, got $value.');
}

int _asInt(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is double) {
    return value.round();
  }
  throw StateError('Expected a rep total, got $value.');
}

/// Rows written before postponing: the gap ended on the stored day.
const _legacyShiftKind = 'shift';
const _postponeKind = 'postpone';
const _pullKind = 'pull';
const _skipKind = 'skip';
const _skipTodayKind = 'skip_today';

/// A shift of the whole calendar added by hand.
const _offsetKind = 'offset';

/// [days] rounded up to whole weeks, at least one.
int _wholeWeeks(int days) => days <= 7 ? 7 : (days + 6) ~/ 7 * 7;

String _identity(String text) => text;
