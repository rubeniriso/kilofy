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

  test('linear volume adds reps and keeps the log stream', () async {
    final setup = await setUpRoutine();
    await setup.repository.setProgressionMode(
      setup.routineId,
      ProgressionMode.linearVolume,
    );
    await setup.repository.setVolumeSettings(
      setup.routineId,
      const VolumeSettings(maxReps: 7),
    );
    var squat = await squatOn(setup.repository, nextMonday);
    expect(squat.weightKg, 60);
    expect(squat.reps, 6);
    expect(squat.planReps, 5);

    await setup.repository.logSession(
      routineId: setup.routineId,
      loggedOn: nextMonday,
      workoutId: setup.workoutId,
      lifts: [
        const LoggedLift(
          exercise: Exercise.squat,
          weightKg: 60,
          reps: [6, 6, 6, 6, 6],
          targetReps: 5,
        ),
      ],
    );
    final third = DateTime(2026, 11, 16);
    squat = await squatOn(setup.repository, third);
    expect(squat.reps, 7);

    final form = await setup.repository.loadLogForm(third);
    expect(form!.exercises.single.targetReps, 5);
    expect(form.exercises.single.strengthSets.first.placeholderReps, 7);
  });

  test('an exercise can override the volume step', () async {
    final setup = await setUpRoutine();
    await setup.repository.setProgressionMode(
      setup.routineId,
      ProgressionMode.linearVolume,
    );
    final workout = await setup.repository.workoutDetails(setup.workoutId);
    final id = workout.exercises.single.id;
    await setup.repository.setExerciseVolumeStep(id, 3);
    expect(
      (await setup.repository.workoutDetails(setup.workoutId))
          .exercises
          .single
          .volumeStep,
      3,
    );
    expect((await squatOn(setup.repository, nextMonday)).reps, 8);
    await setup.repository.setExerciseVolumeStep(id, null);
    expect((await squatOn(setup.repository, nextMonday)).reps, 6);
  });

  test('volume moves per-set targets and keeps warm-ups', () async {
    final setup = await setUpRoutine();
    final workout = await setup.repository.workoutDetails(setup.workoutId);
    await setup.repository.setExerciseSets(
      id: workout.exercises.single.id,
      sets: const [
        PlannedSet(reps: 5, weightKg: 20, warmup: true),
        PlannedSet(reps: 5, weightKg: 60),
        PlannedSet(reps: 5, weightKg: 60),
      ],
    );
    await setup.repository.setProgressionMode(
      setup.routineId,
      ProgressionMode.linearVolume,
    );
    await setup.repository.setVolumeSettings(
      setup.routineId,
      const VolumeSettings(target: VolumeTarget.sets),
    );
    final squat = await squatOn(setup.repository, nextMonday);
    // Five sets of five were logged, so one more set is added.
    expect(squat.sets, 6);
    expect(squat.plannedSets.where((set) => set.warmup).length, 1);
    expect(squat.plannedSets.where((set) => !set.warmup).length, 6);
    expect(squat.plannedSets.last.weightKg, 60);
  });

  test('an override replaces the suggestion for the next session', () async {
    final setup = await setUpRoutine();
    expect((await squatOn(setup.repository, nextMonday)).weightKg, 62.5);
    await setup.repository.logSession(
      routineId: setup.routineId,
      loggedOn: nextMonday,
      workoutId: setup.workoutId,
      lifts: [
        const LoggedLift(
          exercise: Exercise.squat,
          weightKg: 70,
          reps: [5, 5, 5, 5, 5],
          targetReps: 5,
        ),
      ],
    );
    final squat = await squatOn(setup.repository, DateTime(2026, 11, 16));
    expect(squat.weightKg, 72.5);
  });

  test('advanced mode is off until the user turns it on', () async {
    final setup = await setUpRoutine();
    expect(await setup.repository.advancedMode(), isFalse);
    await setup.repository.setAdvancedMode(true);
    expect(await setup.repository.advancedMode(), isTrue);
  });

  test('rpe logged per set drives the next suggestion', () async {
    final setup = await setUpRoutine();
    await setup.repository.setProgressionMode(
      setup.routineId,
      ProgressionMode.rpe,
    );
    await setup.repository.setRpeSettings(
      setup.routineId,
      const RpeSettings(target: 8, kgPerPoint: 2.5),
    );
    // No RPE on the first session, so the weight repeats.
    expect((await squatOn(setup.repository, nextMonday)).weightKg, 60);

    for (var index = 0; index < 5; index++) {
      await setup.repository.saveStrengthSet(
        routineId: setup.routineId,
        loggedOn: nextMonday,
        workoutId: setup.workoutId,
        exercise: Exercise.squat,
        targetReps: 5,
        setIndex: index,
        weightKg: 60,
        reps: 5,
        rpe: 6,
      );
    }
    final form = await setup.repository.loadLogForm(nextMonday);
    expect(form!.exercises.single.strengthSets.first.loggedRpe, 6);

    final third = DateTime(2026, 11, 16);
    expect((await squatOn(setup.repository, third)).weightKg, 65);

    expect(
      () => setup.repository.saveStrengthSet(
        routineId: setup.routineId,
        loggedOn: third,
        workoutId: setup.workoutId,
        exercise: Exercise.squat,
        targetReps: 5,
        setIndex: 0,
        weightKg: 65,
        reps: 5,
        rpe: 11,
      ),
      throwsArgumentError,
    );
  });

  test('templates carry the rpe rules', () async {
    final setup = await setUpRoutine();
    await setup.repository.setRpeSettings(
      setup.routineId,
      const RpeSettings(target: 7.5, adjust: RpeAdjust.volume, repsPerPoint: 2),
    );
    final copy = await setup.repository.importRoutine(
      await setup.repository.exportRoutine(setup.routineId),
    );
    final rpe = (await setup.repository.routineDetails(copy)).rpe;
    expect(rpe.target, 7.5);
    expect(rpe.adjust, RpeAdjust.volume);
    expect(rpe.repsPerPoint, 2);
  });
}
