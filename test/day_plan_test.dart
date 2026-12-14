import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/day_plan.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';

void main() {
  final day = DateTime(2026, 11, 2);
  late AppDatabase database;
  late GymRepository repository;
  late LogFormData form;

  setUp(() async {
    database = AppDatabase.memory();
    repository = GymRepository(database);
    await repository.createFromTemplate(
      name: 'StrongLifts',
      anchorMonday: day,
      startWeightsKg: {
        Exercise.squat: 60,
        Exercise.deadlift: 80,
        Exercise.benchPress: 40,
        Exercise.overheadPress: 30,
        Exercise.barbellRow: 40,
      },
    );
    form = (await repository.loadLogForm(day))!;
  });

  tearDown(() => database.close());

  Future<void> logSet(Exercise exercise, int index, double kg, int reps) {
    return repository.saveStrengthSet(
      routineId: form.routineId,
      loggedOn: day,
      workoutId: form.workoutId,
      exercise: exercise,
      targetReps: 5,
      setIndex: index,
      weightKg: kg,
      reps: reps,
    );
  }

  List<DayPlanExercise> planFromForm(LogFormData form) => [
    for (final seed in form.exercises)
      DayPlanExercise(
        exercise: seed.current,
        origin: seed.origin,
        groupId: seed.groupId,
        sets: [
          for (final set in seed.strengthSets)
            PlannedSet(
              reps: set.placeholderReps,
              repsMax: set.placeholderRepsMax,
              weightKg: set.placeholderKg,
              warmup: set.warmup,
            ),
        ],
      ),
  ];

  test('a day plan replaces the workout structure for that day only', () async {
    final plan = planFromForm(form);
    final squat = plan.indexWhere((entry) => entry.exercise == Exercise.squat);
    plan[squat] = plan[squat].copyWith(
      exercise: Exercise.frontSquat,
      sets: [
        const PlannedSet(reps: 5, weightKg: 30, warmup: true),
        ...plan[squat].sets.take(3),
      ],
    );
    plan.add(
      DayPlanExercise(
        exercise: Exercise.dumbbellCurl,
        origin: null,
        sets: const [PlannedSet(reps: 12, weightKg: 10)],
      ),
    );
    await repository.saveDayPlan(
      routineId: form.routineId,
      day: day,
      workoutId: form.workoutId,
      plan: plan,
    );

    final today = (await repository.loadLogForm(day))!;
    final front = today.exercises.firstWhere(
      (seed) => seed.current == Exercise.frontSquat,
    );
    expect(front.origin, Exercise.squat.storageKey);
    expect(front.strengthSets, hasLength(4));
    expect(front.strengthSets.first.warmup, isTrue);
    expect(front.strengthSets.first.placeholderKg, 30);
    expect(front.sets, 3);
    final curl = today.exercises.last;
    expect(curl.current, Exercise.dumbbellCurl);
    expect(curl.added, isTrue);
    expect(curl.origin, isNull);
    expect(curl.strengthSets.single.placeholderReps, 12);

    // Another day, or the same day on another workout, keeps the routine.
    final next = (await repository.loadLogForm(DateTime(2026, 11, 4)))!;
    expect(
      next.exercises.any((seed) => seed.current == Exercise.dumbbellCurl),
      isFalse,
    );
    expect(
      await repository.dayPlan(
        form.routineId,
        day,
        workoutId: form.workoutId + 1,
      ),
      isNull,
    );
  });

  test('logged sets past the plan still show', () async {
    for (var index = 0; index < 6; index++) {
      await logSet(Exercise.squat, index, 60, 5);
    }
    final today = (await repository.loadLogForm(day))!;
    final squat = today.exercises.firstWhere(
      (seed) => seed.exercise == Exercise.squat,
    );
    expect(squat.strengthSets, hasLength(6));
    expect(squat.strengthSets.every((set) => set.done), isTrue);
  });

  test('opening a set slot moves later logged sets down', () async {
    await logSet(Exercise.squat, 0, 60, 5);
    await logSet(Exercise.squat, 1, 60, 4);
    await repository.openSetSlot(
      routineId: form.routineId,
      loggedOn: day,
      exercise: Exercise.squat,
      setIndex: 0,
    );
    final lift = (await repository.sessionLifts(
      form.routineId,
      day,
    )).firstWhere((lift) => lift.exercise == Exercise.squat);
    expect(lift.setIndexes, [1, 2]);
    expect(lift.reps, [5, 4]);
  });

  test('undo brings back the logs and plan from before a change', () async {
    await repository.recordDayChange(
      routineId: form.routineId,
      day: day,
      label: 'Logged set',
      exercise: Exercise.squat,
      action: () => logSet(Exercise.squat, 0, 60, 5),
    );
    await repository.recordDayChange(
      routineId: form.routineId,
      day: day,
      label: 'Removed set',
      exercise: Exercise.squat,
      action: () async {
        await repository.deleteStrengthSet(
          routineId: form.routineId,
          loggedOn: day,
          exercise: Exercise.squat,
          setIndex: 0,
        );
        final plan = planFromForm(form);
        plan[0] = plan[0].copyWith(sets: plan[0].sets.skip(1).toList());
        await repository.saveDayPlan(
          routineId: form.routineId,
          day: day,
          workoutId: form.workoutId,
          plan: plan,
        );
      },
    );
    var history = await repository.dayHistory(form.routineId, day);
    expect(
      [for (final change in history) change.label],
      ['Removed set', 'Logged set'],
    );
    var squat = (await repository.loadLogForm(day))!.exercises.first;
    expect(squat.strengthSets, hasLength(4));
    expect(squat.strengthSets.first.done, isFalse);

    final undone = await repository.undoDayChange(
      routineId: form.routineId,
      day: day,
    );
    expect(undone!.label, 'Removed set');
    squat = (await repository.loadLogForm(day))!.exercises.first;
    expect(squat.strengthSets, hasLength(5));
    expect(squat.strengthSets.first.done, isTrue);
    expect(squat.strengthSets.first.loggedReps, 5);

    // Undoing the first change goes back to an empty day.
    history = await repository.dayHistory(form.routineId, day);
    await repository.undoDayChange(
      routineId: form.routineId,
      day: day,
      id: history.last.id,
    );
    expect(await repository.sessionLifts(form.routineId, day), isEmpty);
    expect(await repository.dayHistory(form.routineId, day), isEmpty);
    expect(
      await repository.undoDayChange(routineId: form.routineId, day: day),
      isNull,
    );
  });

  test('a swap saved in the routine starts from the last weight', () async {
    await repository.saveStrengthSet(
      routineId: form.routineId,
      loggedOn: DateTime(2026, 10, 30),
      workoutId: form.workoutId,
      exercise: Exercise.squat,
      targetReps: 5,
      setIndex: 0,
      weightKg: 60,
      reps: 5,
    );
    await expectLater(
      repository.replaceWorkoutExercise(
        workoutId: form.workoutId,
        from: Exercise.benchPress,
        to: Exercise.squat,
      ),
      throwsArgumentError,
    );
    await logSet(Exercise.frontSquat, 0, 45, 5);
    await repository.replaceWorkoutExercise(
      workoutId: form.workoutId,
      from: Exercise.squat,
      to: Exercise.frontSquat,
    );
    final details = await repository.workoutDetails(form.workoutId);
    final front = details.exercises.firstWhere(
      (exercise) => exercise.exercise == Exercise.frontSquat,
    );
    expect(front.targetWeightKg, 45);
    expect(front.sets, 5);
  });
}
