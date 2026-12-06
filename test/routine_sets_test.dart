import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';

void main() {
  final monday = DateTime(2026, 11, 2);
  final nextMonday = DateTime(2026, 11, 9);

  Future<({GymRepository repository, int routine, int workout, int bench})>
  setUpBench() async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = GymRepository(database);
    final routine = await repository.createRoutine('Push');
    final workout = await repository.createWorkout(
      routineId: routine,
      name: 'Push',
      linkWeekday: DateTime.monday,
    );
    await repository.addExercise(
      workoutId: workout,
      exercise: Exercise.benchPress,
      sets: 3,
      reps: 8,
      repsMax: 12,
      targetWeightKg: 60,
    );
    final bench = (await repository.workoutDetails(workout))
        .exercises
        .single
        .id;
    return (
      repository: repository,
      routine: routine,
      workout: workout,
      bench: bench,
    );
  }

  test('a rep range is stored and a fixed count stays fixed', () async {
    final setup = await setUpBench();
    final details = await setup.repository.workoutDetails(setup.workout);
    final bench = details.exercises.single;
    expect(bench.reps, 8);
    expect(bench.repsMax, 12);
    expect(bench.plannedSets, hasLength(3));
    expect(bench.plannedSets.first.isRange, isTrue);
    expect(repsLabel(8, 12), '8–12');
    expect(repsLabel(5, 5), '5');
    expect(repsLabel(5, null), '5');

    await setup.repository.updateExercise(
      id: bench.id,
      sets: 3,
      reps: 5,
      repsMax: 5,
      saveRepsMax: true,
    );
    final fixed = (await setup.repository.workoutDetails(setup.workout))
        .exercises
        .single;
    expect(fixed.repsMax, isNull);
  });

  test('sets planned one by one keep warm-ups first', () async {
    final setup = await setUpBench();
    await setup.repository.setExerciseSets(
      id: setup.bench,
      sets: const [
        PlannedSet(reps: 8, weightKg: 60),
        PlannedSet(reps: 10, weightKg: 20, warmup: true),
        PlannedSet(reps: 6, repsMax: 8, weightKg: 70),
      ],
    );
    final bench = (await setup.repository.workoutDetails(setup.workout))
        .exercises
        .single;
    expect(bench.sets, 2);
    expect(bench.warmupCount, 1);
    expect(bench.targetWeightKg, 70);
    expect(bench.plannedSets.map((set) => set.warmup), [true, false, false]);
    expect(bench.plannedSets.map((set) => set.weightKg), [20, 60, 70]);

    final today = await setup.repository.loadDay(setup.routine, monday);
    final prescribed = (today as TodayWorkout).exercises.single;
    expect(prescribed.weightKg, 70);
    expect(prescribed.warmupCount, 1);

    final form = await setup.repository.loadLogForm(
      monday,
      routineId: setup.routine,
    );
    final sets = form!.exercises.single.strengthSets;
    expect(sets.map((set) => set.warmup), [true, false, false]);
    expect(sets.map((set) => set.placeholderKg), [20, 60, 70]);
    expect(sets.last.placeholderRepsMax, 8);
  });

  test('a working set is required', () async {
    final setup = await setUpBench();
    expect(
      () => setup.repository.setExerciseSets(
        id: setup.bench,
        sets: const [PlannedSet(reps: 10, weightKg: 20, warmup: true)],
      ),
      throwsArgumentError,
    );
  });

  test('identical working sets fold back into sets × reps', () async {
    final setup = await setUpBench();
    await setup.repository.setExerciseSets(
      id: setup.bench,
      sets: const [
        PlannedSet(reps: 5, weightKg: 80),
        PlannedSet(reps: 5, weightKg: 80),
      ],
    );
    final bench = (await setup.repository.workoutDetails(setup.workout))
        .exercises
        .single;
    expect(bench.hasCustomSets, isFalse);
    expect(bench.sets, 2);
    expect(bench.reps, 5);
    expect(bench.targetWeightKg, 80);
  });

  test('changing sets × reps keeps the warm-ups', () async {
    final setup = await setUpBench();
    await setup.repository.setExerciseSets(
      id: setup.bench,
      sets: const [
        PlannedSet(reps: 10, weightKg: 20, warmup: true),
        PlannedSet(reps: 8, weightKg: 60),
        PlannedSet(reps: 8, weightKg: 65),
      ],
    );
    await setup.repository.updateExercise(id: setup.bench, sets: 4, reps: 6);
    final bench = (await setup.repository.workoutDetails(setup.workout))
        .exercises
        .single;
    expect(bench.plannedSets, hasLength(5));
    expect(bench.plannedSets.first.warmup, isTrue);
    expect(bench.plannedSets.skip(1).every((set) => set.reps == 6), isTrue);
  });

  test('warm-ups do not count for progression', () async {
    final setup = await setUpBench();
    await setup.repository.setExerciseSets(
      id: setup.bench,
      sets: const [
        PlannedSet(reps: 10, weightKg: 20, warmup: true),
        PlannedSet(reps: 5, weightKg: 60),
        PlannedSet(reps: 5, weightKg: 60),
        PlannedSet(reps: 5, weightKg: 60),
        PlannedSet(reps: 5, weightKg: 60),
        PlannedSet(reps: 5, weightKg: 62.5),
      ],
    );
    // 10 warm-up reps + 20 working reps: under 25, so no increase.
    await setup.repository.logSession(
      routineId: setup.routine,
      loggedOn: monday,
      workoutId: setup.workout,
      lifts: const [
        LoggedLift(
          exercise: Exercise.benchPress,
          weightKg: 62.5,
          reps: [10, 5, 5, 5, 5, 0],
          setWeights: [20, 60, 60, 60, 60, 62.5],
          warmupCount: 1,
        ),
      ],
    );
    final next = await setup.repository.loadDay(setup.routine, nextMonday);
    final bench = (next as TodayWorkout).exercises.single;
    expect(bench.weightKg, 62.5);
    expect(bench.previousReps, 20);
  });

  test('progression shifts every planned set by the same step', () async {
    final setup = await setUpBench();
    await setup.repository.setExerciseSets(
      id: setup.bench,
      sets: const [
        PlannedSet(reps: 10, weightKg: 40, warmup: true),
        PlannedSet(reps: 5, weightKg: 55),
        PlannedSet(reps: 5, weightKg: 57.5),
        PlannedSet(reps: 5, weightKg: 60),
        PlannedSet(reps: 5, weightKg: 60),
        PlannedSet(reps: 5, weightKg: 60),
      ],
    );
    await setup.repository.logSession(
      routineId: setup.routine,
      loggedOn: monday,
      workoutId: setup.workout,
      lifts: const [
        LoggedLift(
          exercise: Exercise.benchPress,
          weightKg: 60,
          reps: [10, 5, 5, 5, 5, 5],
          setWeights: [40, 55, 57.5, 60, 60, 60],
          warmupCount: 1,
        ),
      ],
    );
    final next = await setup.repository.loadDay(setup.routine, nextMonday);
    final bench = (next as TodayWorkout).exercises.single;
    expect(bench.weightKg, 62.5);
    expect(bench.plannedSets.map((set) => set.weightKg), [
      42.5,
      57.5,
      60,
      62.5,
      62.5,
      62.5,
    ]);
    final lifts = await setup.repository.sessionLifts(setup.routine, monday);
    expect(lifts.single.warmupCount, 1);
  });

  test('a warm-up logged alone does not move the next weight', () async {
    final setup = await setUpBench();
    await setup.repository.saveStrengthSet(
      routineId: setup.routine,
      loggedOn: monday,
      workoutId: setup.workout,
      exercise: Exercise.benchPress,
      targetReps: 8,
      setIndex: 0,
      weightKg: 20,
      reps: 10,
      warmup: true,
    );
    final next = await setup.repository.loadDay(setup.routine, nextMonday);
    expect((next as TodayWorkout).exercises.single.weightKg, 60);
  });

  test('rests resolve from exercise, workout, then routine', () async {
    final setup = await setUpBench();
    final routine = await setup.repository.routineDetails(setup.routine);
    expect(routine.restSeconds, defaultRestSeconds);
    expect(routine.exerciseRestSeconds, defaultExerciseRestSeconds);

    await setup.repository.setRestSeconds(setup.routine, 100);
    await setup.repository.setExerciseRestSeconds(setup.routine, 200);
    var today =
        await setup.repository.loadDay(setup.routine, monday) as TodayWorkout;
    expect(today.exercises.single.restSeconds, 100);
    expect(today.exercises.single.exerciseRestSeconds, 200);

    await setup.repository.setWorkoutRests(
      setup.workout,
      setRestSeconds: 60,
      exerciseRestSeconds: 150,
    );
    today =
        await setup.repository.loadDay(setup.routine, monday) as TodayWorkout;
    expect(today.exercises.single.restSeconds, 60);
    expect(today.exercises.single.exerciseRestSeconds, 150);

    await setup.repository.updateExercise(
      id: setup.bench,
      sets: 3,
      reps: 8,
      restSeconds: 45,
      saveRest: true,
    );
    today =
        await setup.repository.loadDay(setup.routine, monday) as TodayWorkout;
    expect(today.exercises.single.restSeconds, 45);
    expect(today.exercises.single.exerciseRestSeconds, 150);
  });

  test('planned sets, ranges and rests survive export and import', () async {
    final setup = await setUpBench();
    await setup.repository.setExerciseRestSeconds(setup.routine, 180);
    await setup.repository.setWorkoutRests(
      setup.workout,
      setRestSeconds: 75,
      exerciseRestSeconds: null,
    );
    await setup.repository.setExerciseSets(
      id: setup.bench,
      sets: const [
        PlannedSet(reps: 10, weightKg: 20, warmup: true),
        PlannedSet(reps: 8, repsMax: 12, weightKg: 60),
      ],
    );
    final source = await setup.repository.exportRoutine(setup.routine);
    final copy = await setup.repository.importRoutine(source);
    final routine = await setup.repository.routineDetails(copy);
    expect(routine.exerciseRestSeconds, 180);
    final workout = await setup.repository.workoutDetails(
      routine.workouts.single.id,
    );
    expect(workout.setRestSeconds, 75);
    expect(workout.exerciseRestSeconds, isNull);
    final bench = workout.exercises.single;
    expect(bench.plannedSets, const [
      PlannedSet(reps: 10, weightKg: 20, warmup: true),
      PlannedSet(reps: 8, repsMax: 12, weightKg: 60),
    ]);
  });

  test('removing an exercise or routine drops its planned sets', () async {
    final setup = await setUpBench();
    await setup.repository.setExerciseSets(
      id: setup.bench,
      sets: const [
        PlannedSet(reps: 10, weightKg: 20, warmup: true),
        PlannedSet(reps: 8, weightKg: 60),
      ],
    );
    await setup.repository.deleteRoutine(setup.routine);
    expect(await setup.repository.listRoutines(), isEmpty);
  });
}
