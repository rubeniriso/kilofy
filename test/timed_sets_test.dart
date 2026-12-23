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
import 'package:gym_app/domain/template_file.dart';

import 'train_helpers.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final monday = DateTime(2026, 12, 7);

  void usePhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  Future<({int routine, int workout})> routine(GymRepository repository) async {
    final id = await repository.createRoutine('Core');
    final workout = await repository.createWorkout(
      routineId: id,
      name: 'A',
      linkWeekday: DateTime.monday,
    );
    await repository.setCurrentRoutine(id);
    return (routine: id, workout: workout);
  }

  group('records', () {
    LiftSet hold(int seconds, {int day = 7}) => LiftSet(
      day: DateTime(2026, 12, day),
      weightKg: 0,
      reps: seconds,
      timed: true,
    );

    test('timed sets keep the longest hold and move no volume', () {
      final records = recordsOf([hold(30), hold(45), hold(40, day: 8)]);
      expect(records.longestHold, 45);
      expect(records.heaviest, isNull);
      expect(records.isEmpty, isFalse);
      expect(hold(45).volume, 0);
      expect(hold(45).countsForVolume, isFalse);
      final broken = records.beatenBy(hold(50, day: 9));
      expect(broken.single.kind, RecordKind.longestHold);
      expect(broken.single.value, 50);
      expect(broken.single.before, 45);
      expect(records.beatenBy(hold(45, day: 9)), isEmpty);
    });
  });

  test('any strength exercise can switch between reps and time', () async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = GymRepository(database);
    final ids = await routine(repository);
    await repository.addExercise(
      workoutId: ids.workout,
      exercise: Exercise.pullUp,
      sets: 3,
      reps: 8,
      repsMax: 10,
    );
    var workout = await repository.workoutDetails(ids.workout);
    expect(workout.exercises.single.exercise.timed, isFalse);

    await repository.setExerciseTimed(workout.exercises.single.id, true);
    workout = await repository.workoutDetails(ids.workout);
    final hang = workout.exercises.single;
    expect(hang.exercise.timed, isTrue);
    // Still the same exercise, and a hold has no rep range.
    expect(hang.exercise, Exercise.pullUp);
    expect(hang.repsMax, isNull);

    // The log stores the seconds as a timed set.
    await repository.saveStrengthSet(
      routineId: ids.routine,
      loggedOn: monday,
      workoutId: ids.workout,
      exercise: hang.exercise,
      targetReps: 8,
      setIndex: 0,
      weightKg: 0,
      reps: 40,
    );
    final lifts = await repository.sessionLifts(ids.routine, monday);
    expect(lifts.single.exercise.timed, isTrue);
    final rows = await repository.loggedSets();
    expect(rows.single.set.timed, isTrue);

    // Linear weight progression adds seconds to timed sets.
    final form = await repository.loadLogForm(
      DateTime(2026, 12, 14),
      day: DateTime(2026, 12, 14),
    );
    expect(form!.exercises.single.exercise.timed, isTrue);

    // Exported routines keep the choice.
    final exported = await repository.exportRoutine(ids.routine);
    final template = decodeTemplate(exported);
    expect(template.workouts.single.exercises.single.exercise.timed, isTrue);
    final copy = await repository.importTemplate(template);
    final details = await repository.routineDetails(copy);
    final imported = await repository.workoutDetails(
      details.workouts.single.id,
    );
    expect(imported.exercises.single.exercise.timed, isTrue);

    // And back to reps.
    await repository.setExerciseTimed(hang.id, false);
    workout = await repository.workoutDetails(ids.workout);
    expect(workout.exercises.single.exercise.timed, isFalse);
  });

  test('the plank is still timed after the migration', () async {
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
    final workout = await repository.workoutDetails(ids.workout);
    expect(workout.exercises.single.exercise.timed, isTrue);
    await repository.logSession(
      routineId: ids.routine,
      loggedOn: monday,
      workoutId: ids.workout,
      lifts: const [
        LoggedLift(
          exercise: Exercise.plank,
          weightKg: 0,
          reps: [30, 35],
          targetReps: 30,
        ),
      ],
    );
    final rows = await repository.loggedSets();
    expect(rows.every((row) => row.set.timed), isTrue);
    final records = recordsOf([for (final row in rows) row.set]);
    expect(records.longestHold, 35);
  });

  Future<GymRepository> plankDay(
    WidgetTester tester,
    AppDatabase database,
  ) async {
    final repository = GymRepository(database);
    final ids = await routine(repository);
    await repository.addExercise(
      workoutId: ids.workout,
      exercise: Exercise.plank,
      sets: 2,
      reps: 30,
      restSeconds: 20,
    );
    await tester.pumpWidget(GymApp(database: database, clock: () => monday));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Train'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('autopilot-start')));
    await tester.pump();
    return repository;
  }

  Future<void> endWorkout(WidgetTester tester) async {
    await tapTrainMenu(tester, 'autopilot-end');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
    await tester.pumpAndSettle();
  }

  testWidgets('a timed set pauses, resumes and keeps the time held when '
      'stopped early', (tester) async {
    usePhone(tester);
    final database = AppDatabase.memory();
    addTearDown(database.close);
    await plankDay(tester, database);

    await tester.tap(find.byKey(const Key('hold-start')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 10));
    expect(find.text('0:20'), findsOneWidget);
    expect(find.text('20 s left · Stop'), findsOneWidget);

    await tester.tap(find.byKey(const Key('hold-pause')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 30));
    // Paused: the clock stands still.
    expect(find.text('0:20'), findsOneWidget);
    expect(find.byKey(const Key('hold-paused')), findsOneWidget);

    await tester.tap(find.byKey(const Key('hold-resume')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('15 s left · Stop'), findsOneWidget);

    await tester.tap(find.byKey(const Key('hold-stop')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Rest'), findsOneWidget);
    // The rest asks to confirm the set with the 15 s really held.
    expect(find.text('15 s'), findsWidgets);
    await endWorkout(tester);
  });

  testWidgets('autopilot chains timed sets with a get-ready countdown', (
    tester,
  ) async {
    usePhone(tester);
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = await plankDay(tester, database);

    await tapTrainMenu(tester, 'autopilot-toggle');
    await tester.pump();
    await tester.tap(find.byKey(const Key('hold-start')));
    await tester.pump();
    expect(find.text('Get ready · 3'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(find.byKey(const Key('hold-stop')), findsOneWidget);

    // The hold runs out: the set is logged and the rest starts.
    await tester.pump(const Duration(seconds: 30));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(find.byKey(const Key('autopilot-pause')), findsOneWidget);

    // A global pause holds the rest too.
    await tester.tap(find.byKey(const Key('autopilot-pause')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 60));
    expect(find.byKey(const Key('autopilot-resume')), findsOneWidget);
    await tester.tap(find.byKey(const Key('autopilot-resume')));
    await tester.pump();

    // After the rest the next plank gets ready on its own.
    await tester.pump(const Duration(seconds: 20));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('hold-go')), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('hold-stop')), findsOneWidget);
    await tester.pump(const Duration(seconds: 30));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();

    await tester.runAsync(() async {
      final lifts = await repository.sessionLifts(1, monday);
      expect(lifts.single.reps, [30, 30]);
      expect(lifts.single.exercise.timed, isTrue);
    });
    await endWorkout(tester);
  });
}
