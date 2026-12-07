import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/progression.dart';

void main() {
  final week1 = DateTime(2026, 11, 2);
  final week2 = DateTime(2026, 11, 9);
  final week3 = DateTime(2026, 11, 16);
  final week4 = DateTime(2026, 11, 23);

  late GymRepository repository;
  late int routineId;
  late int workoutId;

  setUp(() async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    repository = GymRepository(database);
    routineId = await repository.createRoutine('Garage');
    await repository.setCurrentRoutine(routineId);
    workoutId = await repository.createWorkout(
      routineId: routineId,
      name: 'Full body',
      linkWeekday: DateTime.monday,
    );
    await repository.addExercise(
      workoutId: workoutId,
      exercise: Exercise.squat,
      sets: 5,
      reps: 5,
      targetWeightKg: 60,
    );
  });

  Future<void> log(DateTime day, double kg) {
    return repository.logSession(
      routineId: routineId,
      loggedOn: day,
      workoutId: workoutId,
      lifts: [
        LoggedLift(
          exercise: Exercise.squat,
          weightKg: kg,
          reps: const [5, 5, 5, 5, 5],
          targetReps: 5,
        ),
      ],
    );
  }

  Future<PrescribedExercise> squat(DateTime day) async {
    final today = (await repository.loadHome(day)).today as TodayWorkout;
    return today.exercises.single;
  }

  test('a change after logging moves the next session only', () async {
    await log(week1, 60);
    await repository.addNextAdjustment(
      routineId: routineId,
      workoutId: workoutId,
      exercise: Exercise.squat,
      afterDay: week1,
      change: const NextChange(deltaKg: 2.5, deltaSets: -2, deltaReps: 1),
    );
    final next = await squat(week2);
    expect(next.weightKg, 65);
    expect(next.sets, 3);
    expect(next.reps, 6);
    expect(next.adjusted, isTrue);
    // Logging today does not consume it yet: the session shows it again.
    await log(week2, 65);
    expect((await squat(week2)).adjusted, isTrue);

    final after = await squat(week3);
    expect(after.adjusted, isFalse);
    expect(after.weightKg, 67.5);
    expect(after.sets, 5);

    final details = await repository.workoutDetails(workoutId);
    expect(details.exercises.single.sets, 5);
    expect(details.exercises.single.reps, 5);
  });

  test('a change can cover several sessions and be undone', () async {
    await log(week1, 60);
    final id = await repository.addNextAdjustment(
      routineId: routineId,
      workoutId: workoutId,
      exercise: Exercise.squat,
      afterDay: week1,
      change: const NextChange(deltaSets: 1),
      instances: 2,
    );
    expect((await squat(week2)).sets, 6);
    var list = await repository.nextAdjustments(routineId, now: week1);
    expect(list.single.remaining, 2);

    await log(week2, 62.5);
    expect((await squat(week3)).sets, 6);
    list = await repository.nextAdjustments(routineId, now: week2);
    expect(list.single.remaining, 1);

    await repository.deleteNextAdjustment(id);
    expect((await squat(week3)).sets, 5);
    expect(await repository.nextAdjustments(routineId, now: week2), isEmpty);

    await log(week3, 65);
    expect((await squat(week4)).sets, 5);
  });

  test('an empty change is rejected', () async {
    expect(
      () => repository.addNextAdjustment(
        routineId: routineId,
        workoutId: workoutId,
        exercise: Exercise.squat,
        afterDay: week1,
        change: const NextChange(),
      ),
      throwsArgumentError,
    );
  });

  test('deleting the routine removes its changes', () async {
    await repository.addNextAdjustment(
      routineId: routineId,
      workoutId: workoutId,
      exercise: Exercise.squat,
      afterDay: week1,
      change: const NextChange(deltaKg: 5),
    );
    await repository.deleteRoutine(routineId);
  });
}
