import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/day_plan.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/records.dart';

import 'train_helpers.dart';

void main() {
  final monday = DateTime(2026, 11, 2);

  Future<(AppDatabase, GymRepository, int)> seed() async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = GymRepository(database);
    await repository.createFromTemplate(
      name: 'StrongLifts',
      anchorMonday: monday,
      startWeightsKg: {
        Exercise.squat: 60,
        Exercise.deadlift: 80,
        Exercise.benchPress: 40,
        Exercise.overheadPress: 30,
        Exercise.barbellRow: 40,
      },
    );
    final form = (await repository.loadLogForm(monday))!;
    final details = await repository.workoutDetails(form.workoutId);
    final squat = details.exercises.firstWhere(
      (exercise) => exercise.exercise == Exercise.squat,
    );
    return (database, repository, squat.id);
  }

  test('a planned drop keeps its share of the set it drops from', () async {
    final (_, repository, squatId) = await seed();
    await repository.setExerciseSets(
      id: squatId,
      sets: const [
        // A drop with nothing before it has nothing to drop from.
        PlannedSet(reps: 8, weightKg: 30, drop: true),
        PlannedSet(reps: 5, weightKg: 60),
        PlannedSet(reps: 5, weightKg: 60),
        PlannedSet(reps: 5, weightKg: 60),
        PlannedSet(reps: 5, weightKg: 60),
        PlannedSet(reps: 5, weightKg: 60),
        PlannedSet(reps: 8, weightKg: 50, drop: true, dropPercent: 75),
      ],
    );
    final form = (await repository.loadLogForm(monday))!;
    final squat = form.exercises.firstWhere(
      (seed) => seed.exercise == Exercise.squat,
    );
    expect(squat.sets, 5);
    final sets = squat.strengthSets;
    expect(sets, hasLength(6));
    expect(sets.first.drop, isFalse);
    expect(sets[5].drop, isTrue);
    expect(sets[5].placeholderKg, 45);
    expect(sets[5].range, isNull);

    // Log both work sets and the drop: progression only reads the work sets.
    for (final (index, set) in sets.indexed) {
      await repository.saveStrengthSet(
        routineId: form.routineId,
        loggedOn: monday,
        workoutId: form.workoutId,
        exercise: Exercise.squat,
        targetReps: 5,
        setIndex: index,
        weightKg: set.placeholderKg,
        reps: set.placeholderReps,
        drop: set.drop,
      );
    }
    final next = (await repository.loadLogForm(DateTime(2026, 11, 6)))!;
    final nextSquat = next.exercises.firstWhere(
      (seed) => seed.exercise == Exercise.squat,
    );
    expect(nextSquat.strengthSets.first.placeholderKg, 62.5);
    // The drop follows the heavier set.
    expect(nextSquat.strengthSets.last.drop, isTrue);
    expect(nextSquat.strengthSets.last.placeholderKg, 47);
  });

  test('a drop counts for volume but not for records', () {
    final drop = LiftSet(day: monday, weightKg: 40, reps: 10, drop: true);
    expect(drop.countsForVolume, isTrue);
    expect(drop.counts, isFalse);
    expect(drop.isWork, isFalse);
  });

  test('day plans keep drops', () {
    const sets = [
      PlannedSet(reps: 5, weightKg: 60),
      PlannedSet(reps: 8, weightKg: 45, drop: true, dropPercent: 75),
    ];
    expect(DayPlanExercise.decodeSets(DayPlanExercise.encodeSets(sets)), sets);
  });

  testWidgets('Train goes from a set straight into its drop', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final (database, _, _) = await seed();
    await tester.pumpWidget(GymApp(database: database, clock: () => monday));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Train'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('autopilot-start')));
    await tester.pump();

    await tester.tap(find.byKey(const Key('autopilot-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-add-set')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add-set-drop')));
    await tester.pumpAndSettle();
    expect(find.text('Add drop'), findsOneWidget);
    await tester.tap(find.byKey(const Key('edit-set-save')));
    await tester.pumpAndSettle();
    expect(find.text('Set 1 of 5'), findsOneWidget);

    await tester.tap(find.text('Set done'));
    await tester.pump();
    // No rest: the drop is up and the set before it is logged.
    expect(find.text('Drop 1'), findsOneWidget);
    expectTrainSet(tester, '48 kg', 5);
    final form = await tester.runAsync(
      () => GymRepository(database).loadLogForm(monday),
    );
    final squat = form!.exercises.firstWhere(
      (seed) => seed.exercise == Exercise.squat,
    );
    expect(squat.strengthSets[0].done, isTrue);
    expect(squat.strengthSets[1].drop, isTrue);
    expect(squat.strengthSets, hasLength(6));

    await tapTrainMenu(tester, 'autopilot-end');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
    await tester.pumpAndSettle();
  });
}
