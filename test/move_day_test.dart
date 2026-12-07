import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/routine_kind.dart';

void main() {
  test(
    'moving Monday under Wednesday shifts Tuesday and Wednesday up',
    () async {
      final repository = await _open();
      final id = await repository.createRoutine('Week');
      final names = ['Push', 'Pull', 'Legs', null, 'Upper', null, null];
      for (var weekday = 1; weekday <= 7; weekday++) {
        final name = names[weekday - 1];
        if (name == null) {
          await repository.setWeekday(
            routineId: id,
            weekday: weekday,
            isRest: true,
          );
        } else {
          await repository.createWorkout(
            routineId: id,
            name: name,
            linkWeekday: weekday,
          );
        }
      }

      await repository.moveDay(routineId: id, from: 1, to: 3);
      expect(await _week(repository, id), [
        'Pull', 'Legs', 'Push', 'Rest', 'Upper', 'Rest', 'Rest', //
      ]);

      // Back up again: Wednesday to Monday restores the order.
      await repository.moveDay(routineId: id, from: 3, to: 1);
      expect(await _week(repository, id), [
        'Push', 'Pull', 'Legs', 'Rest', 'Upper', 'Rest', 'Rest', //
      ]);

      // First to last and a no-op move.
      await repository.moveDay(routineId: id, from: 1, to: 7);
      await repository.moveDay(routineId: id, from: 4, to: 4);
      expect(await _week(repository, id), [
        'Pull', 'Legs', 'Rest', 'Upper', 'Rest', 'Rest', 'Push', //
      ]);
    },
  );

  test('pattern days move with the same shift', () async {
    final repository = await _open();
    final id = await repository.createRoutine(
      'PPL',
      kind: RoutineKind.customPattern,
      patternStart: DateTime(2026, 11, 2),
    );
    final names = ['Push', 'Pull', 'Legs', null, null];
    for (var position = 1; position <= names.length; position++) {
      await repository.addPatternDay(id);
      final name = names[position - 1];
      if (name != null) {
        await repository.createWorkout(
          routineId: id,
          name: name,
          linkPatternPosition: position,
        );
      }
    }

    await repository.moveDay(routineId: id, from: 4, to: 2);
    expect(await _pattern(repository, id), [
      'Push', 'Rest', 'Pull', 'Legs', 'Rest', //
    ]);
    await repository.moveDay(routineId: id, from: 1, to: 5);
    expect(await _pattern(repository, id), [
      'Rest', 'Pull', 'Legs', 'Rest', 'Push', //
    ]);
    expect(
      () => repository.moveDay(routineId: id, from: 1, to: 6),
      throwsArgumentError,
    );
  });

  test('12-week plan days cannot be moved', () async {
    final repository = await _open();
    final id = await repository.createRoutine(
      'Template',
      anchorMonday: DateTime(2026, 11, 2),
    );
    expect(
      () => repository.moveDay(routineId: id, from: 1, to: 3),
      throwsArgumentError,
    );
  });
}

Future<List<String>> _week(GymRepository repository, int id) async {
  final details = await repository.routineDetails(id);
  return [
    for (final day in details.days)
      day.isRest ? 'Rest' : day.workoutName ?? '?',
  ];
}

Future<List<String>> _pattern(GymRepository repository, int id) async {
  final details = await repository.routineDetails(id);
  return [
    for (final day in details.pattern)
      day.isRest ? 'Rest' : day.workoutName ?? '?',
  ];
}

Future<GymRepository> _open() async {
  final database = AppDatabase.memory();
  addTearDown(database.close);
  return GymRepository(database);
}
