import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/integrations/health_gateway.dart';
import 'package:gym_app/integrations/health_settings.dart';
import 'package:gym_app/integrations/health_sync.dart';
import 'package:gym_app/integrations/home_widget_data.dart';
import 'package:gym_app/l10n/app_strings.dart';

class FakeHealth implements HealthGateway {
  FakeHealth({
    this.status = HealthAvailability.available,
    this.grant = true,
    this.weights = const [],
  });

  HealthAvailability status;
  bool grant;
  bool writeWorks = true;
  List<({DateTime at, double weightKg})> weights;
  final written = <FinishedSession>[];
  var workoutAllowed = false;
  var weightAllowed = false;

  @override
  Future<HealthAvailability> availability() async => status;

  @override
  Future<void> install() async {}

  @override
  Future<bool> allowWorkouts() async => workoutAllowed = grant;

  @override
  Future<bool> allowWeight() async => weightAllowed = grant;

  @override
  Future<bool> hasWorkoutPermission() async => workoutAllowed;

  @override
  Future<bool> hasWeightPermission() async => weightAllowed;

  @override
  Future<bool> writeWorkout(FinishedSession session) async {
    if (!writeWorks) {
      return false;
    }
    written.add(session);
    return true;
  }

  @override
  Future<List<({DateTime at, double weightKg})>> readWeights(
    DateTime from,
    DateTime to,
  ) async => weights;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<GymRepository> open() async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    return GymRepository(database);
  }

  final monday = DateTime(2026, 12, 7);

  Future<({int routine, int workout})> seed(GymRepository repository) async {
    final id = await repository.createRoutine('Week');
    final workout = await repository.createWorkout(
      routineId: id,
      name: 'Workout A',
      linkWeekday: DateTime.monday,
    );
    await repository.createWorkout(
      routineId: id,
      name: 'Workout B',
      linkWeekday: DateTime.thursday,
    );
    await repository.addExercise(
      workoutId: workout,
      exercise: Exercise.squat,
      targetWeightKg: 100,
    );
    await repository.setCurrentRoutine(id);
    return (routine: id, workout: workout);
  }

  Future<void> train(
    GymRepository repository,
    ({int routine, int workout}) ids,
    DateTime day,
  ) async {
    final start = day.add(const Duration(hours: 18));
    await repository.saveStrengthSet(
      routineId: ids.routine,
      loggedOn: day,
      workoutId: ids.workout,
      exercise: Exercise.squat,
      targetReps: 5,
      setIndex: 0,
      weightKg: 100,
      reps: 5,
      startedAt: start,
      completedAt: start.add(const Duration(minutes: 3)),
    );
    await repository.finishSession(
      routineId: ids.routine,
      loggedOn: day,
      at: start.add(const Duration(minutes: 45)),
    );
  }

  group('body weight from Health Connect', () {
    test(
      'a typed day keeps its weight; the last reading of a day wins',
      () async {
        final repository = await open();
        await repository.saveBodyWeight(monday, 80);
        final written = await repository.mergeHealthWeights([
          (at: monday.add(const Duration(hours: 7)), weightKg: 79.4),
          (at: DateTime(2026, 12, 8, 7), weightKg: 79.0),
          (at: DateTime(2026, 12, 8, 21), weightKg: 79.6),
          (at: DateTime(2026, 12, 9, 7), weightKg: double.nan),
        ]);
        expect(written, 1);
        final entries = await repository.bodyWeights();
        expect(entries, hasLength(2));
        expect(entries.first.weightKg, 80);
        expect(entries.first.fromHealth, isFalse);
        expect(entries.last.weightKg, 79.6);
        expect(entries.last.fromHealth, isTrue);
      },
    );

    test(
      'a later import updates an imported day, typing makes it manual',
      () async {
        final repository = await open();
        final tuesday = DateTime(2026, 12, 8, 7);
        await repository.mergeHealthWeights([(at: tuesday, weightKg: 79)]);
        expect(
          await repository.mergeHealthWeights([(at: tuesday, weightKg: 79)]),
          0,
        );
        await repository.mergeHealthWeights([(at: tuesday, weightKg: 78.5)]);
        expect((await repository.bodyWeights()).single.weightKg, 78.5);

        await repository.saveBodyWeight(tuesday, 78);
        await repository.mergeHealthWeights([(at: tuesday, weightKg: 77)]);
        final entry = (await repository.bodyWeights()).single;
        expect(entry.weightKg, 78);
        expect(entry.fromHealth, isFalse);
      },
    );
  });

  group('Health Connect sync', () {
    test('sends only workouts finished after turning it on', () async {
      final repository = await open();
      final ids = await seed(repository);
      await train(repository, ids, monday);
      final settings = HealthSettings()
        ..setSendWorkouts(true, now: DateTime(2026, 12, 9));
      final health = FakeHealth()..workoutAllowed = true;
      final sync = HealthSync(
        repository: repository,
        settings: settings,
        gateway: health,
        clock: () => DateTime(2026, 12, 11),
      );
      expect((await sync.run()).sent, 0);

      final thursday = DateTime(2026, 12, 10);
      await train(repository, ids, thursday);
      expect((await sync.run()).sent, 1);
      expect(health.written.single.title, 'Workout A');
      expect(health.written.single.running, isFalse);
      expect(
        health.written.single.end.difference(health.written.single.start),
        const Duration(minutes: 45),
      );
      // Already sent: nothing new.
      expect((await sync.run()).sent, 0);
      expect(settings.sentUpTo, health.written.single.end);
    });

    test('a failed write is retried next time', () async {
      final repository = await open();
      final ids = await seed(repository);
      final settings = HealthSettings()
        ..setSendWorkouts(true, now: DateTime(2026, 12, 1));
      final health = FakeHealth()
        ..workoutAllowed = true
        ..writeWorks = false;
      final sync = HealthSync(
        repository: repository,
        settings: settings,
        gateway: health,
        clock: () => DateTime(2026, 12, 11),
      );
      await train(repository, ids, monday);
      expect((await sync.run()).sent, 0);
      health.writeWorks = true;
      expect((await sync.run()).sent, 1);
    });

    test('reads weights when allowed', () async {
      final repository = await open();
      final settings = HealthSettings()..setReadWeight(true);
      final health = FakeHealth(
        weights: [(at: DateTime(2026, 12, 10, 8), weightKg: 81)],
      );
      final sync = HealthSync(
        repository: repository,
        settings: settings,
        gateway: health,
        clock: () => DateTime(2026, 12, 11),
      );
      expect((await sync.run()).weights, 0, reason: 'no permission yet');
      health.weightAllowed = true;
      expect((await sync.run()).weights, 1);
      expect(settings.weightReadAt, DateTime(2026, 12, 11));
    });

    test('settings survive a round trip', () {
      final settings = HealthSettings()
        ..setSendWorkouts(true, now: DateTime(2026, 12, 9))
        ..setReadWeight(true);
      final copy = HealthSettings()..apply(settings.toJson());
      expect(copy.sendWorkouts, isTrue);
      expect(copy.readWeight, isTrue);
      expect(copy.sentUpTo, DateTime(2026, 12, 9));
    });
  });

  group('home widget', () {
    test('week progress counts this week and the streak', () async {
      final repository = await open();
      final ids = await seed(repository);
      await train(repository, ids, DateTime(2026, 11, 30));
      await train(repository, ids, monday);
      final week = await repository.weekProgress(DateTime(2026, 12, 9));
      expect(week.done, 1);
      expect(week.planned, 2);
      expect(week.streakWeeks, 2);

      // A week without workouts yet still counts the weeks before it.
      final next = await repository.weekProgress(DateTime(2026, 12, 15));
      expect(next.done, 0);
      expect(next.streakWeeks, 2);
    });

    test('snapshot shows today with weights and tomorrow as rest', () async {
      final repository = await open();
      await seed(repository);
      final s = AppStrings(const Locale('es'));
      final snapshot = buildWidgetSnapshot(
        today: await repository.loadHome(monday),
        tomorrow: await repository.loadHome(DateTime(2026, 12, 8)),
        week: await repository.weekProgress(monday),
        s: s,
      );
      expect(snapshot.today.title, 'Workout A');
      expect(snapshot.today.detail, contains('100 kg'));
      expect(snapshot.today.canTrain, isTrue);
      expect(snapshot.tomorrow.title, 'Descanso');
      expect(snapshot.tomorrow.canTrain, isFalse);
      expect(snapshot.weekValue, '0 / 2');
      expect(snapshot.toData()['next_date'], '2026-12-08');
    });
  });

  testWidgets('Health Connect screen asks for permission when turned on', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final settings = HealthSettings();
    final health = FakeHealth(grant: false);
    await tester.pumpWidget(
      GymApp(
        database: database,
        clock: () => monday,
        healthSettings: settings,
        health: health,
      ),
    );
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/health');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('health-send-workouts')));
    await tester.pumpAndSettle();
    expect(settings.sendWorkouts, isFalse);
    expect(find.textContaining('no permission'), findsOneWidget);

    health.grant = true;
    await tester.tap(find.byKey(const Key('health-send-workouts')));
    await tester.pumpAndSettle();
    expect(settings.sendWorkouts, isTrue);
    expect(find.textContaining('no permission'), findsNothing);
  });

  testWidgets('without Health Connect the switches explain why', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final database = AppDatabase.memory();
    addTearDown(database.close);
    await tester.pumpWidget(
      GymApp(
        database: database,
        clock: () => monday,
        healthSettings: HealthSettings(),
        health: FakeHealth(status: HealthAvailability.needsInstall),
      ),
    );
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/health');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('health-unavailable')), findsOneWidget);
    expect(find.text('Install Health Connect'), findsOneWidget);
    final send = tester.widget<SwitchListTile>(
      find.byKey(const Key('health-send-workouts')),
    );
    expect(send.onChanged, isNull);
  });
}
