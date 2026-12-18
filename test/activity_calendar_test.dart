import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/routine_kind.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  void usePhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<(AppDatabase, int)> seed() async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = GymRepository(database);
    final id = await repository.createRoutine(
      'Mine',
      kind: RoutineKind.staticWeek,
    );
    for (final (name, weekday) in [
      ('A', DateTime.monday),
      ('B', DateTime.wednesday),
      ('C', DateTime.friday),
    ]) {
      final workout = await repository.createWorkout(
        routineId: id,
        name: name,
        linkWeekday: weekday,
      );
      await repository.addExercise(
        workoutId: workout,
        exercise: Exercise.squat,
        targetWeightKg: 60,
      );
    }
    await repository.setCurrentRoutine(id);
    return (database, id);
  }

  testWidgets('the calendar card logs, edits and opens the chosen day', (
    tester,
  ) async {
    usePhone(tester);
    final (database, routine) = await seed();
    final repository = GymRepository(database);
    final monday = await repository.loadDay(routine, DateTime(2026, 12, 7));
    await repository.logSession(
      routineId: routine,
      loggedOn: DateTime(2026, 12, 7),
      workoutId: (monday as TodayWorkout).workoutId,
      lifts: const [
        LoggedLift(exercise: Exercise.squat, weightKg: 60, reps: [5, 5, 5]),
      ],
    );
    // Thursday 10 December 2026.
    await tester.pumpWidget(
      GymApp(database: database, clock: () => DateTime(2026, 12, 10)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open calendar'));
    await tester.pumpAndSettle();

    // Today is a rest day: no log button, only the day.
    expect(find.byKey(const Key('calendar-selected-day')), findsOneWidget);
    expect(find.text('Rest day'), findsOneWidget);
    expect(find.byKey(const Key('calendar-log-2026-12-10')), findsNothing);
    expect(find.text('1 workout logged'), findsOneWidget);

    // Monday was logged: edit its log.
    await tester.tap(find.byKey(const Key('activity-day-2026-12-07')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('calendar-selected-title')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('calendar-selected-day')),
        matching: find.text('Logged'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('calendar-log-2026-12-07')),
        matching: find.text('Edit log'),
      ),
      findsOneWidget,
    );

    // Wednesday's B was missed: it can still be logged.
    await tester.tap(find.byKey(const Key('activity-day-2026-12-09')));
    await tester.pumpAndSettle();
    expect(find.text('Not logged'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('calendar-log-2026-12-09')),
        matching: find.text('Log session'),
      ),
      findsOneWidget,
    );

    // Friday is ahead: planned, opens the day only.
    await tester.tap(find.byKey(const Key('activity-day-2026-12-11')));
    await tester.pumpAndSettle();
    expect(find.text('Planned'), findsWidgets);
    expect(find.byKey(const Key('calendar-log-2026-12-11')), findsNothing);
    await tester.tap(find.byKey(const Key('calendar-open-2026-12-11')));
    await tester.pumpAndSettle();
    expect(find.text('Day'), findsWidgets);
  });

  testWidgets('the menu shows the app logo', (tester) async {
    usePhone(tester);
    final (database, _) = await seed();
    await tester.pumpWidget(
      GymApp(database: database, clock: () => DateTime(2026, 12, 10)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('drawer-logo')), findsOneWidget);
  });
}
