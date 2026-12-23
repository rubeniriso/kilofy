import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/data/stats_queries.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/records.dart';
import 'package:gym_app/domain/stats.dart';

import 'nav_helpers.dart';
import 'train_helpers.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final monday = DateTime(2026, 12, 7);

  group('volume', () {
    LiftSet set(double kg, int reps, {double? body}) =>
        LiftSet(day: monday, weightKg: kg, reps: reps, bodyweightKg: body);

    test('ballast and assistance add to or take from the body weight', () {
      expect(volumeOf([set(10, 8, body: 80)]), 720);
      expect(volumeOf([set(-20, 8, body: 80)]), 480);
      expect(volumeOf([set(0, 8, body: 80)]), 640);
      // No body weight: only the ballast counts, assistance counts nothing.
      expect(volumeOf([set(10, 8), set(-20, 8), set(0, 8)]), 80);
    });

    test('records use the ballast', () {
      final records = recordsOf([set(10, 8, body: 80), set(15, 5, body: 80)]);
      expect(records.heaviest, 15);
    });
  });

  Future<GymRepository> open() async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    return GymRepository(database);
  }

  Future<({int routine, int workout})> routine(GymRepository repository) async {
    final id = await repository.createRoutine('Calisthenics');
    final workout = await repository.createWorkout(
      routineId: id,
      name: 'A',
      linkWeekday: DateTime.monday,
    );
    await repository.setCurrentRoutine(id);
    return (routine: id, workout: workout);
  }

  Future<PrescribedExercise> next(
    GymRepository repository,
    DateTime day,
    Exercise exercise,
  ) async {
    final home = await repository.loadHome(day);
    return (home.today as TodayWorkout).exercises.firstWhere(
      (row) => row.exercise == exercise,
    );
  }

  test('bodyweight lifts are planned and logged without a weight', () async {
    final repository = await open();
    final ids = await routine(repository);
    await repository.addExercise(
      workoutId: ids.workout,
      exercise: Exercise.pullUp,
      sets: 3,
      reps: 6,
      repsMax: 8,
    );
    final first = await next(repository, monday, Exercise.pullUp);
    expect(first.weightKg, 0);
    await repository.logSession(
      routineId: ids.routine,
      loggedOn: monday,
      workoutId: ids.workout,
      lifts: const [
        LoggedLift(
          exercise: Exercise.pullUp,
          weightKg: 0,
          reps: [7, 6, 6],
          targetReps: 6,
        ),
      ],
    );
    // One more rep than the weakest set.
    var after = await next(repository, DateTime(2026, 12, 14), Exercise.pullUp);
    expect(after.reps, 7);
    expect(after.weightKg, 0);

    await repository.logSession(
      routineId: ids.routine,
      loggedOn: DateTime(2026, 12, 14),
      workoutId: ids.workout,
      lifts: const [
        LoggedLift(
          exercise: Exercise.pullUp,
          weightKg: 0,
          reps: [8, 8, 8],
          targetReps: 6,
        ),
      ],
    );
    // Past the top of the range: ballast, and back to the bottom.
    after = await next(repository, DateTime(2026, 12, 21), Exercise.pullUp);
    expect(after.reps, 6);
    expect(after.weightKg, 2.5);
  });

  test('assistance is a negative weight, only for bodyweight lifts', () async {
    final repository = await open();
    final ids = await routine(repository);
    await repository.addExercise(
      workoutId: ids.workout,
      exercise: Exercise.dip,
      sets: 3,
      reps: 8,
      targetWeightKg: -20,
    );
    await repository.addExercise(
      workoutId: ids.workout,
      exercise: Exercise.squat,
      sets: 3,
      reps: 5,
      targetWeightKg: 60,
    );
    expect((await next(repository, monday, Exercise.dip)).weightKg, -20);
    await repository.logSession(
      routineId: ids.routine,
      loggedOn: monday,
      workoutId: ids.workout,
      lifts: const [
        LoggedLift(
          exercise: Exercise.dip,
          weightKg: -20,
          reps: [8, 8, 8],
          targetReps: 8,
        ),
        LoggedLift(
          exercise: Exercise.squat,
          weightKg: 60,
          reps: [5, 5, 5],
          targetReps: 5,
        ),
      ],
    );
    expect(
      () => repository.logSession(
        routineId: ids.routine,
        loggedOn: DateTime(2026, 12, 14),
        workoutId: ids.workout,
        lifts: const [
          LoggedLift(
            exercise: Exercise.squat,
            weightKg: -5,
            reps: [5],
            targetReps: 5,
          ),
        ],
      ),
      throwsArgumentError,
    );

    // With a body weight, the dips move 80 − 20 kg.
    await repository.saveBodyWeight(DateTime(2026, 12, 1), 80);
    final summary = await repository.sessionSummary(ids.routine, monday);
    expect(summary!.volumeKg, 60 * 24 + 60 * 15);
  });

  test('a plank is planned in seconds and adds 5 seconds', () async {
    final repository = await open();
    final ids = await routine(repository);
    await repository.addExercise(
      workoutId: ids.workout,
      exercise: Exercise.plank,
      sets: 3,
      reps: 45,
    );
    final first = await next(repository, monday, Exercise.plank);
    expect(first.sets, 3);
    expect(first.reps, 45);
    await repository.logSession(
      routineId: ids.routine,
      loggedOn: monday,
      workoutId: ids.workout,
      lifts: const [
        LoggedLift(
          exercise: Exercise.plank,
          weightKg: 0,
          reps: [45, 45, 45],
          targetReps: 45,
        ),
      ],
    );
    final after = await next(
      repository,
      DateTime(2026, 12, 14),
      Exercise.plank,
    );
    expect(after.reps, 50);
  });

  test('body weight: one entry per day, latest before a day', () async {
    final repository = await open();
    await repository.saveBodyWeight(DateTime(2026, 12, 1), 80);
    await repository.saveBodyWeight(DateTime(2026, 12, 5), 79.4);
    await repository.saveBodyWeight(DateTime(2026, 12, 5), 79.2);
    expect((await repository.bodyWeights()).map((e) => e.weightKg), [80, 79.2]);
    expect(await repository.bodyWeightOn(DateTime(2026, 12, 3)), 80);
    expect(await repository.bodyWeightOn(DateTime(2026, 12, 9)), 79.2);
    expect(await repository.bodyWeightOn(DateTime(2026, 11, 30)), isNull);
    await repository.deleteBodyWeight(DateTime(2026, 12, 5));
    expect(await repository.bodyWeightOn(DateTime(2026, 12, 9)), 80);
    expect(() => repository.saveBodyWeight(monday, 0), throwsArgumentError);
  });

  void usePhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  testWidgets('the body weight screen saves, charts and deletes', (
    tester,
  ) async {
    usePhone(tester);
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = GymRepository(database);
    await repository.saveBodyWeight(DateTime(2026, 11, 20), 80);
    await tester.pumpWidget(GymApp(database: database, clock: () => monday));
    await tester.pumpAndSettle();
    await openTab(tester, 'progress');
    await tester.tap(find.byKey(const Key('progress-view-3')));
    await tester.pumpAndSettle();

    expect(find.text('80 kg'), findsWidgets);
    await tester.enterText(find.byKey(const Key('body-weight-field')), '78,6');
    await tester.tap(find.byKey(const Key('body-weight-save')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const Key('body-weight-latest'))).data,
      '78.6 kg',
    );
    expect(find.text('−1.4 kg in 30 days'), findsOneWidget);
    final entry = find.byKey(const Key('body-weight-2026-12-07'));
    await tester.scrollUntilVisible(
      entry,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('body-weight-2026-12-07')), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('body-weight-2026-12-07')),
        matching: find.byTooltip('More'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('body-weight-delete')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('body-weight-2026-12-07')), findsNothing);
    expect(
      tester.widget<Text>(find.byKey(const Key('body-weight-latest'))).data,
      '80 kg',
    );

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('body-weight-2026-12-07'), skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('Train counts a plank down and logs it', (tester) async {
    usePhone(tester);
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = GymRepository(database);
    final ids = await routine(repository);
    await repository.addExercise(
      workoutId: ids.workout,
      exercise: Exercise.plank,
      sets: 2,
      reps: 30,
    );
    await tester.pumpWidget(GymApp(database: database, clock: () => monday));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Train'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('autopilot-start')));
    await tester.pump();
    expect(find.text('30 s'), findsWidgets);

    await tester.tap(find.byKey(const Key('hold-start')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('29 s left · Stop'), findsOneWidget);
    await tester.pump(const Duration(seconds: 29));
    await tester.pump();
    expect(find.text('Rest'), findsOneWidget);

    await tapTrainMenu(tester, 'autopilot-end');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
    await tester.pumpAndSettle();
  });
}
