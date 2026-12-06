import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/progression.dart';

void main() {
  final monday = DateTime(2026, 11, 2);
  final nextMonday = DateTime(2026, 11, 9);

  Future<({GymRepository repository, int routineId, int workoutId})>
  setUpRoutine() async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = GymRepository(database);
    final routineId = await repository.createRoutine('Garage');
    await repository.setCurrentRoutine(routineId);
    final workoutId = await repository.createWorkout(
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
    await repository.logSession(
      routineId: routineId,
      loggedOn: monday,
      workoutId: workoutId,
      lifts: [
        const LoggedLift(
          exercise: Exercise.squat,
          weightKg: 60,
          reps: [5, 5, 5, 5, 5],
        ),
      ],
    );
    return (repository: repository, routineId: routineId, workoutId: workoutId);
  }

  Future<PrescribedExercise> squatOn(
    GymRepository repository,
    DateTime day,
  ) async {
    final today = (await repository.loadHome(day)).today as TodayWorkout;
    return today.exercises.single;
  }

  test('new routines progress by linear weight', () async {
    final setup = await setUpRoutine();
    final details = await setup.repository.routineDetails(setup.routineId);
    expect(details.progressionMode, ProgressionMode.linearWeight);
    expect((await squatOn(setup.repository, nextMonday)).weightKg, 62.5);
  });

  test('manual mode repeats the last logged weight', () async {
    final setup = await setUpRoutine();
    await setup.repository.setProgressionMode(
      setup.routineId,
      ProgressionMode.none,
    );
    final details = await setup.repository.routineDetails(setup.routineId);
    expect(details.progressionMode, ProgressionMode.none);
    final squat = await squatOn(setup.repository, nextMonday);
    expect(squat.weightKg, 60);
    expect(squat.sets, 5);
    expect(squat.reps, 5);
  });

  test('the progression mode does not change the calendar', () async {
    final setup = await setUpRoutine();
    final before = await setup.repository.routineDetails(setup.routineId);
    await setup.repository.setProgressionMode(
      setup.routineId,
      ProgressionMode.none,
    );
    final after = await setup.repository.routineDetails(setup.routineId);
    expect(after.kind, before.kind);
    expect(after.days.length, before.days.length);
  });

  test('templates carry the progression mode', () async {
    final setup = await setUpRoutine();
    await setup.repository.setProgressionMode(
      setup.routineId,
      ProgressionMode.none,
    );
    final json = await setup.repository.exportRoutine(setup.routineId);
    final copy = await setup.repository.importRoutine(json);
    final details = await setup.repository.routineDetails(copy);
    expect(details.progressionMode, ProgressionMode.none);
  });
}
