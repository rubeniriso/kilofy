import 'package:flutter/services.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/schedule.dart';

import 'nav_helpers.dart';
import 'train_helpers.dart';

void main() {
  final anchor = DateTime(2026, 11, 2);

  testWidgets('creating a routine and setting it current shows its name', (
    tester,
  ) async {
    _usePhone(tester);
    await tester.pumpWidget(GymApp(clock: () => DateTime(2026, 11, 2)));
    await tester.pumpAndSettle();

    await openRoutines(tester);

    await tester.tap(find.byTooltip('Create routine'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Empty routine'));
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'Push');
    await tester.tap(find.widgetWithText(TextButton, 'Create'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // The new routine opens to add workouts, and is current from the start.
    expect(find.text('Push'), findsOneWidget);
    expect(find.byIcon(Icons.star), findsOneWidget);
    expect(find.text('MONDAY'), findsWidgets);
    expect(find.text('Rest'), findsWidgets);
    await _scrollTo(tester, find.byKey(const Key('day-1')));
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('day-1')),
        matching: find.byTooltip('Choose a workout'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('New workout'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Add exercise'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Kilofy'), findsOneWidget);
    expect(find.text('Push'), findsOneWidget);
    expect(find.text('Workout'), findsWidgets);
    expect(find.text('Log session'), findsOneWidget);
  });

  testWidgets(
    'home shows today and keeps the prescribed weight after logging',
    (tester) async {
      _usePhone(tester);
      final database = await _seed();
      await _pump(tester, database, anchor);

      expect(find.text('StrongLifts · Week 1'), findsOneWidget);
      expect(find.text('Workout A'), findsOneWidget);
      expect(find.text('Squat'), findsOneWidget);
      expect(find.text('Bench Press'), findsOneWidget);
      expect(find.text('Barbell Row'), findsOneWidget);
      expect(find.text('Deadlift'), findsNothing);
      expect(find.text('Overhead Press'), findsNothing);
      expect(find.text('5 × 5'), findsNWidgets(3));
      expect(find.text('20 kg'), findsNWidgets(2));
      expect(find.text('30 kg'), findsOneWidget);

      // Tapping an exercise opens its full prescription.
      await tester.tap(find.text('Squat'));
      await tester.pumpAndSettle();
      expect(find.text('5 × 5 · 20 kg'), findsOneWidget);
      await tester.tap(find.text('Squat'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Log session'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.byKey(const Key('set-squat-0')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Edit log'), findsOneWidget);
      // Logged: each lift shows its sets against today's targets.
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('logged-session')), findsOneWidget);
      await tester.tap(find.text('Squat'));
      await tester.pumpAndSettle();
      expect(find.text('5 × 20'), findsWidgets);
      expect(find.text('5 × 5 · 22.5 kg'), findsNothing);
    },
  );

  testWidgets('log session swaps the workout of the day or makes it rest', (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed();
    await _pump(tester, database, anchor);

    await tester.tap(find.text('Log session'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Workout A'), findsOneWidget);

    await tester.tap(find.byKey(const Key('log-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('swap-workout')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Workout B'));
    await tester.pumpAndSettle();
    expect(find.text('Workout B'), findsOneWidget);
    expect(find.byKey(const Key('log-open-deadlift')), findsOneWidget);

    await tester.tap(find.byKey(const Key('log-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('swap-workout')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('swap-to-rest')));
    await tester.pumpAndSettle();
    expect(find.text('Rest'), findsOneWidget);

    // Rest can go back to the plan from the same button.
    await tester.tap(find.byKey(const Key('swap-workout')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('swap-reset')));
    await tester.pumpAndSettle();
    expect(find.text('Workout A'), findsOneWidget);
    expect(find.byKey(const Key('set-squat-0')), findsOneWidget);
  });

  testWidgets('the log opens one exercise and goes on to the next', (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed();
    await _pump(tester, database, anchor);
    await tester.tap(find.text('Log session'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('set-squat-0')), findsOneWidget);
    expect(find.byKey(const Key('set-bench-0')), findsNothing);

    for (var index = 0; index < 5; index++) {
      await tester.tap(find.byKey(Key('set-squat-$index')));
      await tester.pumpAndSettle();
    }
    // Squat is done: one line with what was lifted, and the next one open.
    expect(find.byKey(const Key('set-squat-0')), findsNothing);
    expect(find.byKey(const Key('log-card-squat')), findsNothing);
    expect(find.text('20 kg × 5, 5, 5, 5, 5'), findsOneWidget);

    await tester.tap(find.byKey(const Key('log-open-squat')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('set-squat-0')), findsOneWidget);
  });

  testWidgets('tapping another day of the week shows its plan', (tester) async {
    _usePhone(tester);
    final database = await _seed();
    await _pump(tester, database, anchor);
    expect(find.text('Workout A'), findsOneWidget);
    expect(find.byKey(const Key('home-train')), findsOneWidget);

    // Tuesday is a rest day.
    await tester.tap(find.byKey(const Key('week-day-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('other-day')), findsOneWidget);
    expect(find.text('Rest'), findsOneWidget);
    expect(find.byKey(const Key('home-train')), findsNothing);

    // Wednesday holds Workout B.
    await tester.tap(find.byKey(const Key('week-day-2')));
    await tester.pumpAndSettle();
    expect(find.text('Workout B'), findsOneWidget);
    expect(find.text('Deadlift'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('back-to-today')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('back-to-today')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('other-day')), findsNothing);
    expect(find.text('Workout A'), findsOneWidget);
    expect(find.byKey(const Key('home-train')), findsOneWidget);
  });

  testWidgets('a past day of the week can be logged from home', (tester) async {
    _usePhone(tester);
    final database = await _seed();
    final friday = addCalendarDays(anchor, 4);
    await _pump(tester, database, friday);

    // Wednesday is past: it offers its own log button.
    await tester.tap(find.byKey(const Key('week-day-2')));
    await tester.pumpAndSettle();
    expect(find.text('Workout B'), findsOneWidget);
    final button = find.byKey(const Key('log-day-2026-11-04'));
    expect(button, findsOneWidget);
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('past-day-note')), findsOneWidget);
    expect(find.text('Workout B'), findsOneWidget);
    // Train runs a past day too, its sets go on that day.
    expect(find.text('Train'), findsOneWidget);
  });

  testWidgets('a missed workout can be logged from the missed card', (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed();
    final repository = GymRepository(database);
    final monday = (await repository.loadLogForm(anchor))!;
    await repository.logSession(
      routineId: monday.routineId,
      loggedOn: anchor,
      workoutId: monday.workoutId,
      trainingSlotId: monday.trainingSlotId,
      lifts: [
        LoggedLift(exercise: Exercise.squat, weightKg: 20, reps: [5, 5, 5]),
      ],
    );
    final friday = addCalendarDays(anchor, 4);
    await _pump(tester, database, friday);

    // Wednesday passed without a log.
    final chip = find.byKey(const Key('missed-2026-11-04'));
    expect(chip, findsOneWidget);
    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('past-day-note')), findsOneWidget);
    expect(find.text('Workout B'), findsOneWidget);
  });

  testWidgets('the home calendar button opens the progress calendar', (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed();
    await _pump(tester, database, anchor);

    await tester.tap(find.byKey(const Key('home-calendar')));
    await tester.pumpAndSettle();
    expect(find.byType(SegmentedButton<int>), findsOneWidget);
    final segmented = tester.widget<SegmentedButton<int>>(
      find.byType(SegmentedButton<int>),
    );
    expect(segmented.selected, {3});
  });

  testWidgets("can't train today pushes the week to the next rest day", (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed();
    await _pump(tester, database, anchor);

    await tester.tap(find.byKey(const Key('cant-train-today')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('push-until-rest')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Rest day'), findsOneWidget);
    await _pump(tester, database, addCalendarDays(anchor, 1));
    expect(find.text('Workout A'), findsOneWidget);
  });

  testWidgets("can't train today moves the workout to a free day", (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed();
    await _pump(tester, database, anchor);

    await tester.tap(find.byKey(const Key('cant-train-today')));
    await tester.pumpAndSettle();
    final tuesday = addCalendarDays(anchor, 1);
    await tester.tap(find.byKey(Key('move-to-${formatIsoDate(tuesday)}')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Rest day'), findsOneWidget);
    await _pump(tester, database, tuesday);
    expect(find.text('Workout A'), findsOneWidget);
    // Wednesday keeps its own workout.
    await _pump(tester, database, addCalendarDays(anchor, 2));
    expect(find.text('Workout B'), findsOneWidget);
  });

  testWidgets("can't train today can skip and undo", (tester) async {
    _usePhone(tester);
    final database = await _seed();
    await _pump(tester, database, anchor);

    await tester.tap(find.byKey(const Key('cant-train-today')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('skip-today')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('skip-today')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('You skipped today.'), findsOneWidget);
    expect(find.text('Log session'), findsNothing);
    await tester.tap(find.byKey(const Key('undo-skip-today')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Log session'), findsOneWidget);
  });

  testWidgets('a rest day can skip to the next workout', (tester) async {
    _usePhone(tester);
    final database = await _seed();
    await _pump(tester, database, DateTime(2026, 11, 3));
    expect(find.text('Rest day'), findsOneWidget);
    // The next workout is there with its exercises.
    expect(find.text('Tomorrow · Wed 4'), findsOneWidget);
    expect(find.text('Workout B'), findsOneWidget);
    expect(find.text('Deadlift'), findsOneWidget);

    await tester.tap(find.byKey(const Key('pull-next-workout')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Workout B'), findsOneWidget);
    expect(find.text('Log session'), findsOneWidget);

    // The undo bar closes with its X.
    expect(find.text('Next workout moved to today.'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.byIcon(Icons.close),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Next workout moved to today.'), findsNothing);
  });

  testWidgets('a training day skips to the next workout with its own button', (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed();
    await _pump(tester, database, anchor);

    await _scrollTo(tester, find.text('Skip to next workout'), delta: 100);
    expect(find.text('Skip to next workout'), findsOneWidget);
    await _scrollTo(
      tester,
      find.byKey(const Key('cant-train-today')),
      delta: -100,
    );
    await tester.tap(find.byKey(const Key('cant-train-today')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Skip to next workout'),
      ),
      findsNothing,
    );
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('pull-next-instead')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pull-next-instead')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pull-next-confirm')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('Next workout moved to today.'), findsOneWidget);
  });

  testWidgets('the routine summary can skip today', (tester) async {
    _usePhone(tester);
    final database = await _seed();
    await _pump(tester, database, anchor);

    await openRoutines(tester);
    await tester.tap(find.text('StrongLifts').hitTestable());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('pull-next-instead')), findsOneWidget);
    await tester.tap(find.byKey(const Key('cant-train-today')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('skip-today')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('skip-today')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('You skipped today.'), findsOneWidget);
    expect(find.text('Skipped'), findsOneWidget);
    await tester.tap(find.byKey(const Key('undo-skip-today')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('You skipped today.'), findsNothing);
  });

  testWidgets('share asks whether to export the logs too', (tester) async {
    _usePhone(tester);
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final database = await _seed();
    await _pump(tester, database, anchor);

    await openRoutines(tester);
    await tester.tap(find.text('StrongLifts').hitTestable());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Share'));
    await tester.pumpAndSettle();
    expect(find.text('Routine only'), findsOneWidget);
    expect(find.text('Routine and logs'), findsOneWidget);
    await tester.tap(find.byKey(const Key('export-routine-logs')));
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Routine and logs copied.'), findsOneWidget);
    expect(copied, contains('"history"'));
  });

  testWidgets('the plan tab can bring the next workout forward', (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed();
    await _pump(tester, database, DateTime(2026, 11, 3));

    await openRoutines(tester);
    await tester.tap(find.text('StrongLifts').hitTestable());
    await tester.pumpAndSettle();
    await openRoutineView(tester, 1);

    expect(find.byKey(const Key('today-options')), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('today-options')),
        matching: find.byKey(const Key('pull-next-workout')),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('today-options')),
        matching: find.byKey(const Key('cant-train-today')),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a weekly routine can start its week on Wednesday', (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed();
    await GymRepository(database).createRoutine('Week');
    await _pump(tester, database, anchor);

    await openRoutines(tester);
    await tester.tap(find.text('Week').hitTestable());
    await tester.pumpAndSettle();
    await openRoutineView(tester, 2);

    await _scrollTo(tester, find.byKey(const Key('week-start')), delta: 100);
    await tester.ensureVisible(find.byKey(const Key('week-start')));
    await tester.pumpAndSettle();
    expect(find.text('Starts on Monday'), findsOneWidget);
    await tester.tap(find.byKey(const Key('week-start')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('week-start-3')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Starts on Wednesday'), findsOneWidget);
    expect(
      tester.getTopLeft(find.byKey(const Key('day-3'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const Key('day-1'))).dy),
    );
  });

  testWidgets('home says rest inside the plan and nothing after it', (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed();
    await _pump(tester, database, DateTime(2026, 11, 3));
    expect(find.textContaining('StrongLifts'), findsOneWidget);
    expect(find.text('Rest day'), findsOneWidget);
    expect(find.text('Workout A'), findsNothing);

    await _pump(tester, database, addCalendarDays(anchor, templateLengthDays));
    expect(find.text('StrongLifts'), findsOneWidget);
    expect(find.text('This plan has no session today.'), findsOneWidget);
  });

  testWidgets('a routine shows every day and today opens the log', (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed();
    await _pump(tester, database, anchor);

    await openRoutines(tester);
    await tester.tap(find.text('StrongLifts').hitTestable());
    await tester.pumpAndSettle();

    await openRoutineView(tester, 1);
    expect(find.byKey(const Key('day-1')), findsNothing);
    expect(find.text('This week'), findsNWidgets(2));
    expect(
      find.text('Today is Workout A. Tap a day to see the workout.'),
      findsOneWidget,
    );
    expect(find.text('A'), findsWidgets);
    expect(find.text('B'), findsWidgets);
    await tester.scrollUntilVisible(
      find.byKey(const Key('calendar-next-month')),
      300,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('plan-list')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.byKey(const Key('calendar-next-month')));
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsOneWidget);
    await tester.tap(find.byKey(const Key('calendar-next-month')));
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.byKey(const Key('plan-grid-2026-12-31')), findsOneWidget);
    await tester.tap(find.byKey(const Key('calendar-today')));
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsOneWidget);

    expect(
      find.descendant(
        of: find.byKey(const Key('plan-2026-11-03')),
        matching: find.text('Log session'),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('plan-2026-11-02')),
        matching: find.text('Log session'),
      ),
      findsOneWidget,
    );

    await _openPlanDay(tester, '2026-11-04');
    expect(find.widgetWithText(AppBar, 'Day'), findsOneWidget);
    expect(find.text('Workout B').hitTestable(), findsOneWidget);
    expect(find.text('Deadlift').hitTestable(), findsOneWidget);
    expect(find.text('5 × 5 · 40 kg').hitTestable(), findsOneWidget);
    expect(find.text('Log session').hitTestable(), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await _openPlanDay(tester, '2026-11-03');
    expect(find.widgetWithText(AppBar, 'Day'), findsOneWidget);
    expect(find.text('Rest').hitTestable(), findsOneWidget);
    expect(find.text('Log session').hitTestable(), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await _openPlanDay(tester, '2026-11-02');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.widgetWithText(AppBar, 'Day'), findsOneWidget);
    expect(find.text('Workout A').hitTestable(), findsOneWidget);
    expect(find.text('Monday, November 2, 2026').hitTestable(), findsOneWidget);
    expect(find.text('Squat').hitTestable(), findsOneWidget);
    expect(find.text('Bench Press').hitTestable(), findsOneWidget);
    expect(find.text('5 × 5 · 20 kg').hitTestable(), findsNWidgets(2));
    expect(find.text('5 × 5 · 30 kg').hitTestable(), findsOneWidget);
    expect(find.text('Deadlift').hitTestable(), findsNothing);
    await tester.tap(find.text('Log session').hitTestable());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.textContaining('Log session · '), findsOneWidget);
    expect(find.text('Squat').hitTestable(), findsOneWidget);
    expect(find.text('Bench Press').hitTestable(), findsOneWidget);
    await tester.ensureVisible(find.text('Barbell Row').last);
    await tester.pump();
    expect(find.text('Barbell Row').hitTestable(), findsOneWidget);
    expect(find.text('Deadlift').hitTestable(), findsNothing);
    expect(find.byKey(const Key('set-squat-0')), findsOneWidget);
  });

  testWidgets('add exercise filters muscle groups and cardio', (tester) async {
    _usePhone(tester);
    await tester.pumpWidget(GymApp(clock: () => DateTime(2026, 11, 2)));
    await tester.pumpAndSettle();

    await openRoutines(tester);
    await tester.tap(find.byTooltip('Create routine'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Empty routine'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Mixed');
    await tester.tap(find.widgetWithText(TextButton, 'Create'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await _scrollTo(tester, find.byKey(const Key('day-1')));
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('day-1')),
        matching: find.byTooltip('Choose a workout'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('New workout'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.widgetWithText(OutlinedButton, 'Add exercise'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('muscle-all')), findsOneWidget);
    expect(find.text('Bench Press'), findsWidgets);
    expect(find.text('Barbell · Chest'), findsWidgets);

    await tester.tap(find.byKey(const Key('muscle-legs')));
    await tester.pump();
    // Also suggested on the workout under the picker.
    expect(find.text('Squat'), findsWidgets);
    expect(find.text('Front Squat'), findsOneWidget);
    expect(find.text('Barbell · Chest'), findsNothing);
    expect(find.text('Jogging'), findsNothing);

    await tester.tap(find.byKey(const Key('muscle-cardio')));
    await tester.pump();
    expect(find.text('Jogging'), findsOneWidget);
    expect(find.text('Sprinting'), findsOneWidget);
    expect(find.text('Front Squat'), findsNothing);
    await tester.tap(find.byKey(const Key('exercise-jogging')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('jogging-duration')));
    await tester.pumpAndSettle();
    await _chooseDuration(tester, minutes: 30, seconds: 0);
    await tester.enterText(_field('Speed (km/h)'), '9');
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Sets'), findsNothing);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Add exercise'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('muscle-cardio')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('exercise-sprinting')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Warm-up'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pump();
    expect(find.text('Enter a duration for every interval.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('sprint-duration-0')));
    await tester.pumpAndSettle();
    await _chooseDuration(tester, minutes: 0, seconds: 5);
    await tester.enterText(find.byKey(const Key('sprint-speed-0')), '8');
    await tester.tap(find.text('Add interval'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('sprint-duration-1')));
    await tester.pumpAndSettle();
    await _chooseDuration(tester, minutes: 0, seconds: 5);
    await tester.enterText(find.byKey(const Key('sprint-speed-1')), '14');
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Warm-up · 8 km/h · 5 s'), findsOneWidget);
    expect(find.text('Interval 2 · 14 km/h · 5 s'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    // First routine ever: the tips open over Home.
    await tester.tap(find.byKey(const Key('home-tip-skip')));
    await tester.pumpAndSettle();
    expect(find.text('30 min · 9 km/h'), findsOneWidget);
    expect(find.text('Warm-up · 8 km/h · 5 s'), findsOneWidget);
    expect(find.text('Interval 2 · 14 km/h · 5 s'), findsOneWidget);

    await tester.tap(find.text('Log session'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Duration'), findsOneWidget);
    expect(find.text('Speed (km/h)'), findsWidgets);
    await tester.ensureVisible(find.byKey(const Key('log-open-sprinting')));
    await tester.tap(find.byKey(const Key('log-open-sprinting')));
    await tester.pumpAndSettle();
    expect(find.text('Warm-up · 8 km/h · 5 s'), findsOneWidget);
    expect(find.text('Interval 2 · 14 km/h · 5 s'), findsOneWidget);
    expect(find.text('Weight (kg)'), findsNothing);
    expect(find.text('Sec'), findsNothing);
    expect(find.text('Min'), findsNothing);
    await tester.ensureVisible(find.text('Start'));
    await tester.tap(find.text('Start').hitTestable());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Start').hitTestable());
    await tester.pump();
    expect(find.text('Get ready'), findsOneWidget);
    expect(find.text('1/2'), findsOneWidget);
    expect(find.text('8 km/h'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('Get ready'), findsNothing);
    expect(find.text('Warm-up'), findsOneWidget);
    expect(find.text('1/2'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('2/2'), findsOneWidget);
    expect(find.text('14 km/h'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Sprint complete.'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Edit log'), findsOneWidget);
  });

  testWidgets('a new lift needs a target weight and the routine charts it', (
    tester,
  ) async {
    _usePhone(tester);
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = GymRepository(database);
    final id = await repository.createRoutine('Push');
    await repository.setCurrentRoutine(id);
    await repository.createWorkout(
      routineId: id,
      name: 'Heavy',
      linkWeekday: DateTime.monday,
    );
    await _pump(tester, database, DateTime(2026, 11, 2));

    await openRoutines(tester);
    await tester.tap(find.text('Push').hitTestable());
    await tester.pumpAndSettle();
    await openRoutineView(tester, 2);
    await _scrollTo(tester, find.byTooltip('Edit workout'), delta: 100);
    await tester.ensureVisible(find.byTooltip('Edit workout'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit workout'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.widgetWithText(OutlinedButton, 'Add exercise'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('exercise-bench_press')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pump();
    expect(find.text('Enter a weight.'), findsOneWidget);

    await tester.enterText(_field('Weight (kg)'), '60');
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('5 × 5 · 60 kg'), findsOneWidget);
    expect(find.text('Rest between sets'), findsOneWidget);
    expect(find.text('Rest between exercises'), findsOneWidget);
    expect(find.byKey(const Key('planned-set-bench_press-0')), findsNothing);

    // The capsule opens to show every set.
    await tester.tap(find.text('5 × 5 · 60 kg'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('planned-set-bench_press-4')), findsOneWidget);

    // One set becomes a rep range.
    await tester.ensureVisible(
      find.byKey(const Key('planned-set-bench_press-4')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('planned-set-bench_press-4')));
    await tester.pumpAndSettle();
    expect(_field('Weight (kg)'), findsOneWidget);
    await tester.enterText(_field('Weight (kg)'), '62.5');
    await tester.tap(find.byKey(const Key('planned-set-range')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('planned-set-reps-max')), '8');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('5 × 5/5/5/5/5–8 · 60–62.5 kg'), findsOneWidget);

    // A warm-up goes first, at half the weight, in its own colour.
    final warmup = find.byKey(const Key('add-warmup-bench_press'));
    await tester.ensureVisible(warmup);
    await tester.pumpAndSettle();
    await tester.tap(warmup);
    await tester.pumpAndSettle();
    expect(find.text('1 warm-up'), findsOneWidget);
    expect(find.text('30 kg'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('routine-progress')));
    await tester.pumpAndSettle();
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('No sessions yet'), findsOneWidget);
    await tester.tap(find.text('Bench Press'));
    await tester.pumpAndSettle();
    expect(find.text('No sessions logged yet.'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await openTab(tester, '');
    await _scrollTo(tester, find.text('Log session'), delta: 100);
    await tester.ensureVisible(find.text('Log session'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log session'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    // Set 0 is the warm-up; log the first working set.
    await tester.tap(find.byKey(const Key('set-bench_press-1')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await openRoutines(tester);
    await tester.tap(find.text('Push').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('routine-progress')));
    await tester.pumpAndSettle();
    expect(find.text('60 kg'), findsOneWidget);
    await tester.tap(find.text('Bench Press'));
    await tester.pumpAndSettle();
    expect(find.text('Monday, November 2, 2026 · 60 kg'), findsOneWidget);
  });

  testWidgets('autopilot rests after a set and can add time', (tester) async {
    _usePhone(tester);
    final database = await _seed();
    final repository = GymRepository(database);
    final routine = (await repository.listRoutines()).single;
    await repository.setRestSeconds(routine.id, 3);
    await _pump(tester, database, anchor);

    await tester.tap(find.text('Train'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('autopilot-start')));
    await tester.pump();
    expect(find.text('Set 1 of 5'), findsOneWidget);
    expect(find.text('Set done'), findsOneWidget);
    await tester.tap(find.text('Set done'));
    await tester.pump();
    expect(find.text('Rest'), findsOneWidget);
    expect(find.text('+10 s'), findsOneWidget);
    expect(find.text('+30 s'), findsOneWidget);
    await tapTrainMenu(tester, 'rest-plus-5');
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Set 1 of 5'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(find.text('Set 2 of 5'), findsOneWidget);
  });
}

Future<void> _openPlanDay(WidgetTester tester, String iso) async {
  final scrollable = find
      .descendant(
        of: find.byKey(const Key('plan-list')),
        matching: find.byType(Scrollable),
      )
      .first;
  tester.state<ScrollableState>(scrollable).position.jumpTo(0);
  await tester.pump();
  final day = find.byKey(Key('plan-$iso'));
  await tester.scrollUntilVisible(day, 250, scrollable: scrollable);
  await tester.ensureVisible(day);
  await tester.pumpAndSettle();
  await tester.tap(day.hitTestable());
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _scrollTo(
  WidgetTester tester,
  Finder finder, {
  double delta = 300,
}) {
  return tester.scrollUntilVisible(
    finder,
    delta,
    scrollable: find.byType(Scrollable).last,
  );
}

Future<void> _chooseDuration(
  WidgetTester tester, {
  required int minutes,
  required int seconds,
}) async {
  tester
      .widget<CupertinoPicker>(find.byKey(const Key('duration-minutes')))
      .onSelectedItemChanged!(minutes);
  await tester.pump();
  tester
      .widget<CupertinoPicker>(find.byKey(const Key('duration-seconds')))
      .onSelectedItemChanged!(seconds ~/ 5);
  await tester.pump();
  await tester.tap(find.byKey(const Key('duration-save')));
  await tester.pumpAndSettle();
}

Finder _field(String label) {
  return find.byWidgetPredicate(
    (widget) => widget is TextField && widget.decoration?.labelText == label,
  );
}

Future<AppDatabase> _seed() async {
  final database = AppDatabase.memory();
  addTearDown(database.close);
  await GymRepository(database).createFromTemplate(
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
