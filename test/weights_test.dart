import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/app_preferences.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/plates.dart';
import 'package:gym_app/domain/progression.dart';
import 'package:gym_app/domain/template_file.dart';
import 'package:gym_app/domain/units.dart';
import 'package:gym_app/weight_unit_controller.dart';

PreviousPerformance _session(double kg, List<int> reps) =>
    PreviousPerformance(weightKg: kg, reps: reps);

Prescription _next(
  List<PreviousPerformance> recent, {
  DeloadSettings deload = const DeloadSettings(),
  WeightIncrement increment = standardIncrement,
}) {
  return const LinearWeightProgression().next(
    ProgressionInput(
      plannedSets: 5,
      plannedReps: 5,
      startWeightKg: 20,
      previous: recent.first,
      recent: recent,
      increment: increment,
      deload: deload,
    ),
  );
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('deload', () {
    test('three failed sessions at the same weight deload 10 %', () {
      final next = _next([
        _session(72.5, [5, 5, 4, 4, 3]),
        _session(72.5, [5, 5, 5, 4, 4]),
        _session(72.5, [5, 4, 4, 4, 4]),
      ]);
      // 72.5 × 0.9 = 65.25, rounded to 2.5 kg.
      expect(next.weightKg, 65);
      expect(next.deloadFromKg, 72.5);
    });

    test('fail, success, fail does not count', () {
      final next = _next([
        _session(72.5, [5, 5, 4, 4, 3]),
        _session(72.5, [5, 5, 5, 5, 5]),
        _session(72.5, [5, 4, 4, 4, 4]),
      ]);
      expect(next.weightKg, 72.5);
      expect(next.deloadFromKg, isNull);
    });

    test('failures at different weights do not count', () {
      final next = _next([
        _session(72.5, [5, 5, 4, 4, 3]),
        _session(70, [5, 5, 5, 4, 4]),
        _session(70, [5, 4, 4, 4, 4]),
      ]);
      expect(next.weightKg, 72.5);
    });

    test('two failures are not enough, and it can be turned off', () {
      final failed = [
        _session(72.5, [5, 5, 4, 4, 3]),
        _session(72.5, [5, 5, 5, 4, 4]),
        _session(72.5, [5, 4, 4, 4, 4]),
      ];
      expect(_next(failed.take(2).toList()).weightKg, 72.5);
      expect(
        _next(failed, deload: const DeloadSettings(enabled: false)).weightKg,
        72.5,
      );
      expect(
        _next(
          failed,
          deload: const DeloadSettings(after: 2, percent: 20),
        ).weightKg,
        57.5,
      );
    });

    test('keeping the weight undoes the deload', () {
      final next = _next([
        _session(72.5, [5, 5, 4, 4, 3]),
        _session(72.5, [5, 5, 5, 4, 4]),
        _session(72.5, [5, 4, 4, 4, 4]),
      ]);
      final kept = NextChange(deltaKg: next.deloadFromKg! - next.weightKg!)
          .apply(next);
      expect(kept.weightKg, 72.5);
    });

    test('deload rounds to the exercise increment', () {
      final failed = [
        _session(72.5, [4, 4, 4, 4, 4]),
        _session(72.5, [4, 4, 4, 4, 4]),
        _session(72.5, [4, 4, 4, 4, 4]),
      ];
      final micro = _next(
        failed,
        increment: const WeightIncrement(
          unit: IncrementUnit.kilograms,
          amount: 1.25,
        ),
      );
      expect(micro.weightKg, 65);
      final dumbbell = _next(
        [
          _session(30, [4, 4, 4, 4, 4]),
          _session(30, [4, 4, 4, 4, 4]),
          _session(30, [4, 4, 4, 4, 4]),
        ],
        increment: const WeightIncrement(
          unit: IncrementUnit.kilograms,
          amount: 2,
        ),
      );
      // 27 rounds to 26 or 28 in 2 kg steps: 28 is nearer to 27 by tie-up.
      expect(dumbbell.weightKg, 28);
    });
  });

  group('rounding', () {
    test('steps of 1.25 and 2 kg', () {
      expect(roundToStep(61.3, 1.25), 61.25);
      expect(roundToStep(61.9, 1.25), 62.5);
      expect(roundToStep(61.3, 2), 62);
      expect(roundToStep(60.9, 2), 60);
      expect(roundToStep(61.3, 0), 61.3);
    });

    test('linear progression adds 1.25 or 2 kg', () {
      Prescription after(double kg, double step) =>
          const LinearWeightProgression().next(
            ProgressionInput(
              plannedSets: 5,
              plannedReps: 5,
              startWeightKg: kg,
              previous: _session(kg, [5, 5, 5, 5, 5]),
              increment: WeightIncrement(
                unit: IncrementUnit.kilograms,
                amount: step,
              ),
            ),
          );
      expect(after(60, 1.25).weightKg, 61.25);
      expect(after(20, 2).weightKg, 22);
    });

    test('rpe rounds to the exercise increment', () {
      final next = const RpeProgression().next(
        ProgressionInput(
          plannedSets: 3,
          plannedReps: 5,
          startWeightKg: 60,
          previous: const PreviousPerformance(
            weightKg: 60,
            reps: [5, 5, 5],
            rpe: [7.5, 7.5, 7.5],
          ),
          increment: const WeightIncrement(
            unit: IncrementUnit.kilograms,
            amount: 1.25,
          ),
          rpe: const RpeSettings(kgPerPoint: 2.5),
        ),
      );
      expect(next.weightKg, 61.25);
    });
  });

  group('units', () {
    test('kg and lb convert both ways', () {
      expect(kgToUnit(100, WeightUnit.lb), closeTo(220.462, 0.001));
      expect(unitToKg(45, WeightUnit.lb), closeTo(20.4117, 0.0001));
      expect(formatWeight(72.5, WeightUnit.kg), '72.5');
      expect(formatWeight(61.25, WeightUnit.kg), '61.25');
      expect(formatWeight(unitToKg(160, WeightUnit.lb), WeightUnit.lb), '160');
      expect(parseWeight('72,5', WeightUnit.kg), 72.5);
      expect(parseWeight('abc', WeightUnit.lb), isNull);
    });

    test('typed pounds read back the same, even after rounding to kg', () {
      for (var tenths = 0; tenths <= 10000; tenths += 5) {
        final typed = tenths / 10;
        final text = formatWeight(typed, WeightUnit.kg);
        final kg = parseWeight(text, WeightUnit.lb)!;
        expect(formatWeight(kg, WeightUnit.lb), text, reason: '$typed lb');
        // Saved values are rounded to hundredths of a kilogram.
        expect(formatWeight(roundKg(kg), WeightUnit.lb), text);
      }
    });

    test('pound gym defaults', () {
      final gym = GymSetup.defaultsFor(WeightUnit.lb);
      expect(formatWeight(gym.barKg, WeightUnit.lb), '45');
      expect(
        [for (final plate in gym.platesKg) formatWeight(plate, WeightUnit.lb)],
        ['45', '35', '25', '10', '5', '2.5'],
      );
      final load = loadBar(
        unitToKg(135, WeightUnit.lb),
        barKg: gym.barKg,
        plates: gym.platesKg,
      );
      expect(load.exact, isTrue);
      expect(load.perSide.length, 1);
      expect(
        parsePlates(encodePlates(gym.platesKg)).first,
        closeTo(20.4117, 0.0001),
      );
    });
  });

  group('repository', () {
    Future<GymRepository> open() async {
      final database = AppDatabase.memory();
      addTearDown(database.close);
      return GymRepository(database);
    }

    Future<({int routine, int workout})> routine(
      GymRepository repository,
    ) async {
      final id = await repository.createRoutine('Week');
      final workout = await repository.createWorkout(
        routineId: id,
        name: 'A',
        linkWeekday: DateTime.monday,
      );
      await repository.addExercise(
        workoutId: workout,
        exercise: Exercise.benchPress,
        reps: 5,
        targetWeightKg: 60,
      );
      await repository.setCurrentRoutine(id);
      return (routine: id, workout: workout);
    }

    Future<void> fail(
      GymRepository repository,
      ({int routine, int workout}) ids,
      DateTime day,
    ) {
      return repository.logSession(
        routineId: ids.routine,
        loggedOn: day,
        workoutId: ids.workout,
        lifts: const [
          LoggedLift(
            exercise: Exercise.benchPress,
            weightKg: 72.5,
            reps: [5, 5, 4, 4, 3],
            targetReps: 5,
          ),
        ],
      );
    }

    test(
      'three failed sessions show a deload, and keep holds the weight',
      () async {
        final repository = await open();
        final ids = await routine(repository);
        await fail(repository, ids, DateTime(2026, 11, 23));
        await fail(repository, ids, DateTime(2026, 11, 30));
        expect(
          await repository.upcomingDeloads(ids.routine, DateTime(2026, 11, 30)),
          isEmpty,
        );
        await fail(repository, ids, DateTime(2026, 12, 7));
        final notices = await repository.upcomingDeloads(
          ids.routine,
          DateTime(2026, 12, 7),
        );
        expect(notices.single.fromKg, 72.5);
        expect(notices.single.toKg, 65);
        var home = await repository.loadHome(DateTime(2026, 12, 14));
        expect((home.today as TodayWorkout).exercises.single.weightKg, 65);
        expect(
          (home.today as TodayWorkout).exercises.single.deloadFromKg,
          72.5,
        );

        await repository.keepDeloadWeight(
          routineId: ids.routine,
          notice: notices.single,
          afterDay: DateTime(2026, 12, 7),
        );
        home = await repository.loadHome(DateTime(2026, 12, 14));
        expect((home.today as TodayWorkout).exercises.single.weightKg, 72.5);
        expect(
          (home.today as TodayWorkout).exercises.single.deloadFromKg,
          isNull,
        );
        expect(
          await repository.upcomingDeloads(ids.routine, DateTime(2026, 12, 7)),
          isEmpty,
        );
      },
    );

    test(
      'deload settings, increments and gym are saved and exported',
      () async {
        final repository = await open();
        final ids = await routine(repository);
        await repository.setDeloadSettings(
          ids.routine,
          const DeloadSettings(enabled: true, after: 2, percent: 15),
        );
        await repository.setExerciseIncrement(
          routineId: ids.routine,
          exercise: Exercise.benchPress,
          increment: const WeightIncrement(
            unit: IncrementUnit.kilograms,
            amount: 1.25,
          ),
        );
        final increments = await repository.exerciseIncrements(ids.routine);
        expect(increments.single.increment!.amount, 1.25);
        final details = await repository.routineDetails(ids.routine);
        expect(details.deload.after, 2);
        expect(details.deload.percent, 15);

        final file = decodeTemplate(
          await repository.exportRoutine(ids.routine),
        );
        expect(file.deload.after, 2);
        expect(file.deload.percent, 15);

        await repository.setGymSetup(
          const GymSetup(barKg: 15, platesKg: [1.25, 20, 10]),
        );
        final gym = await repository.gymSetup();
        expect(gym.barKg, 15);
        expect(gym.platesKg, [20, 10, 1.25]);
      },
    );

    test('a unit change moves default increments only', () async {
      final repository = await open();
      final ids = await routine(repository);
      final other = await repository.createRoutine(
        'Micro',
        increment: const WeightIncrement(
          unit: IncrementUnit.kilograms,
          amount: 1,
        ),
      );
      await repository.switchDefaultIncrements(WeightUnit.kg, WeightUnit.lb);
      final moved = await repository.routineDetails(ids.routine);
      expect(formatWeight(moved.increment.amount, WeightUnit.lb), '5');
      expect((await repository.routineDetails(other)).increment.amount, 1);
    });
  });

  testWidgets('switching to lb changes the weights on screen', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = GymRepository(database);
    final id = await repository.createRoutine('Week');
    final workout = await repository.createWorkout(
      routineId: id,
      name: 'A',
      linkWeekday: DateTime.monday,
    );
    await repository.addExercise(
      workoutId: workout,
      exercise: Exercise.squat,
      reps: 5,
      targetWeightKg: 100,
    );
    await repository.setCurrentRoutine(id);
    final unit = WeightUnitController();
    addTearDown(unit.dispose);

    await tester.pumpWidget(
      GymApp(
        database: database,
        weightUnit: unit,
        clock: () => DateTime(2026, 12, 7),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('100 kg'), findsWidgets);

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('drawer-weights')));
    await tester.pumpAndSettle();
    expect(find.text('My gym'), findsOneWidget);
    await tester.tap(find.byKey(const Key('unit-lb')));
    await tester.pumpAndSettle();
    expect(unit.unit, WeightUnit.lb);
    // The kg gym defaults became pound defaults.
    expect(find.text('45 lb'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.textContaining('220.5 lb'), findsWidgets);
    expect(find.textContaining('100 kg'), findsNothing);
  });

  test('the unit is kept with the preferences', () {
    final preferences = AppPreferences(File('unused.json'));
    preferences.weightUnit.setUnit(WeightUnit.lb);
    final saved = preferences.toJson();
    expect(saved['weightUnit'], 'lb');
    final again = AppPreferences(File('unused.json'))..apply(saved);
    expect(again.weightUnit.unit, WeightUnit.lb);
  });
}
