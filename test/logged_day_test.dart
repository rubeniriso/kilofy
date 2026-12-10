import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/routine_kind.dart';

void main() {
  test('a logged pattern day keeps its workout after moving days', () async {
    final repository = GymRepository(_memory());
    final start = DateTime(2026, 11, 2);
    final id = await repository.createRoutine(
      'AB',
      kind: RoutineKind.customPattern,
      patternStart: start,
    );
    final names = ['Workout A', 'Workout B', null];
    final workouts = <String, int>{};
    for (var position = 1; position <= names.length; position++) {
      await repository.addPatternDay(id);
      final name = names[position - 1];
      if (name != null) {
        workouts[name] = await repository.createWorkout(
          routineId: id,
          name: name,
          linkPatternPosition: position,
        );
      }
    }
    await repository.addExercise(
      workoutId: workouts['Workout A']!,
      exercise: Exercise.squat,
      targetWeightKg: 60,
    );
    await repository.addExercise(
      workoutId: workouts['Workout B']!,
      exercise: Exercise.benchPress,
      targetWeightKg: 50,
    );
    await repository.logSession(
      routineId: id,
      loggedOn: start,
      workoutId: workouts['Workout A']!,
      lifts: const [
        LoggedLift(exercise: Exercise.squat, weightKg: 60, reps: [5, 5]),
      ],
    );

    final before = await repository.planMonth(id, start, start);
    final labelA = before.firstWhere((d) => d.date == start).shortLabel;

    // B now comes first, so the plan would put B on the logged day.
    await repository.moveDay(routineId: id, from: 2, to: 1);
    final now = DateTime(2026, 11, 3);

    final day = await repository.loadDay(id, start);
    expect(day, isA<TodayWorkout>());
    day as TodayWorkout;
    expect(day.workoutName, 'Workout A');
    expect(day.logged, isTrue);
    expect(day.exercises.map((e) => e.exercise), [Exercise.squat]);

    final form = await repository.loadLogForm(now, routineId: id, day: start);
    expect(form!.workoutId, workouts['Workout A']);
    expect(form.exercises.map((e) => e.exercise), [Exercise.squat]);

    final month = await repository.activityMonth(id, start, now);
    final cell = month.firstWhere((d) => d.date == start);
    expect(cell.workoutName, 'Workout A');
    expect(cell.planName, 'Workout A');

    final plan = await repository.planMonth(id, start, now);
    final planned = plan.firstWhere((d) => d.date == start);
    expect(planned.workoutName, 'Workout A');
    expect(planned.shortLabel, labelA);
    expect(planned.logged, isTrue);

    // The next, unlogged day follows the new order.
    final next = await repository.loadDay(id, DateTime(2026, 11, 3));
    expect((next as TodayWorkout).workoutName, 'Workout A');
  });

  test('a logged weekly day keeps its workout after moving days', () async {
    final repository = GymRepository(_memory());
    final id = await repository.createRoutine('Week');
    final push = await repository.createWorkout(
      routineId: id,
      name: 'Push',
      linkWeekday: 1,
    );
    await repository.createWorkout(routineId: id, name: 'Pull', linkWeekday: 2);
    await repository.addExercise(
      workoutId: push,
      exercise: Exercise.benchPress,
      targetWeightKg: 50,
    );
    final monday = DateTime(2026, 11, 30);
    await repository.logSession(
      routineId: id,
      loggedOn: monday,
      workoutId: push,
      lifts: const [
        LoggedLift(exercise: Exercise.benchPress, weightKg: 50, reps: [5]),
      ],
    );
    await repository.moveDay(routineId: id, from: 1, to: 2);
    final now = DateTime(2026, 12, 1);

    final day = await repository.loadDay(id, monday);
    expect((day as TodayWorkout).workoutName, 'Push');
    final plan = await repository.planDays(id, now);
    final planned = plan.firstWhere((d) => d.date == monday);
    expect(planned.workoutName, 'Push');
    expect(planned.logged, isTrue);
  });
}

AppDatabase _memory() {
  final database = AppDatabase.memory();
  addTearDown(database.close);
  return database;
}
