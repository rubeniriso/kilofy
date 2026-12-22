import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/program_templates.dart';
import 'package:gym_app/domain/progression.dart';
import 'package:go_router/go_router.dart';

List<double?> _waveWeights(int sessionsBefore, {double max = 100}) {
  final next = const WaveProgression().next(
    ProgressionInput(
      plannedSets: 3,
      plannedReps: 5,
      startWeightKg: max,
      increment: standardIncrement,
      sessionsBefore: sessionsBefore,
    ),
  );
  return [for (final set in next.setPlan!) set.weightKg];
}

Map<Exercise, double> get _oneRepMaxes => {
  Exercise.squat: 120,
  Exercise.benchPress: 80,
  Exercise.deadlift: 150,
  Exercise.overheadPress: 55,
};

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('5/3/1 wave', () {
    test('weeks follow 5s, 3s, 5/3/1 and a deload', () {
      expect(_waveWeights(0), [65, 75, 85]);
      expect(_waveWeights(1), [70, 80, 90]);
      expect(_waveWeights(2), [75, 85, 95]);
      expect(_waveWeights(3), [40, 50, 60]);
    });

    test('a finished cycle adds the increment to the training max', () {
      // Training max 102.5: 66.6, 76.9, 87.1 rounded to 2.5 kg.
      expect(_waveWeights(4), [67.5, 77.5, 87.5]);
    });

    test('training max is 90 % of the one-rep max', () {
      expect(trainingMaxOf(55), 50);
      expect(trainingMaxOf(150), 135);
    });
  });

  group('program templates', () {
    Future<GymRepository> open() async {
      final database = AppDatabase.memory();
      addTearDown(database.close);
      return GymRepository(database);
    }

    final monday = DateTime(2026, 12, 14);

    test('every template builds with only its inputs', () {
      for (final program in ProgramTemplate.values) {
        final file = program.build(
          name: program.name,
          weightsKg: {for (final lift in program.inputs) lift: 60},
        );
        expect(file.workouts, isNotEmpty, reason: program.key);
        final used = {
          for (final workout in file.workouts)
            for (final exercise in workout.exercises) exercise.exercise,
        };
        expect(
          used.difference(file.startWeightsKg.keys.toSet()),
          isEmpty,
          reason: '${program.key} has a lift without a start weight',
        );
      }
    });

    test('a missing weight is refused', () {
      expect(
        () => ProgramTemplate.fullBody.build(
          name: 'FB',
          weightsKg: {Exercise.squat: 60},
        ),
        throwsArgumentError,
      );
    });

    test('push pull legs runs 6 or 3 days a week', () async {
      final repository = await open();
      final six = await repository.createProgram(
        ProgramTemplate.pushPullLegs,
        name: 'PPL',
        weightsKg: {
          for (final lift in ProgramTemplate.pushPullLegs.inputs) lift: 60,
        },
      );
      final three = await repository.createProgram(
        ProgramTemplate.pushPullLegs,
        name: 'PPL 3',
        weightsKg: {
          for (final lift in ProgramTemplate.pushPullLegs.inputs) lift: 60,
        },
        days: 3,
      );
      int training(RoutineDetails details) =>
          details.days.where((day) => !day.isRest).length;
      final sixDetails = await repository.routineDetails(six);
      final threeDetails = await repository.routineDetails(three);
      expect(training(sixDetails), 6);
      expect(training(threeDetails), 3);
      expect(sixDetails.workouts, hasLength(3));
      expect(sixDetails.progressionMode, ProgressionMode.linearVolume);
      // Derived: lat pulldown is 80 % of the row.
      expect(sixDetails.startWeightsKg[Exercise.latPulldown], 47.5);
      expect(threeDetails.isCurrent, isTrue);
    });

    test('5/3/1 prescribes the wave from the training max', () async {
      final repository = await open();
      final id = await repository.createProgram(
        ProgramTemplate.fiveThreeOne,
        name: '5/3/1',
        weightsKg: _oneRepMaxes,
      );
      final details = await repository.routineDetails(id);
      expect(details.progressionMode, ProgressionMode.wave);
      expect(details.startWeightsKg[Exercise.overheadPress], 50);

      final today = (await repository.loadHome(monday)).today as TodayWorkout;
      expect(today.workoutName, 'Press day');
      final press = today.exercises.firstWhere(
        (lift) => lift.exercise == Exercise.overheadPress,
      );
      expect(
        [for (final set in press.plannedSets) set.weightKg],
        [32.5, 37.5, 42.5],
      );
      expect([for (final set in press.plannedSets) set.reps], [5, 5, 5]);
      // Bodyweight accessories add reps instead.
      final dip = today.exercises.firstWhere(
        (lift) => lift.exercise == Exercise.dip,
      );
      expect(dip.weightKg, 0);

      await repository.logSession(
        routineId: id,
        loggedOn: monday,
        workoutId: today.workoutId,
        trainingSlotId: today.trainingSlotId,
        lifts: [
          LoggedLift(
            exercise: Exercise.overheadPress,
            weightKg: 42.5,
            reps: const [5, 5, 8],
            setWeights: const [32.5, 37.5, 42.5],
          ),
        ],
      );
      final next =
          (await repository.loadHome(monday.add(const Duration(days: 7)))).today
              as TodayWorkout;
      final week2 = next.exercises.firstWhere(
        (lift) => lift.exercise == Exercise.overheadPress,
      );
      expect([for (final set in week2.plannedSets) set.weightKg], [35, 40, 45]);
      expect([for (final set in week2.plannedSets) set.reps], [3, 3, 3]);
    });

    testWidgets('Nueva rutina creates a program from the picker', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final database = AppDatabase.memory();
      addTearDown(database.close);
      await tester.pumpWidget(GymApp(database: database, clock: () => monday));
      await tester.pumpAndSettle();
      GoRouter.of(tester.element(find.byType(Scaffold).first))
          .go('/routines/new');
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('program-12-week')),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.drag(find.byType(ListView).first, const Offset(0, 900));
      await tester.pumpAndSettle();
      await tester.tap(find.text('4 days'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('program-upper_lower')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('program-next')));
      await tester.pumpAndSettle();
      for (final lift in ProgramTemplate.upperLower.inputs) {
        final field = find.byKey(ValueKey('program-weight-${lift.storageKey}'));
        await tester.ensureVisible(field);
        await tester.enterText(field, '60');
      }
      await tester.tap(find.byKey(const ValueKey('program-next')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('program-create')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('home-tip-skip')));
      await tester.pumpAndSettle();

      // Home opens on the new current routine: Monday is Upper A.
      expect(find.textContaining('Upper A'), findsWidgets);
    });
  });
}
