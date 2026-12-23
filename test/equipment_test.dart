import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/equipment_queries.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/data/stats_queries.dart';
import 'package:gym_app/domain/exercise.dart';

import 'train_helpers.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final monday = DateTime(2026, 12, 7);

  void usePhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  Future<({int routine, int workout, int exercise})> routine(
    GymRepository repository,
  ) async {
    final id = await repository.createRoutine('Pull');
    final workout = await repository.createWorkout(
      routineId: id,
      name: 'A',
      linkWeekday: DateTime.monday,
    );
    await repository.setCurrentRoutine(id);
    await repository.addExercise(
      workoutId: workout,
      exercise: Exercise.seatedCableRow,
      sets: 2,
      reps: 10,
      targetWeightKg: 40,
    );
    final details = await repository.workoutDetails(workout);
    return (
      routine: id,
      workout: workout,
      exercise: details.exercises.single.id,
    );
  }

  Future<void> logRow(
    GymRepository repository,
    ({int routine, int workout, int exercise}) ids,
    DateTime day,
    double kg,
    int? equipment,
  ) async {
    for (var index = 0; index < 2; index++) {
      await repository.saveStrengthSet(
        routineId: ids.routine,
        loggedOn: day,
        workoutId: ids.workout,
        exercise: Exercise.seatedCableRow,
        targetReps: 10,
        setIndex: index,
        weightKg: kg,
        // More than 24 reps in all: progression adds the increment.
        reps: 13,
        equipmentId: equipment,
      );
    }
  }

  test(
    'equipment items are linked, used by default and followed apart',
    () async {
      final database = AppDatabase.memory();
      addTearDown(database.close);
      final repository = GymRepository(database);
      final ids = await routine(repository);

      final inside = await repository.createEquipment(
        name: 'Inside cable',
        base: Equipment.cable,
        exercise: Exercise.seatedCableRow,
      );
      final outside = await repository.createEquipment(
        name: 'Outside cable',
        base: Equipment.cable,
        incrementKg: 5,
      );
      expect(
        [
          for (final item in await repository.equipmentFor(
            Exercise.seatedCableRow,
          ))
            item.id,
        ],
        [inside],
      );
      expect(
        () => repository.createEquipment(name: ' ', base: Equipment.cable),
        throwsArgumentError,
      );

      // A default item becomes available for the exercise.
      await repository.setDefaultEquipment(ids.exercise, outside);
      expect(
        (await repository.equipmentFor(Exercise.seatedCableRow))
            .map((item) => item.id),
        containsAll([inside, outside]),
      );
      final workout = await repository.workoutDetails(ids.workout);
      expect(workout.exercises.single.equipmentId, outside);

      // Two weeks: inside at 60 kg, then outside at 30 kg.
      await logRow(repository, ids, DateTime(2026, 11, 23), 60, inside);
      await logRow(repository, ids, DateTime(2026, 11, 30), 30, outside);

      expect(
        await repository.lastWeightWith(
          Exercise.seatedCableRow,
          inside,
          beforeIso: '2026-12-07',
        ),
        60,
      );

      // Progression follows the default item, with its own increment.
      final form = await repository.loadLogForm(monday, day: monday);
      final seed = form!.exercises.single;
      expect(seed.equipmentId, outside);
      expect(seed.weightKg, 35);

      // Last time per item, or the untagged history when the item is new.
      final last = await repository.lastTime(
        Exercise.seatedCableRow,
        before: monday,
        equipmentId: inside,
      );
      expect(last!.sets.first.weightKg, 60);

      // The history keeps the item of each set.
      final lifts = await repository.sessionLifts(
        ids.routine,
        DateTime(2026, 11, 23),
      );
      expect(lifts.single.setEquipment, [inside, inside]);

      // Changing the item of a logged exercise.
      await repository.setLoggedEquipment(
        routineId: ids.routine,
        loggedOn: DateTime(2026, 11, 23),
        exercise: Exercise.seatedCableRow,
        id: outside,
      );
      final changed = await repository.sessionLifts(
        ids.routine,
        DateTime(2026, 11, 23),
      );
      expect(changed.single.setEquipment, [outside, outside]);

      // Deleting an item keeps the sets and drops the tag and the default.
      await repository.deleteEquipment(outside);
      final after = await repository.workoutDetails(ids.workout);
      expect(after.exercises.single.equipmentId, isNull);
      final rows = await repository.loggedSets(
        exercise: Exercise.seatedCableRow,
      );
      expect(rows, hasLength(4));
      expect(rows.every((row) => row.set.equipmentId == null), isTrue);
    },
  );

  testWidgets('Train switches equipment and takes its last weight', (
    tester,
  ) async {
    usePhone(tester);
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = GymRepository(database);
    late ({int routine, int workout, int exercise}) ids;
    late int inside;
    late int outside;
    await tester.runAsync(() async {
      ids = await routine(repository);
      inside = await repository.createEquipment(
        name: 'Inside cable',
        base: Equipment.cable,
        exercise: Exercise.seatedCableRow,
      );
      outside = await repository.createEquipment(
        name: 'Outside cable',
        base: Equipment.cable,
        exercise: Exercise.seatedCableRow,
      );
      await logRow(repository, ids, DateTime(2026, 11, 30), 25, outside);
    });

    await tester.pumpWidget(GymApp(database: database, clock: () => monday));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Train'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('autopilot-start')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('autopilot-equipment')), findsOneWidget);
    await tester.tap(find.byKey(const Key('autopilot-equipment')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('equipment-choice-$outside')));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(find.text('Outside cable'), findsWidgets);
    expect(find.textContaining('25 kg'), findsWidgets);

    // With autopilot the set is logged with the item.
    await tapTrainMenu(tester, 'autopilot-toggle');
    await tester.pump();
    await tester.tap(find.text('Set done'));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    await tester.runAsync(() async {
      final lifts = await repository.sessionLifts(ids.routine, monday);
      expect(lifts.single.setEquipment, [outside]);
      expect(lifts.single.weightKg, 25);
    });
    expect(inside, isNot(outside));

    await tapTrainMenu(tester, 'autopilot-end');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
    await tester.pumpAndSettle();
  });

  testWidgets('equipment is created and deleted from its screen', (
    tester,
  ) async {
    usePhone(tester);
    final database = AppDatabase.memory();
    addTearDown(database.close);
    await tester.pumpWidget(GymApp(database: database, clock: () => monday));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('drawer-equipment')),
      100,
      scrollable: find
          .descendant(
            of: find.byType(Drawer),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.byKey(const Key('drawer-equipment')));
    await tester.pumpAndSettle();
    expect(find.text('No equipment yet.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('equipment-add')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('equipment-name')),
      'Inside cable',
    );
    await tester.tap(find.byKey(const Key('equipment-save')));
    await tester.pumpAndSettle();
    expect(find.text('Inside cable'), findsOneWidget);

    await tester.tap(find.byKey(const Key('equipment-delete-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('equipment-delete-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('No equipment yet.'), findsOneWidget);
  });

  test('progress splits the weight line by equipment item', () async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = GymRepository(database);
    final ids = await routine(repository);
    final inside = await repository.createEquipment(
      name: 'Inside cable',
      base: Equipment.cable,
      exercise: Exercise.seatedCableRow,
    );
    final outside = await repository.createEquipment(
      name: 'Outside cable',
      base: Equipment.cable,
      exercise: Exercise.seatedCableRow,
    );
    await logRow(repository, ids, DateTime(2026, 11, 16), 40, null);
    await logRow(repository, ids, DateTime(2026, 11, 23), 60, inside);
    await logRow(repository, ids, DateTime(2026, 11, 30), 30, outside);
    // One day split over both items: each gets its heaviest work set.
    final day = DateTime(2026, 12, 7);
    await repository.saveStrengthSet(
      routineId: ids.routine,
      loggedOn: day,
      workoutId: ids.workout,
      exercise: Exercise.seatedCableRow,
      targetReps: 10,
      setIndex: 0,
      weightKg: 62.5,
      reps: 10,
      equipmentId: inside,
    );
    await repository.saveStrengthSet(
      routineId: ids.routine,
      loggedOn: day,
      workoutId: ids.workout,
      exercise: Exercise.seatedCableRow,
      targetReps: 10,
      setIndex: 1,
      weightKg: 32.5,
      reps: 10,
      equipmentId: outside,
    );

    final progress = await repository.exerciseProgress(
      ids.routine,
      Exercise.seatedCableRow,
      targetReps: 10,
    );
    final points = progress.series.single.points;
    expect(
      [for (final point in points) point.equipmentId],
      [null, inside, outside, inside, outside],
    );
    expect([for (final point in points) point.value], [40, 60, 30, 62.5, 32.5]);
  });

  testWidgets('progress chart shows a legend per equipment item', (
    tester,
  ) async {
    usePhone(tester);
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = GymRepository(database);
    late ({int routine, int workout, int exercise}) ids;
    late int inside;
    late int outside;
    await tester.runAsync(() async {
      ids = await routine(repository);
      inside = await repository.createEquipment(
        name: 'Inside cable',
        base: Equipment.cable,
        exercise: Exercise.seatedCableRow,
      );
      outside = await repository.createEquipment(
        name: 'Outside cable',
        base: Equipment.cable,
        exercise: Exercise.seatedCableRow,
      );
      await logRow(repository, ids, DateTime(2026, 11, 23), 60, inside);
      await logRow(repository, ids, DateTime(2026, 11, 30), 30, outside);
    });

    await tester.pumpWidget(GymApp(database: database, clock: () => monday));
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(Scaffold).first)).push(
      '/routines/${ids.routine}/progress/'
      '${Exercise.seatedCableRow.storageKey}?reps=10',
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('progress-legend')), findsOneWidget);
    expect(find.byKey(Key('progress-legend-$inside')), findsOneWidget);
    expect(find.byKey(Key('progress-legend-$outside')), findsOneWidget);
    expect(find.byKey(const Key('progress-legend-none')), findsNothing);
    expect(find.textContaining('Outside cable'), findsWidgets);
  });
}
