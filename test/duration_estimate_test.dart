import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/duration_estimate.dart';
import 'package:gym_app/domain/exercise.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('DurationHistory', () {
    test('uses the median pace of the same workout', () {
      final history = DurationHistory.from(const [
        PastWorkout(duration: Duration(minutes: 40), sets: 20),
        PastWorkout(duration: Duration(minutes: 60), sets: 20),
        PastWorkout(duration: Duration(minutes: 50), sets: 20),
        PastWorkout(
          duration: Duration(minutes: 90),
          sets: 10,
          sameWorkout: false,
        ),
      ]);
      expect(history.perSet, const Duration(minutes: 2, seconds: 30));
      expect(history.typical, const Duration(minutes: 50));
      expect(history.samples, 3);
      expect(history.expected(16), const Duration(minutes: 40));
    });

    test('falls back to other workouts and skips odd sessions', () {
      final history = DurationHistory.from(const [
        PastWorkout(duration: Duration(minutes: 2), sets: 5),
        PastWorkout(duration: Duration(hours: 9), sets: 5),
        PastWorkout(
          duration: Duration(minutes: 30),
          sets: 10,
          sameWorkout: false,
        ),
      ]);
      expect(history.perSet, const Duration(minutes: 3));
      expect(history.typical, isNull);
      expect(history.samples, 1);
    });

    test('time left blends past and live pace', () {
      const history = DurationHistory(perSet: Duration(minutes: 3));
      // Nothing done yet: past pace only.
      expect(
        history.remaining(total: 10, left: 10, elapsed: Duration.zero),
        const Duration(minutes: 30),
      );
      // Half done at 2 min a set: halfway between 3 and 2 min a set.
      expect(
        history.remaining(
          total: 10,
          left: 5,
          elapsed: const Duration(minutes: 10),
        ),
        const Duration(minutes: 12, seconds: 30),
      );
      expect(
        history.remaining(
          total: 10,
          left: 0,
          elapsed: const Duration(minutes: 30),
        ),
        Duration.zero,
      );
    });

    test('without history waits for two sets', () {
      const history = DurationHistory();
      expect(
        history.remaining(
          total: 6,
          left: 5,
          elapsed: const Duration(minutes: 3),
        ),
        isNull,
      );
      expect(
        history.remaining(
          total: 6,
          left: 4,
          elapsed: const Duration(minutes: 6),
        ),
        const Duration(minutes: 12),
      );
    });
  });

  test('repository reads past times and stores the gym crowd', () async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = GymRepository(database);
    final id = await repository.createRoutine('Week');
    final workout = await repository.createWorkout(
      routineId: id,
      name: 'Legs',
      linkWeekday: DateTime.thursday,
    );
    await repository.addExercise(
      workoutId: workout,
      exercise: Exercise.squat,
      sets: 3,
      targetWeightKg: 60,
    );
    final day = DateTime(2026, 12, 3);
    final start = DateTime(2026, 12, 3, 18);
    for (var set = 0; set < 3; set++) {
      await repository.saveStrengthSet(
        routineId: id,
        loggedOn: day,
        workoutId: workout,
        exercise: Exercise.squat,
        targetReps: 5,
        setIndex: set,
        weightKg: 60,
        reps: 5,
        startedAt: start,
        completedAt: start.add(Duration(minutes: 5 * (set + 1))),
      );
    }
    await repository.finishSession(
      routineId: id,
      loggedOn: day,
      at: start.add(const Duration(minutes: 30)),
    );

    final history = await repository.durationHistory(
      routineId: id,
      workoutId: workout,
      day: DateTime(2026, 12, 10),
    );
    expect(history.perSet, const Duration(minutes: 10));
    expect(history.typical, const Duration(minutes: 30));

    // The session of the day itself doesn't count.
    final same = await repository.durationHistory(
      routineId: id,
      workoutId: workout,
      day: day,
    );
    expect(same.perSet, isNull);

    expect(await repository.gymCrowd(id, day), isNull);
    await repository.setGymCrowd(
      routineId: id,
      day: day,
      crowd: GymCrowd.packed,
    );
    expect(await repository.gymCrowd(id, day), GymCrowd.packed);
  });
}
