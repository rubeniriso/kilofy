import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/data/stats_queries.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/plates.dart';
import 'package:gym_app/domain/template_file.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('plates', () {
    test('100 kg is 20 + 15 + 5 per side', () {
      final load = loadBar(100);
      expect(load.perSide, [25, 15]);
      // With no 25s it uses 20 + 15 + 5.
      // One pair of each plate and no 25s: 20 + 15 + 5.
      final no25 = loadBar(
        100,
        plates: const [20, 15, 10, 5, 2.5, 1.25],
        counts: {20.0: 1, 15.0: 1, 10.0: 1, 5.0: 1, 2.5: 1, 1.25: 1},
      );
      expect(no25.perSide, [20, 15, 5]);
      expect(no25.exact, isTrue);
    });

    test('a weight under the bar needs no plates', () {
      final load = loadBar(15);
      expect(load.perSide, isEmpty);
      expect(load.belowBar, isTrue);
      expect(loadBar(20).exact, isTrue);
    });

    test('an impossible weight gives the closest load', () {
      final load = loadBar(101);
      expect(load.exact, isFalse);
      expect(load.totalKg, 100);
    });

    test('limited plates still find the closest load', () {
      final load = loadBar(
        100,
        plates: const [20, 10, 5],
        counts: {20.0: 1, 10.0: 1, 5.0: 1},
      );
      expect(load.perSide, [20, 10, 5]);
      expect(load.totalKg, 90);
    });
  });

  Future<GymRepository> open() async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    return GymRepository(database);
  }

  Future<({int routine, int workout})> routine(
    GymRepository repository,
    String name, {
    int reps = 5,
  }) async {
    final id = await repository.createRoutine(name);
    final workout = await repository.createWorkout(
      routineId: id,
      name: 'A $name',
      linkWeekday: DateTime.monday,
    );
    await repository.addExercise(
      workoutId: workout,
      exercise: Exercise.squat,
      reps: reps,
      targetWeightKg: 60,
    );
    return (routine: id, workout: workout);
  }

  test('fixed notes stay on the workout, session notes on the day', () async {
    final repository = await open();
    final ids = await routine(repository, 'Week');
    await repository.setExerciseNote(
      workoutId: ids.workout,
      exercise: Exercise.squat,
      note: '  Rack on hole 12 ',
    );
    final details = await repository.workoutDetails(ids.workout);
    expect(details.exercises.single.note, 'Rack on hole 12');

    final day = DateTime(2026, 12, 7);
    await repository.setSessionNote(
      routineId: ids.routine,
      day: day,
      note: 'Slept badly',
    );
    await repository.setSessionNote(
      routineId: ids.routine,
      day: day,
      exercise: Exercise.squat,
      note: 'Knees out',
    );
    expect(await repository.sessionNotes(ids.routine, day), {
      '': 'Slept badly',
      'squat': 'Knees out',
    });
    await repository.setSessionNote(
      routineId: ids.routine,
      day: day,
      note: ' ',
    );
    expect((await repository.sessionNotes(ids.routine, day)).keys, ['squat']);

    // Export with history and import keep both kinds of note.
    await repository.logSession(
      routineId: ids.routine,
      loggedOn: day,
      workoutId: ids.workout,
      lifts: const [
        LoggedLift(exercise: Exercise.squat, weightKg: 60, reps: [5]),
      ],
    );
    final text = await repository.exportRoutine(ids.routine, withLogs: true);
    expect(decodeTemplate(text).history!.notes.single.body, 'Knees out');
    final other = await open();
    final imported = await other.importRoutine(text);
    final workout = (await other.routineDetails(imported)).workouts.single;
    expect(
      (await other.workoutDetails(workout.id)).exercises.single.note,
      'Rack on hole 12',
    );
    expect(await other.sessionNotes(imported, day), {'squat': 'Knees out'});
  });

  test('last time looks at every routine with the same rep target', () async {
    final repository = await open();
    final five = await routine(repository, 'Five');
    final eight = await routine(repository, 'Eight', reps: 8);
    await repository.logSession(
      routineId: five.routine,
      loggedOn: DateTime(2026, 12, 1),
      workoutId: five.workout,
      lifts: const [
        LoggedLift(
          exercise: Exercise.squat,
          weightKg: 95,
          reps: [5, 5],
          targetReps: 5,
        ),
      ],
    );
    await repository.logSession(
      routineId: eight.routine,
      loggedOn: DateTime(2026, 12, 3),
      workoutId: eight.workout,
      lifts: const [
        LoggedLift(
          exercise: Exercise.squat,
          weightKg: 80,
          reps: [8, 8, 7],
          targetReps: 8,
        ),
      ],
    );
    await repository.setSessionNote(
      routineId: eight.routine,
      day: DateTime(2026, 12, 3),
      exercise: Exercise.squat,
      note: 'Heavy',
    );
    final before = DateTime(2026, 12, 7);
    final fives = await repository.lastTime(
      Exercise.squat,
      targetReps: 5,
      before: before,
    );
    expect(fives!.day, DateTime(2026, 12, 1));
    expect(fives.sets.map((s) => s.reps), [5, 5]);
    final eights = await repository.lastTime(
      Exercise.squat,
      targetReps: 8,
      before: before,
    );
    expect(eights!.sets.map((s) => s.weightKg), [80, 80, 80]);
    expect(eights.note, 'Heavy');
    expect(
      await repository.lastTime(
        Exercise.squat,
        targetReps: 8,
        before: DateTime(2026, 12, 3),
      ),
      isNull,
    );
  });

  testWidgets('the exercise history lists sessions from two routines', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = GymRepository(database);
    final first = await routine(repository, 'One');
    final second = await routine(repository, 'Two', reps: 8);
    await repository.setCurrentRoutine(first.routine);
    await repository.logSession(
      routineId: first.routine,
      loggedOn: DateTime(2026, 12, 1),
      workoutId: first.workout,
      lifts: const [
        LoggedLift(
          exercise: Exercise.squat,
          weightKg: 90,
          reps: [5, 5],
          targetReps: 5,
        ),
      ],
    );
    await repository.logSession(
      routineId: second.routine,
      loggedOn: DateTime(2026, 12, 3),
      workoutId: second.workout,
      lifts: const [
        LoggedLift(
          exercise: Exercise.squat,
          weightKg: 80,
          reps: [20, 8, 8],
          warmupCount: 1,
          targetReps: 8,
        ),
      ],
    );
    await tester.pumpWidget(
      GymApp(database: database, clock: () => DateTime(2026, 12, 7)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Exercises'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('muscle-legs')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('equipment-barbell')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('exercise-squat')));
    await tester.pumpAndSettle();

    expect(find.text('History'), findsOneWidget);
    expect(
      find.byKey(Key('history-2026-12-01-${first.routine}')),
      findsOneWidget,
    );
    expect(
      find.byKey(Key('history-2026-12-03-${second.routine}')),
      findsOneWidget,
    );
    expect(find.text('Two (other routine)'), findsNothing);
    expect(find.textContaining('(other routine)'), findsOneWidget);
    expect(find.text('Warm-up: 80 × 20'), findsOneWidget);

    await tester.tap(find.byKey(const Key('history-current')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(Key('history-2026-12-03-${second.routine}')),
      findsNothing,
    );
    await tester.tap(find.byKey(const Key('history-current')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('history-reps-8')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(Key('history-2026-12-01-${first.routine}')),
      findsNothing,
    );
    expect(find.text('80 kg × 8, 8'), findsOneWidget);
  });
}
