import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/data/stats_queries.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/records.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final monday = DateTime(2026, 12, 7);
  final thursday = DateTime(2026, 12, 10);

  Future<GymRepository> open() async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    return GymRepository(database);
  }

  Future<({int routine, int workout})> routine(
    GymRepository repository,
    String name,
  ) async {
    final id = await repository.createRoutine(name);
    final workout = await repository.createWorkout(
      routineId: id,
      name: 'A',
      linkWeekday: DateTime.monday,
    );
    await repository.addExercise(
      workoutId: workout,
      exercise: Exercise.squat,
      targetWeightKg: 60,
    );
    return (routine: id, workout: workout);
  }

  test('schema 17 databases get session and set times', () async {
    final directory = Directory.systemTemp.createTempSync('migrate');
    addTearDown(() => directory.deleteSync(recursive: true));
    final file = File('${directory.path}/gym.sqlite');
    final first = AppDatabase(NativeDatabase(file));
    await GymRepository(first).createRoutine('Old');
    await first.customStatement('ALTER TABLE sessions DROP COLUMN started_at');
    await first.customStatement('ALTER TABLE sessions DROP COLUMN finished_at');
    await first.customStatement(
      'ALTER TABLE set_logs DROP COLUMN completed_at',
    );
    for (final column in ['reps_min', 'reps_max']) {
      await first.customStatement('ALTER TABLE set_logs DROP COLUMN $column');
    }
    await first.customStatement(
      'ALTER TABLE workout_exercises DROP COLUMN note',
    );
    await first.customStatement('DROP TABLE session_notes');
    await first.customStatement('DROP TABLE body_weights');
    for (final column in ['group_id', 'group_rest_seconds']) {
      await first.customStatement(
        'ALTER TABLE workout_exercises DROP COLUMN $column',
      );
    }
    for (final column in ['deload_enabled', 'deload_after', 'deload_percent']) {
      await first.customStatement('ALTER TABLE routines DROP COLUMN $column');
    }
    for (final column in ['bar_kg', 'plates_kg']) {
      await first.customStatement(
        'ALTER TABLE app_settings DROP COLUMN $column',
      );
    }
    await first.customStatement('PRAGMA user_version = 17');
    await first.close();

    final second = AppDatabase(NativeDatabase(file));
    addTearDown(second.close);
    final columns = await second
        .customSelect('PRAGMA table_info(sessions)')
        .get();
    expect(
      columns.map((row) => row.read<String>('name')),
      containsAll(['started_at', 'finished_at']),
    );
    expect(await GymRepository(second).listRoutines(), hasLength(1));
    final notes = await second
        .customSelect('PRAGMA table_info(session_notes)')
        .get();
    expect(notes, isNotEmpty);
  });

  test('sets keep their time and the session its start and end', () async {
    final repository = await open();
    final ids = await routine(repository, 'Week');
    final start = DateTime(2026, 12, 7, 18, 2);
    for (var i = 0; i < 3; i++) {
      await repository.saveStrengthSet(
        routineId: ids.routine,
        loggedOn: monday,
        workoutId: ids.workout,
        exercise: Exercise.squat,
        targetReps: 5,
        setIndex: i,
        weightKg: 60,
        reps: 5,
        startedAt: start,
        completedAt: start.add(Duration(minutes: 3 + 2 * i)),
      );
    }
    // Editing a set keeps its first time.
    await repository.saveStrengthSet(
      routineId: ids.routine,
      loggedOn: monday,
      workoutId: ids.workout,
      exercise: Exercise.squat,
      targetReps: 5,
      setIndex: 0,
      weightKg: 60,
      reps: 4,
      completedAt: start.add(const Duration(hours: 1)),
    );
    await repository.finishSession(
      routineId: ids.routine,
      loggedOn: monday,
      at: start.add(const Duration(minutes: 40)),
    );
    final summary = (await repository.sessionSummary(ids.routine, monday))!;
    expect(summary.timing.duration, const Duration(minutes: 40));
    expect(summary.timing.averageRest, const Duration(minutes: 2));
    expect(summary.workSets, 3);
    expect(summary.volumeKg, 60 * 14);
  });

  test('summary compares with the last session of the workout', () async {
    final repository = await open();
    final ids = await routine(repository, 'Week');
    await repository.logSession(
      routineId: ids.routine,
      loggedOn: monday,
      workoutId: ids.workout,
      lifts: const [
        LoggedLift(exercise: Exercise.squat, weightKg: 60, reps: [5, 5, 5]),
      ],
    );
    await repository.logSession(
      routineId: ids.routine,
      loggedOn: thursday,
      workoutId: ids.workout,
      lifts: const [
        LoggedLift(
          exercise: Exercise.squat,
          weightKg: 62.5,
          reps: [5, 5, 5, 5],
          warmupCount: 1,
        ),
      ],
    );
    final summary = (await repository.sessionSummary(ids.routine, thursday))!;
    expect(summary.timing.duration, isNull);
    expect(summary.workSets, 3);
    expect(summary.warmups, 1);
    expect(summary.comparisons.single.deltaKg, 2.5);
    expect(summary.records.single.broken.kind, RecordKind.heaviest);
    expect(summary.volumeChange, closeTo(4.17, 0.01));
  });

  test('records across routines and weekly sets per group', () async {
    final repository = await open();
    final first = await routine(repository, 'One');
    final second = await routine(repository, 'Two');
    final custom = await repository.createExercise(
      name: 'Hack squat',
      muscleGroup: MuscleGroup.legs,
      equipment: Equipment.cable,
      kind: ExerciseKind.strength,
    );
    await repository.addExercise(
      workoutId: second.workout,
      exercise: custom,
      targetWeightKg: 80,
    );
    await repository.addExercise(
      workoutId: second.workout,
      exercise: Exercise.benchPress,
      targetWeightKg: 40,
    );
    await repository.logSession(
      routineId: first.routine,
      loggedOn: monday,
      workoutId: first.workout,
      lifts: const [
        LoggedLift(
          exercise: Exercise.squat,
          weightKg: 100,
          reps: [5, 5, 5],
          warmupCount: 1,
        ),
      ],
    );
    await repository.logSession(
      routineId: second.routine,
      loggedOn: thursday,
      workoutId: second.workout,
      lifts: [
        const LoggedLift(exercise: Exercise.squat, weightKg: 100, reps: [5]),
        LoggedLift(exercise: custom, weightKg: 80, reps: const [10, 10]),
        const LoggedLift(
          exercise: Exercise.benchPress,
          weightKg: 40,
          reps: [8],
        ),
      ],
    );

    // Same weight as the other routine: no record.
    final records = await repository.sessionRecords(second.routine, thursday);
    expect(records[Exercise.squat], isEmpty);

    final week = await repository.weekVolume(monday);
    expect(week.setsByGroup[MuscleGroup.legs], 2 + 1 + 2);
    expect(week.setsByGroup[MuscleGroup.chest], 1);
    expect(week.sessions, 2);

    final cards = await repository.allRecords();
    expect(cards.map((c) => c.exercise), containsAll([Exercise.squat, custom]));
    final squat = cards.firstWhere((c) => c.exercise == Exercise.squat);
    expect(squat.records.heaviest, 100);
    expect(squat.records.sessions, 2);

    final tonnage = await repository.weeklyTonnage(monday, weeks: 2);
    expect(tonnage.last.kg, week.tonnageKg);
    expect(tonnage.first.kg, 0);
  });
}
