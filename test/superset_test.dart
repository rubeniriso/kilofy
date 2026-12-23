import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/autopilot/autopilot_controller.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/supersets.dart';
import 'package:gym_app/domain/template_file.dart';

import 'train_helpers.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final monday = DateTime(2026, 12, 7);

  group('order of sets', () {
    String order(List<int?> groups, List<int> sets) => interleavedSets(
      groups,
      sets,
    ).map((slot) => '${slot.exercise}.${slot.set}').join(' ');

    test('a superset alternates A1, A2, A1, A2…', () {
      expect(
        order([null, 1, 1, null], [2, 3, 3, 1]),
        '0.0 0.1 1.0 2.0 1.1 2.1 1.2 2.2 3.0',
      );
    });

    test('different set counts keep going with the ones left', () {
      expect(order([1, 1, 1], [3, 2, 1]), '0.0 1.0 2.0 0.1 1.1 0.2');
      final slots = interleavedSets([1, 1], [3, 2]);
      expect(
        [for (final slot in slots) slot.endsRound],
        [false, true, false, true, true],
      );
      expect(slots.last.round, 3);
      expect(slots.last.rounds, 3);
    });

    test('groups get letters in order', () {
      expect(groupLetters([null, 7, 7, 3, 3]), {7: 'A', 3: 'B'});
    });
  });

  Future<GymRepository> open() async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    return GymRepository(database);
  }

  Future<({int routine, int workout})> seed(GymRepository repository) async {
    final id = await repository.createRoutine('Upper');
    final workout = await repository.createWorkout(
      routineId: id,
      name: 'Torso',
      linkWeekday: DateTime.monday,
    );
    for (final (exercise, sets) in [
      (Exercise.squat, 2),
      (Exercise.benchPress, 3),
      (Exercise.dumbbellRow, 3),
      (Exercise.overheadPress, 2),
    ]) {
      await repository.addExercise(
        workoutId: workout,
        exercise: exercise,
        sets: sets,
        reps: 8,
        targetWeightKg: 40,
      );
    }
    await repository.setCurrentRoutine(id);
    return (routine: id, workout: workout);
  }

  Future<List<String>> names(GymRepository repository, int workout) async {
    final details = await repository.workoutDetails(workout);
    return [
      for (final exercise in details.exercises)
        '${exercise.exercise.storageKey}${exercise.groupId == null ? '' : '*'}',
    ];
  }

  test('group, circuit, ungroup, move and remove', () async {
    final repository = await open();
    final ids = await seed(repository);
    var details = await repository.workoutDetails(ids.workout);
    final row = details.exercises[2].id;
    await repository.groupWithPrevious(row);
    expect(await names(repository, ids.workout), [
      'squat',
      'bench_press*',
      'dumbbell_row*',
      'overhead_press',
    ]);
    // A third one makes a circuit.
    await repository.groupWithPrevious(details.exercises[3].id);
    details = await repository.workoutDetails(ids.workout);
    expect(details.exercises.skip(1).map((e) => e.groupId).toSet().length, 1);
    await repository.setGroupRest(row, 75);
    details = await repository.workoutDetails(ids.workout);
    expect(details.exercises[3].groupRestSeconds, 75);

    // Out of the middle: it goes after the group.
    await repository.ungroupExercise(row);
    expect(await names(repository, ids.workout), [
      'squat',
      'bench_press*',
      'overhead_press*',
      'dumbbell_row',
    ]);

    // The group moves whole.
    await repository.moveExercise(details.exercises[1].id, -1);
    expect(await names(repository, ids.workout), [
      'bench_press*',
      'overhead_press*',
      'squat',
      'dumbbell_row',
    ]);
    await repository.moveExercise(details.exercises[0].id, 1);
    expect(await names(repository, ids.workout), [
      'bench_press*',
      'overhead_press*',
      'dumbbell_row',
      'squat',
    ]);

    // A group left with one member is no group.
    await repository.removeExercise(details.exercises[3].id);
    expect(await names(repository, ids.workout), [
      'bench_press',
      'dumbbell_row',
      'squat',
    ]);
  });

  test('groups are exported and imported', () async {
    final repository = await open();
    final ids = await seed(repository);
    final details = await repository.workoutDetails(ids.workout);
    await repository.groupWithPrevious(details.exercises[2].id);
    await repository.setGroupRest(details.exercises[2].id, 60);
    final json = await repository.exportRoutine(ids.routine);
    final file = decodeTemplate(json);
    expect(file.workouts.single.exercises[1].groupId, isNotNull);
    final copy = await repository.importRoutine(json);
    final imported = await repository.routineDetails(copy);
    final workout = await repository.workoutDetails(
      imported.workouts.single.id,
    );
    expect(
      [for (final e in workout.exercises) e.groupId != null],
      [false, true, true, false],
    );
    expect(workout.exercises[1].groupRestSeconds, 60);
  });

  test('Train alternates a superset and rests only after a round', () async {
    final repository = await open();
    final ids = await seed(repository);
    final details = await repository.workoutDetails(ids.workout);
    await repository.groupWithPrevious(details.exercises[2].id);
    await repository.setGroupRest(details.exercises[2].id, 90);
    await repository.setWorkoutRests(
      ids.workout,
      setRestSeconds: 120,
      exerciseRestSeconds: 180,
    );
    final form = await repository.loadLogForm(monday);
    final steps = AutopilotSession.stepsFor(form!);
    expect(
      [
        for (final step in steps)
          '${step.groupTag ?? step.exercise.storageKey}:${step.restSeconds}',
      ],
      [
        'squat:120',
        'squat:180',
        'A1:0',
        'A2:90',
        'A1:0',
        'A2:90',
        'A1:0',
        'A2:180',
        'overhead_press:120',
        'overhead_press:180',
      ],
    );
    expect(steps[4].group!.round, 2);
    expect(steps[4].group!.rounds, 3);
  });

  void usePhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  testWidgets('the editor groups, ungroups and moves a superset', (
    tester,
  ) async {
    usePhone(tester);
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = GymRepository(database);
    final ids = await seed(repository);
    await tester.pumpWidget(GymApp(database: database, clock: () => monday));
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .go('/routines/${ids.routine}/workouts/${ids.workout}');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('exercise-menu-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('exercise-group-2')));
    await tester.pumpAndSettle();
    expect(find.text('Superset A · 3 rounds'), findsOneWidget);
    expect(find.text('A1'), findsOneWidget);
    expect(find.text('A2'), findsOneWidget);
    expect(find.text('No rest'), findsOneWidget);

    // Moving A2 up moves the whole group above the squat.
    await tester.tap(find.byKey(const Key('exercise-menu-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('exercise-up-2')));
    await tester.pumpAndSettle();
    expect(await names(repository, ids.workout), [
      'bench_press*',
      'dumbbell_row*',
      'squat',
      'overhead_press',
    ]);

    await tester.tap(find.byKey(const Key('exercise-menu-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('exercise-ungroup-0')));
    await tester.pumpAndSettle();
    expect(find.text('Superset A · 3 rounds'), findsNothing);
    expect(await names(repository, ids.workout), [
      'dumbbell_row',
      'bench_press',
      'squat',
      'overhead_press',
    ]);
  });

  testWidgets('Train shows the round and skips the rest inside it', (
    tester,
  ) async {
    usePhone(tester);
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = GymRepository(database);
    final id = await repository.createRoutine('Upper');
    final workout = await repository.createWorkout(
      routineId: id,
      name: 'Torso',
      linkWeekday: DateTime.monday,
    );
    for (final exercise in [Exercise.benchPress, Exercise.dumbbellRow]) {
      await repository.addExercise(
        workoutId: workout,
        exercise: exercise,
        sets: 2,
        reps: 8,
        targetWeightKg: 40,
      );
    }
    await repository.setCurrentRoutine(id);
    final details = await repository.workoutDetails(workout);
    await repository.groupWithPrevious(details.exercises[1].id);

    await tester.pumpWidget(GymApp(database: database, clock: () => monday));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Train'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('autopilot-start')));
    await tester.pump();

    expect(find.text('Superset A · round 1 of 2'), findsOneWidget);
    expect(find.text('A1 · now'), findsOneWidget);
    expect(find.text('A2 · next'), findsOneWidget);
    await tester.tap(find.byKey(const Key('superset-next')));
    await tester.pump();
    // Straight to A2, no rest.
    expect(find.text('Rest'), findsNothing);
    expect(find.text('A2 · now'), findsOneWidget);
    await tester.tap(find.text('Set done'));
    await tester.pump();
    expect(find.text('Rest'), findsWidgets);

    await tapTrainMenu(tester, 'autopilot-end');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
    await tester.pumpAndSettle();
  });
}
