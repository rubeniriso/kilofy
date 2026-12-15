import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/data/home_queries.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/session_score.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final monday = DateTime(2026, 12, 7);
  final thursday = DateTime(2026, 12, 10);

  Future<(GymRepository, int, int)> setUp() async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = GymRepository(database);
    final routine = await repository.createRoutine('Week');
    final workout = await repository.createWorkout(
      routineId: routine,
      name: 'A',
      linkWeekday: DateTime.monday,
    );
    await repository.addExercise(
      workoutId: workout,
      exercise: Exercise.squat,
      sets: 3,
      targetWeightKg: 60,
    );
    await repository.addExercise(
      workoutId: workout,
      exercise: Exercise.benchPress,
      sets: 2,
      reps: 6,
      repsMax: 8,
      targetWeightKg: 40,
    );
    return (repository, routine, workout);
  }

  test('scores a session against its plan', () async {
    final (repository, routine, workout) = await setUp();
    expect(await repository.sessionScore(routine, monday, monday), isNull);
    await repository.logSession(
      routineId: routine,
      loggedOn: monday,
      workoutId: workout,
      lifts: const [
        LoggedLift(exercise: Exercise.squat, weightKg: 60, reps: [5, 5, 4]),
        LoggedLift(exercise: Exercise.benchPress, weightKg: 40, reps: [8]),
      ],
    );
    final scored = (await repository.sessionScore(routine, monday, thursday))!;
    final score = scored.score;
    expect(scored.workoutName, 'A');
    expect(score.exercises, hasLength(2));
    // Squat 5+5+4 of 15, bench 8 of 16 (top of 6–8, one set not done).
    expect(score.reps, 22);
    expect(score.targetReps, 31);
    expect(score.volumeKg, 14 * 60 + 8 * 40);
    expect(score.targetVolumeKg, 15 * 60 + 16 * 40);
    expect(score.plannedSets, 5);
    expect(score.doneSets, 4);
    expect(score.onTarget, 3);
    final squat = score.exercises.first;
    expect(squat.sets.last.missingReps, -1);
    expect(squat.allOnTarget, isFalse);
    expect(score.exercises.last.sets.first.isRange, isTrue);
    expect(score.soFar.plannedSets, 4);
  });

  test('last session day and the week', () async {
    final (repository, routine, workout) = await setUp();
    expect(await repository.lastSessionDay(routine, thursday), isNull);
    await repository.logSession(
      routineId: routine,
      loggedOn: monday,
      workoutId: workout,
      lifts: const [
        LoggedLift(exercise: Exercise.squat, weightKg: 60, reps: [5, 5, 5]),
      ],
    );
    expect(await repository.lastSessionDay(routine, thursday), monday);
    expect(await repository.lastSessionDay(routine, monday), isNull);

    final week = await repository.weekSummary(routine, thursday);
    expect(week.days, hasLength(7));
    expect(week.days.first.date, monday);
    expect(week.days.first.logged, isTrue);
    expect(week.days.first.volumeKg, 900);
    expect(week.days[3].isToday, isTrue);
    expect(week.done, 1);
    expect(week.planned, 1);
    expect(week.volumeChange, isNull);
    expect(week.reps, 15);
    expect(week.targetReps, 31);

    final next = await repository.weekSummary(routine, DateTime(2026, 12, 15));
    expect(next.done, 0);
    expect(next.previousVolumeKg, 900);
  });

  test('estimates minutes from sets and rests', () {
    const squat = PrescribedExercise(
      exercise: Exercise.squat,
      sets: 3,
      reps: 5,
      weightKg: 60,
      restSeconds: 120,
      exerciseRestSeconds: 180,
    );
    // 3 × 45 s + 2 × 120 s, twice, and 180 s between them.
    expect(estimateMinutes(const [squat, squat]), 16);
  });
}
