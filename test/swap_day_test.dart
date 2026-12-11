import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/template_file.dart';

void main() {
  Future<GymRepository> open() async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    return GymRepository(database);
  }

  // Thursday 10 December 2026.
  final thursday = DateTime(2026, 12, 10);
  final friday = DateTime(2026, 12, 11);

  Future<({int routine, int push, int pull})> weekly(
    GymRepository repository,
  ) async {
    final id = await repository.createRoutine('Week');
    final push = await repository.createWorkout(
      routineId: id,
      name: 'Push',
      linkWeekday: DateTime.thursday,
    );
    await repository.addExercise(
      workoutId: push,
      exercise: Exercise.benchPress,
      targetWeightKg: 40,
    );
    final pull = await repository.createWorkout(
      routineId: id,
      name: 'Pull',
      linkWeekday: DateTime.monday,
    );
    await repository.addExercise(
      workoutId: pull,
      exercise: Exercise.deadlift,
      targetWeightKg: 60,
    );
    return (routine: id, push: push, pull: pull);
  }

  test('a day swaps to another workout and back to the plan', () async {
    final repository = await open();
    final ids = await weekly(repository);
    var day = await repository.loadDay(ids.routine, thursday);
    expect((day as TodayWorkout).workoutId, ids.push);

    await repository.swapDay(
      routineId: ids.routine,
      day: thursday,
      workoutId: ids.pull,
    );
    day = await repository.loadDay(ids.routine, thursday);
    expect((day as TodayWorkout).workoutId, ids.pull);
    final form = await repository.loadLogForm(thursday, routineId: ids.routine);
    expect(form!.workoutId, ids.pull);
    expect(form.exercises.single.exercise, Exercise.deadlift);

    final plan = await repository.planDays(ids.routine, thursday);
    final shown = plan.firstWhere((entry) => entry.date == thursday);
    expect(shown.workoutName, 'Pull');
    expect(shown.swapped, isTrue);

    final swap = await repository.daySwap(ids.routine, thursday);
    expect(swap.swapped, isTrue);
    expect(swap.workoutId, ids.pull);

    await repository.clearDaySwap(routineId: ids.routine, day: thursday);
    day = await repository.loadDay(ids.routine, thursday);
    expect((day as TodayWorkout).workoutId, ids.push);
  });

  test('a workout day turns into rest, and only that day', () async {
    final repository = await open();
    final ids = await weekly(repository);
    await repository.swapDay(routineId: ids.routine, day: thursday);
    expect(await repository.loadDay(ids.routine, thursday), isA<TodayRest>());
    expect(
      await repository.loadLogForm(thursday, routineId: ids.routine),
      isNull,
    );
    final nextThursday = DateTime(2026, 12, 17);
    expect(
      await repository.loadDay(ids.routine, nextThursday),
      isA<TodayWorkout>(),
    );
    final plan = await repository.planMonth(ids.routine, thursday, thursday);
    final shown = plan.firstWhere((entry) => entry.date == thursday);
    expect(shown.isRest, isTrue);
    expect(shown.canLog, isFalse);

    // A rest day can take a workout too, also in the future.
    await repository.swapDay(
      routineId: ids.routine,
      day: friday,
      workoutId: ids.push,
    );
    final later = await repository.loadDay(ids.routine, friday);
    expect((later as TodayWorkout).workoutId, ids.push);
  });

  test('a logged day refuses rest', () async {
    final repository = await open();
    final ids = await weekly(repository);
    await repository.saveStrengthSet(
      routineId: ids.routine,
      loggedOn: thursday,
      workoutId: ids.push,
      exercise: Exercise.benchPress,
      targetReps: 5,
      setIndex: 0,
      weightKg: 40,
      reps: 5,
    );
    expect((await repository.daySwap(ids.routine, thursday)).logged, isTrue);
    await expectLater(
      repository.swapDay(routineId: ids.routine, day: thursday),
      throwsArgumentError,
    );
    final day = await repository.loadDay(ids.routine, thursday);
    expect((day as TodayWorkout).workoutId, ids.push);
  });

  test('a logged day changes workout and keeps its sets', () async {
    final repository = await open();
    final ids = await weekly(repository);
    await repository.saveStrengthSet(
      routineId: ids.routine,
      loggedOn: thursday,
      workoutId: ids.push,
      exercise: Exercise.benchPress,
      targetReps: 5,
      setIndex: 0,
      weightKg: 40,
      reps: 5,
    );
    await repository.swapDay(
      routineId: ids.routine,
      day: thursday,
      workoutId: ids.pull,
    );
    final day = await repository.loadDay(ids.routine, thursday);
    expect((day as TodayWorkout).workoutId, ids.pull);
    expect(day.logged, isTrue);

    final form = await repository.loadLogForm(
      friday,
      routineId: ids.routine,
      day: thursday,
    );
    expect(form!.workoutId, ids.pull);
    expect(form.updating, isTrue);
    // The bench sets fill the pull slot as a substitute.
    final seed = form.exercises.single;
    expect(seed.substitute, Exercise.benchPress);
    expect(seed.weightKg, 40);

    final plan = await repository.planDays(ids.routine, thursday);
    final shown = plan.firstWhere((entry) => entry.date == thursday);
    expect(shown.workoutName, 'Pull');
    expect(shown.logged, isTrue);
  });

  test('swaps to rest travel with an exported routine', () async {
    final repository = await open();
    final ids = await weekly(repository);
    await repository.swapDay(routineId: ids.routine, day: thursday);
    await repository.swapDay(
      routineId: ids.routine,
      day: friday,
      workoutId: ids.pull,
    );
    final json = await repository.exportRoutine(ids.routine, withLogs: true);
    final file = decodeTemplate(json);
    expect(
      [for (final pick in file.history!.dayPicks) pick.workoutName],
      [null, 'Pull'],
    );
  });
}
