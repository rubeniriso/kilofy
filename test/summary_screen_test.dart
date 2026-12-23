import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';

import 'train_helpers.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final thursday = DateTime(2026, 12, 10);

  Future<AppDatabase> seed() async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = GymRepository(database);
    final id = await repository.createRoutine('Week');
    final workout = await repository.createWorkout(
      routineId: id,
      name: 'Legs',
      linkWeekday: DateTime.thursday,
    );
    await repository.addExercise(
      workoutId: workout,
      exercise: Exercise.squat,
      sets: 2,
      targetWeightKg: 60,
    );
    await repository.setRestSeconds(id, 30);
    await repository.setCurrentRoutine(id);
    await repository.logSession(
      routineId: id,
      loggedOn: DateTime(2026, 12, 3),
      workoutId: workout,
      lifts: const [
        LoggedLift(exercise: Exercise.squat, weightKg: 55, reps: [3, 3]),
      ],
    );
    return database;
  }

  void usePhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  testWidgets('finishing Train opens the summary with the session', (
    tester,
  ) async {
    usePhone(tester);
    final database = await seed();
    await tester.pumpWidget(GymApp(database: database, clock: () => thursday));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Train'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('autopilot-start')));
    await tester.pump();
    await tapTrainMenu(tester, 'autopilot-toggle');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      find.byKey(const Key('plate-view'), skipOffstage: false),
      findsOneWidget,
    );
    expect(find.text('Last time · 3 Dec', skipOffstage: false), findsOneWidget);
    expect(find.text('55 kg × 3, 3', skipOffstage: false), findsOneWidget);

    await tester.tap(find.text('Set done'));
    await tester.pump();
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('record-badge')), findsOneWidget);
    await tester.pump(const Duration(seconds: 31));
    await tester.pump();
    await tester.tap(find.text('Set done'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(seconds: 121));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Ending a live workout asks how full the gym was.
    expect(find.text('How full was the gym?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('gym-crowd-busy')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Workout done'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('summary-gym-crowd')),
        matching: find.text('Busy'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('summary-duration')), findsOneWidget);
    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.text('550 kg'), findsOneWidget);
    expect(find.text('1 new record'), findsOneWidget);
    expect(find.text('+4 reps'), findsOneWidget);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('session-note')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(
      find.byKey(const Key('session-note')),
      'Felt strong',
    );
    await tester.pumpAndSettle();
    final notes = await GymRepository(database).sessionNotes(1, thursday);
    expect(notes[''], 'Felt strong');

    await tester.tap(find.byKey(const Key('summary-done')));
    await tester.pumpAndSettle();
    expect(find.text('Kilofy'), findsOneWidget);
  });

  testWidgets('progress shows records and weekly volume', (tester) async {
    usePhone(tester);
    final database = await seed();
    final repository = GymRepository(database);
    final routine = (await repository.listRoutines()).single;
    final workout = (await repository.routineDetails(routine.id))
        .workouts
        .single;
    await repository.logSession(
      routineId: routine.id,
      loggedOn: thursday,
      workoutId: workout.id,
      lifts: const [
        LoggedLift(exercise: Exercise.squat, weightKg: 60, reps: [5, 5]),
      ],
    );
    await tester.pumpWidget(GymApp(database: database, clock: () => thursday));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Routines'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Week'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('progress-view-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('records-squat')), findsOneWidget);
    expect(find.byKey(const Key('record-new')), findsOneWidget);
    expect(find.text('5 reps · 60 kg'), findsOneWidget);

    await tester.tap(find.byKey(const Key('progress-view-2')));
    await tester.pumpAndSettle();
    expect(find.text('This week'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('volume-legs')),
        matching: find.text('2 · low'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('volume-previous')));
    await tester.pumpAndSettle();
    expect(find.text('Last week'), findsOneWidget);
  });
}
