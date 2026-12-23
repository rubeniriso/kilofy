import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/autopilot/autopilot_controller.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/exercise.dart';

import 'train_helpers.dart';

void main() {
  final monday = DateTime(2026, 11, 2);

  void usePhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  Future<AppDatabase> seed() async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    await GymRepository(database).createFromTemplate(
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
    return database;
  }

  Future<void> startTrain(WidgetTester tester, AppDatabase database) async {
    await tester.pumpWidget(GymApp(database: database, clock: () => monday));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Train'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('autopilot-start')));
    await tester.pump();
  }

  Future<void> endTrain(WidgetTester tester) async {
    await tapTrainMenu(tester, 'autopilot-end');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
    await tester.pumpAndSettle();
  }

  AutopilotSession session(WidgetTester tester) => ProviderScope.containerOf(
    tester.element(find.byKey(const Key('autopilot-summary'))),
  ).read(autopilotProvider)!;

  testWidgets('the summary joins the current exercise and the next one', (
    tester,
  ) async {
    usePhone(tester);
    final database = await seed();
    await startTrain(tester, database);

    // One squat set done: its rest is running.
    await tester.tap(find.text('Set done'));
    await tester.pump();
    expect(find.text('Rest'), findsWidgets);

    await tester.tap(find.byKey(const Key('autopilot-summary')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('summary-link-squat')));
    await tester.pumpAndSettle();
    expect(find.text('Superset A · 5 rounds'), findsOneWidget);
    // Nothing left to join the last exercise with.
    expect(find.byKey(const Key('summary-link-barbell_row')), findsNothing);

    final steps = session(tester).steps;
    expect(
      [
        for (final step in steps.take(11))
          '${step.groupTag ?? step.exercise.storageKey}:${step.restSeconds}',
      ],
      [
        'A1:90',
        'A2:120',
        'A1:0',
        'A2:120',
        'A1:0',
        'A2:120',
        'A1:0',
        'A2:120',
        'A1:0',
        'A2:120',
        'barbell_row:90',
      ],
    );
    expect(steps[1].exercise, Exercise.benchPress);
    expect(steps[1].group!.round, 1);
    expect(steps[2].group!.round, 2);

    // Today's plan keeps them together.
    final form = await tester.runAsync(
      () => GymRepository(database).loadLogForm(monday),
    );
    final squat = form!.exercises.firstWhere(
      (seed) => seed.exercise == Exercise.squat,
    );
    final bench = form.exercises.firstWhere(
      (seed) => seed.exercise == Exercise.benchPress,
    );
    expect(squat.groupId, isNotNull);
    expect(bench.groupId, squat.groupId);

    Navigator.of(tester.element(find.text('Summary').last)).pop();
    await tester.pumpAndSettle();
    await endTrain(tester);
  });

  testWidgets('a drop can be added during the rest of the set before it', (
    tester,
  ) async {
    usePhone(tester);
    final database = await seed();
    await startTrain(tester, database);

    await tester.tap(find.text('Set done'));
    await tester.pump();
    expect(find.text('Rest'), findsWidgets);

    await tester.tap(find.byKey(const Key('autopilot-add-drop')));
    await tester.pumpAndSettle();
    expect(find.text('Add drop'), findsOneWidget);
    await tester.tap(find.byKey(const Key('edit-set-save')));
    await tester.pumpAndSettle();

    // Straight into the drop, no rest left.
    expect(find.text('Rest'), findsNothing);
    expect(find.text('Drop 1'), findsOneWidget);
    expectTrainSet(tester, '48 kg', 5);
    final steps = session(tester).steps;
    expect(steps[0].restSeconds, 0);
    expect(steps[1].drop, isTrue);
    expect(steps[1].restSeconds, 90);
    expect(find.byKey(const Key('autopilot-extra-rest')), findsNothing);

    await endTrain(tester);
  });
}
