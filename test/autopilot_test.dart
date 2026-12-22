import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';

void main() {
  final anchor = DateTime(2026, 11, 2);

  testWidgets('autopilot keeps running while browsing the app', (tester) async {
    _usePhone(tester);
    final database = await _seed(restSeconds: 90);
    await _pump(tester, database, anchor);

    await _openAutopilot(tester);
    expect(find.byKey(const Key('autopilot-header')), findsNothing);
    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(find.text('Rest'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Kilofy'), findsOneWidget);
    expect(find.byKey(const Key('autopilot-header')), findsOneWidget);
    expect(find.byKey(const Key('autopilot-header-rest')), findsOneWidget);
    expect(find.text('1:30'), findsOneWidget);

    await tester.pump(const Duration(seconds: 10));
    expect(find.text('1:20'), findsOneWidget);

    await tester.tap(find.byKey(const Key('autopilot-header')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Rest'), findsOneWidget);
    expect(find.text('1:20'), findsOneWidget);
    expect(find.byKey(const Key('autopilot-header')), findsNothing);

    await tester.tap(find.text('Skip'));
    await tester.pump();
    expect(find.text('Set 2 of 5'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('autopilot-header-perform')), findsOneWidget);
    expect(find.text('Squat · 2/5'), findsOneWidget);
  });

  testWidgets('ending the workout hides the workout header', (tester) async {
    _usePhone(tester);
    final database = await _seed(restSeconds: 90);
    await _pump(tester, database, anchor);

    await _openAutopilot(tester);
    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('autopilot-end')));
    await tester.pumpAndSettle();
    expect(find.text('End workout?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Kilofy'), findsOneWidget);
    expect(find.byKey(const Key('autopilot-header')), findsNothing);
  });

  testWidgets('the next set comes up when the rest ends and can wait more', (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed(restSeconds: 90);
    await _pump(tester, database, anchor);

    await _openAutopilot(tester);
    expect(find.byKey(const Key('autopilot-extra-rest')), findsNothing);
    await tester.tap(find.text('Next'));
    await tester.pump();

    await tester.pump(const Duration(seconds: 91));
    await tester.pump();
    expect(find.text('Set 2 of 5'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    await tester.tap(find.byKey(const Key('autopilot-extra-rest')));
    await tester.pump();
    expect(find.text('Rest'), findsOneWidget);
    expect(find.text('of 0:30'), findsOneWidget);
    expect(find.byKey(const Key('autopilot-extra-rest')), findsNothing);

    await tester.pump(const Duration(seconds: 31));
    await tester.pump();
    expect(find.text('Set 2 of 5'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    await tester.tap(find.byKey(const Key('autopilot-end')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
    await tester.pumpAndSettle();
  });

  testWidgets('the autopilot tick logs each set and moves on by itself', (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed(restSeconds: 30);
    await _pump(tester, database, anchor);

    await _openAutopilot(tester);
    await tester.tap(find.byKey(const Key('autopilot-toggle')));
    await tester.pump();
    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Rest'), findsOneWidget);
    expect(find.text('1/15'), findsOneWidget);

    await tester.pump(const Duration(seconds: 31));
    await tester.pump();
    expect(find.text('Set 2 of 5'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    await tester.tap(find.byKey(const Key('autopilot-end')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
    await tester.pumpAndSettle();
  });

  testWidgets('the rest shows what comes next', (tester) async {
    _usePhone(tester);
    final database = await _seed(restSeconds: 90);
    await _pump(tester, database, anchor);

    await _openAutopilot(tester);
    await tester.tap(find.text('Next'));
    await tester.pump();
    final card = find.byKey(const Key('autopilot-up-next'));
    expect(
      find.descendant(of: card, matching: find.text('Squat')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('Set 2 of 5')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('New exercise')),
      findsNothing,
    );

    for (var set = 1; set < 5; set++) {
      await tester.tap(find.text('Skip'));
      await tester.pump();
      await tester.tap(find.text('Next'));
      await tester.pump();
    }
    expect(
      find.descendant(of: card, matching: find.text('New exercise')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('Set 1 of 5')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('autopilot-end')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
    await tester.pumpAndSettle();
  });

  testWidgets('the summary shows before starting and during the workout', (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed(restSeconds: 90);
    await _pump(tester, database, anchor);

    await tester.tap(find.text('Train'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('3 exercises · 15 sets'), findsOneWidget);
    expect(find.text('Set 1 of 5'), findsNothing);
    expect(find.byKey(const Key('autopilot-header')), findsNothing);
    expect(
      find.byKey(const Key('summary-set-squat-0-pending')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('autopilot-start')));
    await tester.pump();
    expect(find.text('Set 1 of 5'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('set-squat-0')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Skip'));
    await tester.pump();

    await tester.tap(find.byKey(const Key('autopilot-summary')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('summary-set-squat-0-done')), findsOneWidget);
    expect(
      find.byKey(const Key('summary-set-squat-1-current')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('summary-set-squat-2-pending')),
      findsOneWidget,
    );
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-end')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
    await tester.pumpAndSettle();
  });

  testWidgets('pending exercises can be reordered for this session', (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed(restSeconds: 90);
    await _pump(tester, database, anchor);

    await _openAutopilot(tester);
    await tester.tap(find.byKey(const Key('autopilot-summary')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final bench = find.byKey(const ValueKey('pending-bench_press-0'));
    final row = find.byKey(const ValueKey('pending-barbell_row-0'));
    expect(bench, findsOneWidget);
    expect(row, findsOneWidget);
    expect(tester.getTopLeft(bench).dy < tester.getTopLeft(row).dy, isTrue);

    // The superset link in the header can push the handle below the fold.
    await tester.ensureVisible(find.byKey(const Key('summary-drag-1')));
    await tester.pumpAndSettle();
    final drag = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('summary-drag-1'))),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await drag.moveBy(const Offset(0, -150));
    await tester.pump(const Duration(milliseconds: 100));
    await drag.moveBy(const Offset(0, -150));
    await tester.pump(const Duration(milliseconds: 100));
    await drag.up();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(row).dy < tester.getTopLeft(bench).dy, isTrue);

    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    for (var set = 0; set < 5; set++) {
      await tester.tap(find.text('Next'));
      await tester.pump();
      if (set == 4) {
        final card = find.byKey(const Key('autopilot-up-next'));
        expect(
          find.descendant(of: card, matching: find.text('Barbell Row')),
          findsOneWidget,
        );
      }
      await tester.tap(find.text('Skip'));
      await tester.pump();
    }
    expect(find.text('Barbell Row'), findsOneWidget);
    await tester.tap(find.byKey(const Key('autopilot-end')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'done sets can be revisited and fixed without breaking the rest',
    (tester) async {
      _usePhone(tester);
      final database = await _seed(restSeconds: 90);
      await _pump(tester, database, anchor);

      await _openAutopilot(tester);
      await tester.tap(find.text('Next'));
      await tester.pump();
      await tester.tap(find.byKey(const Key('set-squat-0')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.text('Skip'));
      await tester.pump();
      expect(find.text('Set 2 of 5'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 10));
      expect(find.text('1:20'), findsOneWidget);

      await tester.tap(find.byKey(const Key('autopilot-prev')));
      await tester.pump();
      expect(find.text('Set 1 of 5'), findsOneWidget);
      expect(find.byKey(const Key('autopilot-review-done')), findsOneWidget);
      expect(find.text('Rest · 1:20'), findsOneWidget);

      await tester.tap(find.byKey(const Key('edit-set-squat-0')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, '3');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('20 kg × 3'), findsOneWidget);

      expect(find.textContaining('Rest · 1:'), findsOneWidget);

      await tester.tap(find.byKey(const Key('autopilot-forward')));
      await tester.pump();
      expect(find.text('Rest'), findsOneWidget);
      expect(find.byKey(const Key('autopilot-back-live')), findsNothing);

      final form = await tester.runAsync(
        () => GymRepository(database).loadLogForm(anchor),
      );
      final squat = form!.exercises.firstWhere(
        (exercise) => exercise.exercise == Exercise.squat,
      );
      expect(squat.strengthSets.first.loggedReps, 3);

      await tester.tap(find.byKey(const Key('autopilot-end')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
      await tester.pumpAndSettle();
    },
  );

  testWidgets('the set just done can become a warm-up during the rest', (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed(restSeconds: 90);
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
    await tester.tap(find.byKey(const Key('warmup-fewer-sets')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Warm-up 1'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pump();
    expect(find.text('Set 1 of 4'), findsOneWidget);

    final form = await tester.runAsync(
      () => GymRepository(database).loadLogForm(anchor),
    );
    final squat = form!.exercises.firstWhere(
      (exercise) => exercise.exercise == Exercise.squat,
    );
    expect(squat.strengthSets.first.warmup, isTrue);
    expect(squat.strengthSets.first.done, isTrue);

    await tester.tap(find.byKey(const Key('autopilot-end')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
    await tester.pumpAndSettle();
  });

  testWidgets('a new weight can go to the following sets too', (tester) async {
    _usePhone(tester);
    final database = await _seed(restSeconds: 90);
    await _pump(tester, database, anchor);

    await _openAutopilot(tester);
    await tester.tap(find.byKey(const Key('autopilot-perform-edit')));
    await tester.pumpAndSettle();
    expect(
      find.text('Same weight and reps for the next 4 sets'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField).first, '30');
    await tester.enterText(find.byType(TextField).at(1), '3');
    await tester.tap(find.byKey(const Key('edit-set-apply-following')));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('30 kg × 3'), findsOneWidget);

    await tester.tap(find.byKey(const Key('autopilot-forward')));
    await tester.pump();
    expect(find.text('Set 2 of 5'), findsOneWidget);
    expect(find.text('30 kg × 3'), findsOneWidget);

    await tester.tap(find.byKey(const Key('autopilot-end')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
    await tester.pumpAndSettle();
  });

  testWidgets('the rest labels the last set, shows the next plates and '
      'lets the next set change', (tester) async {
    _usePhone(tester);
    final database = await _seed(restSeconds: 90);
    await _pump(tester, database, anchor);

    await _openAutopilot(tester);
    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(
      find.textContaining('Last set · Squat', findRichText: true),
      findsOneWidget,
    );
    final card = find.byKey(const Key('autopilot-up-next'));
    await tester.ensureVisible(card);
    await tester.pump();
    expect(
      find.descendant(of: card, matching: find.byKey(const Key('plate-view'))),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('Empty bar')),
      findsWidgets,
    );

    await tester.tap(find.byKey(const Key('autopilot-up-next-edit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '40');
    await tester.enterText(find.byType(TextField).at(1), '4');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: card, matching: find.text('40 kg × 4')),
      findsOneWidget,
    );
    await tester.ensureVisible(find.byKey(const Key('plate-view')));
    await tester.pump();
    expect(
      find.descendant(of: card, matching: find.text('10')),
      findsOneWidget,
    );

    await tester.tap(find.text('Skip'));
    await tester.pump();
    expect(find.text('Set 2 of 5', skipOffstage: false), findsOneWidget);
    expect(find.text('40 kg × 4', skipOffstage: false), findsOneWidget);

    await tester.tap(find.byKey(const Key('autopilot-end')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
    await tester.pumpAndSettle();
  });

  testWidgets('up next shows the rep range of the next set', (tester) async {
    _usePhone(tester);
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = GymRepository(database);
    final routine = await repository.createRoutine('Push');
    final workout = await repository.createWorkout(
      routineId: routine,
      name: 'Push',
      linkWeekday: DateTime.monday,
    );
    await repository.addExercise(
      workoutId: workout,
      exercise: Exercise.benchPress,
      sets: 3,
      reps: 4,
      repsMax: 6,
      targetWeightKg: 55,
    );
    await repository.setCurrentRoutine(routine);
    await repository.setRestSeconds(routine, 90);
    await _pump(tester, database, anchor);

    await tester.tap(find.text('Train'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('autopilot-start')));
    await tester.pump();
    await tester.tap(find.text('Next'));
    await tester.pump();
    final card = find.byKey(const Key('autopilot-up-next'));
    expect(
      find.descendant(of: card, matching: find.text('55 kg × 4–6')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('autopilot-end')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
    await tester.pumpAndSettle();
  });

  Future<(AppDatabase, GymRepository, int)> rangeRoutine() async {
    final database = AppDatabase.memory();
    final repository = GymRepository(database);
    final routine = await repository.createRoutine('Push');
    final workout = await repository.createWorkout(
      routineId: routine,
      name: 'Push',
      linkWeekday: DateTime.monday,
    );
    await repository.addExercise(
      workoutId: workout,
      exercise: Exercise.benchPress,
      sets: 3,
      reps: 4,
      repsMax: 6,
      targetWeightKg: 55,
    );
    await repository.setCurrentRoutine(routine);
    await repository.setRestSeconds(routine, 90);
    return (database, repository, workout);
  }

  testWidgets('the log asks the reps of a range set on a ruler', (
    tester,
  ) async {
    _usePhone(tester);
    final (database, repository, workout) = await rangeRoutine();
    addTearDown(database.close);
    await _pump(tester, database, anchor);

    await tester.tap(find.text('Log session'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final pill = find.byKey(const Key('set-bench_press-0'));
    expect(
      find.descendant(of: pill, matching: find.text('4–6')),
      findsOneWidget,
    );
    await tester.tap(pill);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('rep-ruler-5')));
    await tester.pump();
    expect(find.text('Save · 55 kg × 5'), findsOneWidget);
    await tester.tap(find.byKey(const Key('rep-range-save')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.descendant(of: pill, matching: find.text('5')), findsOneWidget);
    expect(find.byKey(const Key('range-bar-0')), findsOneWidget);

    // The log keeps the range it aimed at, even after the plan changes.
    await tester.runAsync(() async {
      final details = await repository.workoutDetails(workout);
      await repository.updateExercise(
        id: details.exercises.single.id,
        sets: 3,
        reps: 8,
        repsMax: 12,
        saveRepsMax: true,
      );
    });
    final form = await tester.runAsync(() => repository.loadLogForm(anchor));
    final sets = form!.exercises.single.strengthSets;
    expect(sets.first.loggedReps, 5);
    expect(sets.first.range, const RepRange(4, 6));
    expect(sets[1].range, const RepRange(8, 12));
  });

  testWidgets('Train picks the reps of a range set on a ruler', (tester) async {
    _usePhone(tester);
    final (database, _, _) = await rangeRoutine();
    addTearDown(database.close);
    await _pump(tester, database, anchor);

    await tester.tap(find.text('Train'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('autopilot-start')));
    await tester.pump();
    expect(find.text('55 kg × 4–6'), findsOneWidget);
    await tester.tap(find.byKey(const Key('rep-ruler-6')));
    await tester.pump();
    // The big label keeps the range; the reps go to the set.
    expect(find.text('55 kg × 4–6'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(find.text('55 kg × 6'), findsOneWidget);
    expect(find.byKey(const Key('range-bar-bench_press-0')), findsOneWidget);
    // Inside the range is not an override of the plan.
    expect(find.byKey(const Key('override-bench_press-0')), findsNothing);

    await tester.tap(find.byKey(const Key('autopilot-end')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
    await tester.pumpAndSettle();
  });

  testWidgets('Train slides or steps the reps of a fixed set', (tester) async {
    _usePhone(tester);
    final database = await _seed(restSeconds: 90);
    await _pump(tester, database, anchor);

    await _openAutopilot(tester);
    final ruler = find.byKey(const Key('rep-ruler'));
    expect(ruler, findsOneWidget);
    // − / + still step one rep.
    await tester.tap(find.byKey(const Key('rep-ruler-plus')));
    await tester.pump();
    expect(find.text('20 kg × 6'), findsOneWidget);
    await tester.tap(find.byKey(const Key('rep-ruler-minus')));
    await tester.pump();
    expect(find.text('20 kg × 5'), findsOneWidget);
    // Dragging the row left adds reps, dragging up adds them too.
    final tick = tester.getSize(find.byKey(const Key('rep-ruler-5'))).width;
    await tester.drag(ruler, Offset(-tick * 2.5, 0));
    await tester.pump();
    expect(find.text('20 kg × 7'), findsOneWidget);
    await tester.drag(ruler, Offset(0, tick * 3.5));
    await tester.pump();
    expect(find.text('20 kg × 4'), findsOneWidget);
    // Tapping a count next to it picks it.
    await tester.tap(find.byKey(const Key('rep-ruler-5')));
    await tester.pump();
    expect(find.text('20 kg × 5'), findsOneWidget);
  });

  testWidgets('a set can be deleted from the log after confirming', (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed(restSeconds: 90);
    await _pump(tester, database, anchor);

    await tester.tap(find.text('Log session'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.longPress(find.byKey(const Key('set-squat-1')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '3');
    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('set-squat-1')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.longPress(find.byKey(const Key('set-squat-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('edit-set-delete')));
    await tester.pumpAndSettle();
    expect(find.text('Delete this set?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('edit-set-delete-confirm')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('set-squat-4')), findsNothing);
    expect(find.byKey(const Key('set-squat-3')), findsOneWidget);

    final form = await tester.runAsync(
      () => GymRepository(database).loadLogForm(anchor),
    );
    final squat = form!.exercises.firstWhere(
      (exercise) => exercise.exercise == Exercise.squat,
    );
    expect(squat.strengthSets.first.loggedReps, 3);
    expect(squat.strengthSets.first.done, isTrue);
  });

  testWidgets('exercises in the log can be dragged into another order', (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed(restSeconds: 90);
    await _pump(tester, database, anchor);

    await tester.tap(find.text('Log session'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final squat = find.text('Squat');
    final bench = find.text('Bench Press');
    expect(tester.getTopLeft(squat).dy, lessThan(tester.getTopLeft(bench).dy));

    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('reorder-squat'))),
    );
    await tester.pump(const Duration(milliseconds: 100));
    for (var step = 0; step < 10; step++) {
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(bench).dy, lessThan(tester.getTopLeft(squat).dy));
  });

  testWidgets('exercises can be dragged into another order before starting', (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed(restSeconds: 90);
    await _pump(tester, database, anchor);

    await tester.tap(find.text('Train'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('overview-drag-0'))),
    );
    await tester.pump(const Duration(milliseconds: 100));
    for (var step = 0; step < 12; step++) {
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('autopilot-start')));
    await tester.pump();
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('Set 1 of 5'), findsOneWidget);

    await tester.tap(find.byKey(const Key('autopilot-end')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
    await tester.pumpAndSettle();
  });

  testWidgets('swiping moves between sets', (tester) async {
    _usePhone(tester);
    final database = await _seed(restSeconds: 90);
    await _pump(tester, database, anchor);

    await _openAutopilot(tester);
    final swipe = find.byKey(const Key('autopilot-swipe'));
    await tester.fling(swipe, const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Set 2 of 5'), findsOneWidget);
    expect(find.byKey(const Key('autopilot-review-pending')), findsOneWidget);

    await tester.fling(swipe, const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Set 1 of 5'), findsOneWidget);
    expect(find.byKey(const Key('autopilot-review-pending')), findsNothing);

    await tester.tap(find.byKey(const Key('autopilot-end')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
    await tester.pumpAndSettle();
  });

  testWidgets('the current set can be edited before doing it', (tester) async {
    _usePhone(tester);
    final database = await _seed(restSeconds: 90);
    await _pump(tester, database, anchor);

    await _openAutopilot(tester);
    await tester.tap(find.byKey(const Key('autopilot-perform-edit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '25');
    await tester.enterText(find.byType(TextField).last, '4');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('25 kg × 4'), findsOneWidget);

    await tester.tap(find.byKey(const Key('autopilot-end')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
    await tester.pumpAndSettle();
  });

  testWidgets('warm-ups can be added when an exercise starts', (tester) async {
    _usePhone(tester);
    final database = await _seed(restSeconds: 90);
    await _pump(tester, database, anchor);

    await _openAutopilot(tester);
    expect(find.byKey(const Key('autopilot-warmup-badge')), findsNothing);
    await tester.tap(find.byKey(const Key('autopilot-add-warmup')));
    await tester.pumpAndSettle();
    expect(find.text('Add warm-up'), findsWidgets);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('autopilot-warmup-badge')), findsOneWidget);
    expect(find.text('Warm-up 1'), findsOneWidget);
    expect(find.text('10 kg × 5'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('set-squat-0')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    final card = find.byKey(const Key('autopilot-up-next'));
    expect(
      find.descendant(of: card, matching: find.text('Set 1 of 5')),
      findsOneWidget,
    );
    await tester.tap(find.text('Skip'));
    await tester.pump();
    expect(find.text('Set 1 of 5'), findsOneWidget);
    expect(find.byKey(const Key('autopilot-add-warmup')), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('set-squat-1')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Skip'));
    await tester.pump();
    expect(find.text('Set 2 of 5'), findsOneWidget);
    expect(find.byKey(const Key('autopilot-add-warmup')), findsNothing);

    final form = await tester.runAsync(
      () => GymRepository(database).loadLogForm(anchor),
    );
    final squat = form!.exercises.firstWhere(
      (exercise) => exercise.exercise == Exercise.squat,
    );
    expect(squat.strengthSets, hasLength(6));
    expect(squat.strengthSets[0].warmup, isTrue);
    expect(squat.strengthSets[0].loggedKg, 10);
    expect(squat.strengthSets[1].warmup, isFalse);
    expect(squat.strengthSets[1].loggedKg, 20);
    expect(squat.strengthSets[2].done, isFalse);

    await tester.tap(find.byKey(const Key('autopilot-end')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
    await tester.pumpAndSettle();
  });

  testWidgets('the exercise can be swapped for the sets left', (tester) async {
    _usePhone(tester);
    final database = await _seed(restSeconds: 90);
    await _pump(tester, database, anchor);

    await _openAutopilot(tester);
    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('set-squat-0')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Skip'));
    await tester.pump();

    await tester.tap(find.byKey(const Key('autopilot-swap')));
    await tester.pumpAndSettle();
    final legs = tester.widget<ChoiceChip>(
      find.byKey(const Key('muscle-legs')),
    );
    expect(legs.selected, isTrue);
    expect(find.byKey(const Key('exercise-front_squat')), findsOneWidget);
    expect(find.byKey(const Key('exercise-bench_press')), findsNothing);
    await tester.tap(find.byKey(const Key('muscle-all')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('muscle-legs')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('exercise-front_squat')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('swap-confirm')));
    await tester.pumpAndSettle();

    expect(find.text('Front Squat'), findsOneWidget);
    expect(find.text('Set 1 of 4'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('set-front_squat-0')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final lifts = await tester.runAsync(() async {
      final repository = GymRepository(database);
      final routine = (await repository.listRoutines()).single;
      return repository.sessionLifts(routine.id, anchor);
    });
    final byExercise = {for (final lift in lifts!) lift.exercise: lift};
    expect(byExercise[Exercise.squat]!.reps, hasLength(1));
    expect(byExercise[Exercise.frontSquat]!.reps, hasLength(1));

    await tester.tap(find.byKey(const Key('autopilot-end')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
    await tester.pumpAndSettle();
  });

  testWidgets('advanced mode asks the RPE of the set just done', (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed(restSeconds: 90, advanced: true);
    await _pump(tester, database, anchor);

    await _openAutopilot(tester);
    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(find.text('Rest'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('autopilot-rpe-8.5')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('autopilot-rpe-8.5')));
    await tester.pump();
    final chip = tester.widget<ChoiceChip>(
      find.byKey(const Key('autopilot-rpe-8.5')),
    );
    expect(chip.selected, isTrue);

    await tester.tap(find.byKey(const Key('set-squat-0')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    final form = await tester.runAsync(
      () => GymRepository(database).loadLogForm(anchor),
    );
    final squat = form!.exercises.firstWhere(
      (exercise) => exercise.exercise == Exercise.squat,
    );
    expect(squat.strengthSets.first.loggedRpe, 8.5);

    await tester.tap(find.byKey(const Key('autopilot-end')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
    await tester.pumpAndSettle();
  });

  testWidgets('without advanced mode the rest asks no RPE', (tester) async {
    _usePhone(tester);
    final database = await _seed(restSeconds: 90);
    await _pump(tester, database, anchor);

    await _openAutopilot(tester);
    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Up next'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('autopilot-rpe-8')), findsNothing);
    await tester.tap(find.byKey(const Key('autopilot-end')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
    await tester.pumpAndSettle();
  });

  testWidgets('rest can be shortened and lengthened', (tester) async {
    _usePhone(tester);
    final database = await _seed(restSeconds: 90);
    await _pump(tester, database, anchor);

    await _openAutopilot(tester);
    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(find.text('of 1:30'), findsOneWidget);
    await tester.tap(find.byKey(const Key('rest-minus-30')));
    await tester.pump();
    expect(find.text('of 1:00'), findsOneWidget);
    await tester.tap(find.byKey(const Key('rest-plus-10')));
    await tester.pump();
    expect(find.text('of 1:10'), findsOneWidget);
    await tester.tap(find.byKey(const Key('autopilot-end')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
    await tester.pumpAndSettle();
  });
}

Future<void> _openAutopilot(WidgetTester tester) async {
  await tester.tap(find.text('Train'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.tap(find.byKey(const Key('autopilot-start')));
  await tester.pump();
  expect(find.text('Set 1 of 5'), findsOneWidget);
}

Future<AppDatabase> _seed({
  required int restSeconds,
  bool advanced = false,
}) async {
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
  await repository.setRestSeconds(routine.id, restSeconds);
  if (advanced) {
    await repository.setAdvancedMode(true);
  }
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
