import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/program_templates.dart';

void main() {
  Future<({GymRepository repository, int routine})> open(
    WidgetTester tester,
    String Function(int routine, int workout) location,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = GymRepository(database);
    await repository.loadCatalog();
    final routine = await repository.createProgram(
      ProgramTemplate.upperLower,
      name: 'Upper / Lower',
      weightsKg: {for (final e in ProgramTemplate.upperLower.inputs) e: 50},
    );
    await repository.setCurrentRoutine(routine);
    final details = await repository.routineDetails(routine);
    await tester.pumpWidget(
      GymApp(database: database, clock: () => DateTime(2026, 12, 7)),
    );
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .go(location(routine, details.workouts.first.id));
    await tester.pumpAndSettle();
    return (repository: repository, routine: routine);
  }

  testWidgets('weights only lists the exercises with their own increment', (
    tester,
  ) async {
    await open(tester, (_, _) => '/weights');
    final other = find.byKey(const Key('increment-other'));
    await tester.scrollUntilVisible(
      other,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(other);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('increment-default')), findsOneWidget);
    expect(find.byKey(const Key('increment-bench_press')), findsNothing);

    await tester.tap(other);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('exercise-bench_press')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('increment-bench_press')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a workout is renamed from its bar and loses an exercise', (
    tester,
  ) async {
    await open(
      tester,
      (routine, workout) => '/routines/$routine/workouts/$workout',
    );
    await tester.tap(find.byKey(const Key('workout-rename')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('workout-name')), 'Heavy day');
    await tester.tap(find.byKey(const Key('workout-name-save')));
    await tester.pumpAndSettle();
    expect(find.text('Heavy day'), findsOneWidget);

    expect(find.text('Bench Press'), findsOneWidget);
    await tester.tap(find.byKey(const Key('exercise-menu-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('exercise-remove-0')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('exercise-capsule-bench_press')), findsNothing);
  });
}
