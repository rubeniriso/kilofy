import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/routine_kind.dart';
import 'package:gym_app/widgets/strength_set_row.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  // Monday 7 December 2026.
  final monday = DateTime(2026, 12, 7);

  void usePhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> pump(WidgetTester tester, AppDatabase database) async {
    await tester.pumpWidget(GymApp(database: database, clock: () => monday));
    await tester.pumpAndSettle();
  }

  Future<AppDatabase> seed(RoutineKind kind) async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = GymRepository(database);
    final id = await repository.createRoutine('Mine', kind: kind);
    for (final (name, weekday) in [
      ('A', DateTime.monday),
      ('B', DateTime.wednesday),
      ('C', DateTime.friday),
    ]) {
      final workout = await repository.createWorkout(
        routineId: id,
        name: name,
        linkWeekday: kind == RoutineKind.staticWeek ? weekday : null,
      );
      await repository.addExercise(
        workoutId: workout,
        exercise: Exercise.squat,
        targetWeightKg: 60,
      );
    }
    await repository.setCurrentRoutine(id);
    return database;
  }

  Future<void> openPlan(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Routines'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mine').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plan'));
    await tester.pumpAndSettle();
  }

  testWidgets('this week drags a day and resets the week', (tester) async {
    usePhone(tester);
    final database = await seed(RoutineKind.staticWeek);
    await pump(tester, database);
    await openPlan(tester);

    await tester.tap(find.byKey(const Key('plan-view-week')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('week-day-2026-12-07')), findsOneWidget);
    expect(find.byKey(const Key('reset-week')), findsNothing);

    // Drag Wednesday (B) onto Tuesday.
    final handle = find.byKey(const Key('week-drag-2026-12-09'));
    await tester.ensureVisible(handle);
    await tester.pumpAndSettle();
    final tuesday = tester.getCenter(
      find.byKey(const Key('week-day-2026-12-08')),
    );
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 100));
    final target = tuesday - tester.getCenter(handle) - const Offset(0, 20);
    for (var step = 0; step < 10; step++) {
      await gesture.moveBy(target / 10);
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const Key('week-day-2026-12-08')),
        matching: find.text('B'),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('From Wednesday 9'), findsOneWidget);
    expect(find.textContaining('Moved to Tuesday 8'), findsOneWidget);

    // Next week is untouched.
    await tester.ensureVisible(find.byKey(const Key('week-next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('week-next')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('week-day-2026-12-16')),
        matching: find.text('B'),
      ),
      findsOneWidget,
    );
    await tester.ensureVisible(find.byKey(const Key('week-prev')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('week-prev')));
    await tester.pumpAndSettle();

    ScaffoldMessenger.of(tester.element(find.byKey(const Key('reset-week'))))
        .removeCurrentSnackBar();
    await tester.ensureVisible(find.byKey(const Key('reset-week')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('reset-week')));
    await tester.pumpAndSettle();
    expect(find.textContaining('From Wednesday 9'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('week-day-2026-12-09')),
        matching: find.text('B'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a dynamic routine skips and resets its upcoming workouts', (
    tester,
  ) async {
    usePhone(tester);
    final database = await seed(RoutineKind.dynamicDay);
    await pump(tester, database);
    await openPlan(tester);

    final skip = find.byKey(const Key('upcoming-skip'));
    await tester.ensureVisible(skip);
    await tester.pumpAndSettle();
    expect(find.text('Skip A'), findsOneWidget);
    expect(find.byKey(const Key('upcoming-reset')), findsNothing);
    await tester.tap(skip);
    await tester.pumpAndSettle();
    expect(find.text('Skip B'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('upcoming-0')),
        matching: find.text('B'),
      ),
      findsOneWidget,
    );

    ScaffoldMessenger.of(
      tester.element(find.byKey(const Key('upcoming-reset'))),
    ).removeCurrentSnackBar();
    await tester.ensureVisible(find.byKey(const Key('upcoming-reset')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('upcoming-reset')));
    await tester.pumpAndSettle();
    expect(find.text('Skip A'), findsOneWidget);
  });

  testWidgets('home of a dynamic routine can rest today and undo', (
    tester,
  ) async {
    usePhone(tester);
    final database = await seed(RoutineKind.dynamicDay);
    await pump(tester, database);

    expect(find.text('Skip A'), findsOneWidget);
    await tester.tap(find.byKey(const Key('dynamic-rest')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      find.text('Rest today. The workout waits for the next day.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('dynamic-rest')), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dynamic-rest')), findsOneWidget);

    await tester.tap(find.byKey(const Key('dynamic-skip')));
    await tester.pumpAndSettle();
    expect(find.text('Skip B'), findsOneWidget);
  });

  Future<void> dragTo(WidgetTester tester, Finder from, Finder to) async {
    final start = tester.getCenter(from);
    final delta = tester.getCenter(to) - start;
    final gesture = await tester.startGesture(start);
    await tester.pump(const Duration(milliseconds: 700));
    for (var step = 0; step < 10; step++) {
      await gesture.moveBy(delta / 10);
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();
  }

  Finder cell(String iso) => find.byKey(Key('plan-grid-$iso'));

  Finder labelIn(String iso, String text) =>
      find.descendant(of: cell(iso), matching: find.text(text));

  testWidgets('the plan calendar moves a day by dragging it', (tester) async {
    usePhone(tester);
    final database = await seed(RoutineKind.staticWeek);
    await pump(tester, database);
    await openPlan(tester);

    await tester.ensureVisible(cell('2026-12-12'));
    await tester.pumpAndSettle();
    final friday = labelIn('2026-12-11', 'C');
    expect(friday, findsOneWidget);
    expect(labelIn('2026-12-12', 'C'), findsNothing);

    // Friday onto Saturday, a rest day.
    await dragTo(tester, cell('2026-12-11'), cell('2026-12-12'));
    expect(labelIn('2026-12-12', 'C'), findsOneWidget);
    expect(labelIn('2026-12-11', 'C'), findsNothing);
    // The next week keeps the plan.
    expect(labelIn('2026-12-18', 'C'), findsOneWidget);

    // Wednesday onto Saturday swaps them.
    await dragTo(tester, cell('2026-12-09'), cell('2026-12-12'));
    expect(labelIn('2026-12-12', 'B'), findsOneWidget);
    expect(labelIn('2026-12-09', 'C'), findsOneWidget);
  });

  testWidgets('the week on Home moves a day by dragging it', (tester) async {
    usePhone(tester);
    final database = await seed(RoutineKind.staticWeek);
    await pump(tester, database);
    Finder day(int index) => find.byKey(Key('week-day-$index'));
    Finder label(int index, String text) =>
        find.descendant(of: day(index), matching: find.text(text));

    // Friday onto Saturday, a rest day.
    await dragTo(tester, day(4), day(5));
    expect(label(4, 'C'), findsNothing);
    expect(label(5, 'C'), findsOneWidget);
    // Wednesday onto Saturday swaps them.
    await dragTo(tester, day(2), day(5));
    expect(label(2, 'C'), findsOneWidget);
    expect(label(5, 'B'), findsOneWidget);
    await tester.tap(find.text('Undo').last);
    await tester.pumpAndSettle();
    expect(label(2, 'B'), findsOneWidget);
    expect(label(5, 'C'), findsOneWidget);
    // A tap still opens the day.
    await tester.tap(day(5));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('other-day')), findsOneWidget);
  });

  testWidgets('the activity calendar drags a missed day to today and a '
      'logged one to the day it was done', (tester) async {
    usePhone(tester);
    final database = await seed(RoutineKind.staticWeek);
    final repository = GymRepository(database);
    final routine = (await repository.currentRoutineId())!;
    final monday = await repository.loadDay(routine, DateTime(2026, 12, 7));
    await repository.logSession(
      routineId: routine,
      loggedOn: DateTime(2026, 12, 7),
      workoutId: (monday as TodayWorkout).workoutId,
      lifts: const [
        LoggedLift(exercise: Exercise.squat, weightKg: 60, reps: [5, 5, 5]),
      ],
    );
    // Thursday 10: Wednesday's B was missed.
    await tester.pumpWidget(
      GymApp(database: database, clock: () => DateTime(2026, 12, 10)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open calendar'));
    await tester.pumpAndSettle();

    Finder day(String iso) => find.byKey(Key('activity-day-$iso'));
    // The missed workout shows on its day.
    expect(
      find.descendant(of: day('2026-12-09'), matching: find.text('B')),
      findsOneWidget,
    );
    await dragTo(tester, day('2026-12-09'), day('2026-12-10'));
    var today = await repository.loadDay(routine, DateTime(2026, 12, 10));
    expect((today as TodayWorkout).workoutName, 'B');
    expect(
      await repository.loadDay(routine, DateTime(2026, 12, 9)),
      isA<TodayRest>(),
    );

    // Monday's logged A was really done on Tuesday.
    await dragTo(tester, day('2026-12-07'), day('2026-12-08'));
    final tuesday = await repository.loadDay(routine, DateTime(2026, 12, 8));
    expect((tuesday as TodayWorkout).logged, isTrue);
    expect(
      await repository.loadDay(routine, DateTime(2026, 12, 7)),
      isA<TodayRest>(),
    );
    // A logged workout can't go into the future.
    await dragTo(tester, day('2026-12-08'), day('2026-12-12'));
    expect(
      await repository.loadDay(routine, DateTime(2026, 12, 12)),
      isA<TodayRest>(),
    );
    today = await repository.loadDay(routine, DateTime(2026, 12, 10));
    expect((today as TodayWorkout).logged, isFalse);
  });

  testWidgets('a past day can be trained, moved, and the plan offset', (
    tester,
  ) async {
    usePhone(tester);
    final database = await seed(RoutineKind.staticWeek);
    // Thursday 10: Wednesday's B is in the past.
    await tester.pumpWidget(
      GymApp(database: database, clock: () => DateTime(2026, 12, 10)),
    );
    await tester.pumpAndSettle();
    await openPlan(tester);

    await tester.ensureVisible(cell('2026-12-09'));
    await tester.pumpAndSettle();
    await tester.tap(cell('2026-12-09'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('train-day-2026-12-09')), findsOneWidget);
    expect(find.byKey(const Key('move-day-2026-12-09')), findsOneWidget);

    // Train opens on Wednesday's workout.
    await tester.tap(find.byKey(const Key('train-day-2026-12-09')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('overview-day')), findsOneWidget);
    expect(find.byKey(const Key('autopilot-start')), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Wednesday's B moves to Saturday; Friday keeps C.
    await tester.tap(find.byKey(const Key('move-day-2026-12-09')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('move-day-to-2026-12-12')));
    await tester.pumpAndSettle();
    final repository = GymRepository(database);
    final routine = (await repository.currentRoutineId())!;
    final saturday = await repository.loadDay(routine, DateTime(2026, 12, 12));
    expect(saturday, isA<TodayWorkout>());
    expect((saturday as TodayWorkout).workoutName, 'B');
    final friday = await repository.loadDay(routine, DateTime(2026, 12, 11));
    expect((friday as TodayWorkout).workoutName, 'C');
    await tester.pageBack();
    await tester.pumpAndSettle();

    // One day later from today.
    // The month calendar takes vertical swipes: jump to the top instead.
    tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byKey(const Key('plan-list')),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position
        .jumpTo(0);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('routine-offset')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('offset-none')), findsOneWidget);
    await tester.tap(find.byKey(const Key('offset-add')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('offset-none')), findsNothing);
    final offsets = await repository.routineOffsets(routine);
    expect([for (final offset in offsets) offset.days], [1]);
    await tester.tap(find.byKey(Key('offset-remove-${offsets.single.id}')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('offset-none')), findsOneWidget);
  });

  testWidgets('log sets move by dragging and undo greys out when empty', (
    tester,
  ) async {
    usePhone(tester);
    final database = await seed(RoutineKind.staticWeek);
    await pump(tester, database);
    await tester.tap(find.text('Log session'));
    await tester.pumpAndSettle();

    IconButton undo() =>
        tester.widget<IconButton>(find.byKey(const Key('log-undo')));
    expect(undo().onPressed, isNull);

    SetPill pill(int index) =>
        tester.widget<SetPill>(find.byKey(Key('set-squat-$index')));
    await tester.tap(find.byKey(const Key('set-squat-2')));
    await tester.pumpAndSettle();
    expect(pill(2).done, isTrue);
    expect(pill(0).done, isFalse);

    await dragTo(
      tester,
      find.byKey(const Key('set-squat-2')),
      find.byKey(const Key('set-squat-0')),
    );
    expect(pill(0).done, isTrue);
    expect(pill(1).done, isFalse);
    expect(pill(2).done, isFalse);
    expect(undo().onPressed, isNotNull);

    await tester.tap(find.byKey(const Key('log-undo')));
    await tester.pumpAndSettle();
    expect(pill(2).done, isTrue);
    expect(pill(0).done, isFalse);
  });
}
