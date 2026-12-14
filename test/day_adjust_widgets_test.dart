import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/routine_kind.dart';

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
}
