import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/schedule.dart';

void main() {
  Future<GymRepository> open() async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    return GymRepository(database);
  }

  test('week order and week start wrap around Sunday', () {
    expect(weekOrder(DateTime.wednesday, DateTime.wednesday), 0);
    expect(weekOrder(DateTime.tuesday, DateTime.wednesday), 6);
    expect(weekOrder(DateTime.monday, DateTime.monday), 0);
    // Tuesday 8 December 2026 sits in the week that began Wednesday 2nd.
    expect(
      startOfWeek(DateTime(2026, 12, 8), DateTime.wednesday),
      DateTime(2026, 12, 2),
    );
    expect(
      startOfWeek(DateTime(2026, 12, 8), DateTime.monday),
      DateTime(2026, 12, 7),
    );
  });

  test('a weekly routine lists its days from the chosen start', () async {
    final repository = await open();
    final id = await repository.createRoutine('Week');
    expect((await repository.routineDetails(id)).weekStart, DateTime.monday);
    await repository.setWeekStart(id, DateTime.wednesday);
    final details = await repository.routineDetails(id);
    expect(details.weekStart, DateTime.wednesday);
    expect(
      [for (final day in details.days) day.weekday],
      [3, 4, 5, 6, 7, 1, 2],
    );

    final plan = await repository.planDays(id, DateTime(2026, 12, 8));
    expect(plan.first.date, DateTime(2026, 12, 2));
    expect(plan.last.date, DateTime(2026, 12, 8));
    expect(plan.last.isToday, isTrue);
  });

  test('moving days follows the shown order', () async {
    final repository = await open();
    final id = await repository.createRoutine('Week');
    await repository.setWeekStart(id, DateTime.wednesday);
    final sunday = await repository.createWorkout(
      routineId: id,
      name: 'Sunday',
      linkWeekday: DateTime.sunday,
    );
    await repository.addExercise(
      workoutId: sunday,
      exercise: Exercise.squat,
      targetWeightKg: 20,
    );
    // Shown order: Wed Thu Fri Sat Sun Mon Tue. Drag Sunday to the top.
    await repository.moveDay(
      routineId: id,
      from: DateTime.sunday,
      to: DateTime.wednesday,
    );
    final days = {
      for (final day in (await repository.routineDetails(id)).days)
        day.weekday: day,
    };
    expect(days[DateTime.wednesday]!.workoutId, sunday);
    expect(days[DateTime.sunday]!.isRest, isTrue);
    expect(days[DateTime.monday]!.isRest, isTrue);
  });

  test('only weekly routines pick a week start', () async {
    final repository = await open();
    final template = await repository.createFromTemplate(
      name: 'StrongLifts',
      anchorMonday: DateTime(2026, 11, 2),
      startWeightsKg: {
        Exercise.squat: 20,
        Exercise.deadlift: 40,
        Exercise.benchPress: 20,
        Exercise.overheadPress: 20,
        Exercise.barbellRow: 30,
      },
    );
    expect(
      () => repository.setWeekStart(template, DateTime.wednesday),
      throwsArgumentError,
    );
    final weekly = await repository.createRoutine('Week');
    expect(() => repository.setWeekStart(weekly, 8), throwsArgumentError);
  });

  test('export and import keep the week start', () async {
    final repository = await open();
    final id = await repository.createRoutine('Week');
    await repository.setWeekStart(id, DateTime.saturday);
    final json = await repository.exportRoutine(id);
    expect(json, contains('"weekStart": 6'));
    final copy = await repository.importRoutine(json);
    expect(
      (await repository.routineDetails(copy)).weekStart,
      DateTime.saturday,
    );
  });
}
