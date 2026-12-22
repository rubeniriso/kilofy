import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';

/// Train and the log are one workout seen two ways (#172–#181).
void main() {
  final anchor = DateTime(2026, 11, 2);

  Future<LogExerciseSeed> squatOnLog(
    WidgetTester tester,
    AppDatabase database, [
    Exercise exercise = Exercise.squat,
  ]) async {
    final form = await tester.runAsync(
      () => GymRepository(database).loadLogForm(anchor),
    );
    return form!.exercises.firstWhere((seed) => seed.current == exercise);
  }

  testWidgets('each tick in Train is in the log at once, and untick removes '
      'it', (tester) async {
    _usePhone(tester);
    final database = await _seed();
    await _pump(tester, database, anchor);
    await _openAutopilot(tester);

    await tester.tap(find.byKey(const Key('autopilot-toggle')));
    await tester.pump();
    await tester.tap(find.text('Next'));
    await tester.pump();
    var squat = await squatOnLog(tester, database);
    expect(squat.strengthSets.first.done, isTrue);
    expect(squat.strengthSets.first.loggedKg, 20);

    await tester.tap(find.byKey(const Key('set-squat-0')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    squat = await squatOnLog(tester, database);
    expect(squat.strengthSets.first.done, isFalse);
    await _end(tester);
  });

  testWidgets('warm-ups and swaps made in Train show in the log', (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed();
    await _pump(tester, database, anchor);
    await _openAutopilot(tester);

    await tester.tap(find.byKey(const Key('autopilot-add-warmup')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('edit-set-save')));
    await tester.pumpAndSettle();
    expect(find.text('Warm-up 1'), findsOneWidget);
    var squat = await squatOnLog(tester, database);
    expect(squat.strengthSets, hasLength(6));
    expect(squat.strengthSets.first.warmup, isTrue);
    expect(squat.strengthSets.first.done, isFalse);

    await tester.tap(find.byKey(const Key('autopilot-swap')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('exercise-front_squat')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('swap-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Front Squat'), findsOneWidget);
    squat = await squatOnLog(tester, database, Exercise.frontSquat);
    expect(squat.origin, Exercise.squat.storageKey);
    expect(squat.strengthSets, hasLength(6));
    await _end(tester);
  });

  testWidgets('a swap can go to the routine from now on', (tester) async {
    _usePhone(tester);
    final database = await _seed();
    await _pump(tester, database, anchor);
    await _openAutopilot(tester);

    await tester.tap(find.byKey(const Key('autopilot-swap')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('exercise-front_squat')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('swap-to-routine')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('swap-confirm')));
    await tester.pumpAndSettle();
    final form = await tester.runAsync(
      () => GymRepository(database).loadLogForm(anchor),
    );
    final details = await tester.runAsync(
      () => GymRepository(database).workoutDetails(form!.workoutId),
    );
    expect(
      details!.exercises.map((exercise) => exercise.exercise),
      contains(Exercise.frontSquat),
    );
    await _end(tester);
  });

  testWidgets('sets can be added and removed in Train, with undo', (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed();
    await _pump(tester, database, anchor);
    await _openAutopilot(tester);

    await tester.tap(find.byKey(const Key('autopilot-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-add-set')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add-set-work')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('edit-set-save')));
    await tester.pumpAndSettle();
    expect(find.text('Set 1 of 6'), findsOneWidget);
    expect((await squatOnLog(tester, database)).strengthSets, hasLength(6));

    await tester.tap(find.byKey(const Key('autopilot-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-remove-set')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('remove-set-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Set 1 of 5'), findsOneWidget);
    expect((await squatOnLog(tester, database)).strengthSets, hasLength(5));

    await tester.tap(find.byKey(const Key('autopilot-undo')));
    await tester.pumpAndSettle();
    expect(find.text('Set 1 of 6'), findsOneWidget);

    // The history undoes back to a change and everything after it.
    await tester.tap(find.byKey(const Key('autopilot-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-history')));
    await tester.pumpAndSettle();
    expect(find.text('Added set'), findsOneWidget);
    await tester.tap(find.byKey(const Key('day-change-0')));
    await tester.pumpAndSettle();
    expect(find.text('Set 1 of 5'), findsOneWidget);
    await _end(tester);
  });

  testWidgets('an exercise can be added during the workout', (tester) async {
    _usePhone(tester);
    final database = await _seed();
    await _pump(tester, database, anchor);
    await _openAutopilot(tester);

    await tester.tap(find.byKey(const Key('autopilot-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-add-exercise')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('muscle-all')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('exercise-front_squat')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byKey(const Key('exercise-front_squat')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('new-exercise-sets-minus')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('new-exercise-weight')), '40');
    await tester.tap(find.byKey(const Key('new-exercise-save')));
    await tester.pumpAndSettle();

    final added = await squatOnLog(tester, database, Exercise.frontSquat);
    expect(added.added, isTrue);
    expect(added.strengthSets, hasLength(2));
    expect(added.strengthSets.first.placeholderKg, 40);
    // It comes right after the current exercise.
    final form = await tester.runAsync(
      () => GymRepository(database).loadLogForm(anchor),
    );
    expect(form!.exercises[1].current, Exercise.frontSquat);
    await _end(tester);
  });

  testWidgets('a done set made a warm-up can keep the work sets', (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed();
    await _pump(tester, database, anchor);
    await _openAutopilot(tester);

    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('set-squat-0')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const Key('autopilot-mark-warmup')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('warmup-keep-sets')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Skip'));
    await tester.pump();
    expect(find.text('Set 1 of 5'), findsOneWidget);
    final squat = await squatOnLog(tester, database);
    expect(squat.strengthSets.where((set) => !set.warmup), hasLength(5));
    expect(squat.strengthSets.first.warmup, isTrue);
    await _end(tester);
  });

  testWidgets('sets added in the log show in Train', (tester) async {
    _usePhone(tester);
    final database = await _seed();
    await _pump(tester, database, anchor);
    await _openAutopilot(tester);
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.ensureVisible(find.text('Log session'));
    await tester.pump();
    await tester.tap(find.text('Log session'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.ensureVisible(find.byKey(const Key('log-add-set-squat')));
    await tester.tap(find.byKey(const Key('log-add-set-squat')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add-set-work')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('edit-set-save')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('set-squat-5')), findsOneWidget);

    // Removing one from the log goes back too.
    await tester.ensureVisible(find.byKey(const Key('set-squat-0')));
    await tester.pumpAndSettle();
    await tester.longPress(find.byKey(const Key('set-squat-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('edit-set-delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('edit-set-delete-confirm')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('set-squat-5')), findsNothing);
    expect(find.byKey(const Key('set-squat-4')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('log-add-set-squat')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('log-add-set-squat')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add-set-work')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('edit-set-save')));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('autopilot-header')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Set 1 of 6'), findsOneWidget);
    await _end(tester);
  });
}

Future<void> _end(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('autopilot-end')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
  await tester.pumpAndSettle();
}

Future<void> _openAutopilot(WidgetTester tester) async {
  await tester.tap(find.text('Train'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.tap(find.byKey(const Key('autopilot-start')));
  await tester.pump();
  expect(find.text('Set 1 of 5'), findsOneWidget);
}

Future<AppDatabase> _seed() async {
  final database = AppDatabase.memory();
  addTearDown(database.close);
  final repository = GymRepository(database);
  await repository.createFromTemplate(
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
  final routine = (await repository.listRoutines()).single;
  await repository.setRestSeconds(routine.id, 90);
  return database;
}

Future<void> _pump(
  WidgetTester tester,
  AppDatabase database,
  DateTime day,
) async {
  await tester.pumpWidget(GymApp(database: database, clock: () => day));
  await tester.pumpAndSettle();
}

void _usePhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
