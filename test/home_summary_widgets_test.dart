import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/progression.dart';
import 'package:gym_app/screens/session_summary_screen.dart';
import 'package:gym_app/widgets/home_today.dart';

void main() {
  _glance();
  final monday = DateTime(2026, 11, 2);
  final wednesday = DateTime(2026, 11, 4);

  testWidgets('before training Home shows last time and the last session', (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed();
    await _logMonday(database);
    await _pump(tester, database, wednesday);

    expect(find.text('Workout B'), findsOneWidget);
    expect(find.text('1 going up'), findsOneWidget);
    expect(find.textContaining('≈ '), findsWidgets);
    // What was done last time opens with the exercise.
    await tester.tap(find.text('Squat'));
    await tester.pumpAndSettle();
    expect(
      find.text('Last time · 5×20 · 5×20 · 5×20 · 5×20 · 5×20'),
      findsOneWidget,
    );

    await _scrollTo(tester, find.byKey(const Key('last-session-detail')));
    expect(find.text('Last session'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('score-reps')),
        matching: find.text('74/75'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('score-target')),
        matching: find.text('14/15'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('last-session-detail')));
    await tester.pumpAndSettle();
    expect(find.byType(SessionSummaryScreen), findsOneWidget);
  });

  testWidgets('the first session shows no last time', (tester) async {
    _usePhone(tester);
    final database = await _seed();
    await _pump(tester, database, monday);
    expect(find.textContaining('Last time ·'), findsNothing);
    expect(find.byKey(const Key('last-session')), findsNothing);
  });

  testWidgets('after logging Home shows target against actual', (tester) async {
    _usePhone(tester);
    final database = await _seed();
    await _logMonday(database);
    await _pump(tester, database, monday);

    expect(find.byKey(const Key('logged-session')), findsOneWidget);
    expect(find.text('Target vs. actual'), findsOneWidget);
    expect(find.textContaining('Last time ·'), findsNothing);
    expect(find.byKey(const Key('last-session')), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('score-reps')),
        matching: find.text('74/75'),
      ),
      findsOneWidget,
    );

    final bench = find.byKey(const Key('result-bench_press'));
    await _scrollTo(tester, bench);
    expect(
      find.descendant(of: bench, matching: find.text('4/5 on target')),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(of: bench, matching: find.text('Bench Press')),
    );
    await tester.pumpAndSettle();
    expect(find.text('-1 rep'), findsOneWidget);
    expect(find.text('The weight stays'), findsOneWidget);

    final squat = find.byKey(const Key('result-squat'));
    await _scrollTo(tester, squat);
    await tester.tap(find.descendant(of: squat, matching: find.text('Squat')));
    await tester.pumpAndSettle();
    expect(find.text('The routine sets the next weight'), findsOneWidget);
    expect(find.byKey(const Key('apply-squat')), findsNothing);
  });

  testWidgets('a manual routine applies the suggested weight to next time', (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed();
    final repository = GymRepository(database);
    final routine = (await repository.currentRoutineId())!;
    await repository.setProgressionMode(routine, ProgressionMode.none);
    await _logMonday(database);
    await _pump(tester, database, monday);

    final squat = find.byKey(const Key('result-squat'));
    await _scrollTo(tester, squat);
    await tester.tap(find.descendant(of: squat, matching: find.text('Squat')));
    await tester.pumpAndSettle();
    expect(find.text('Suggested · 22.5 kg'), findsOneWidget);
    final apply = find.byKey(const Key('apply-squat'));
    await _scrollTo(tester, apply);
    await tester.tap(apply);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('applied-squat')), findsOneWidget);
    expect(
      await repository.nextAdjustments(routine, now: monday),
      hasLength(1),
    );

    await tester.tap(find.byKey(const Key('applied-squat')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('apply-squat')), findsOneWidget);
    expect(await repository.nextAdjustments(routine, now: monday), isEmpty);
  });

  testWidgets('during a workout Home shows it running and resumes it', (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed();
    await _pump(tester, database, monday);

    await tester.tap(find.text('Train'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('autopilot-start')));
    await tester.pump();
    await tester.tap(find.text('Set done'));
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const Key('live-session')), findsOneWidget);
    expect(find.text('1 of 15 sets'), findsOneWidget);
    expect(find.text('Rest 1:30'), findsOneWidget);
    expect(find.text('Squat · set 2 of 5'), findsOneWidget);
    expect(find.text('So far'), findsOneWidget);
    expect(find.byKey(const Key('live-squat')), findsOneWidget);

    await tester.pump(const Duration(seconds: 10));
    expect(find.text('Rest 1:20'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('live-resume')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('live-resume')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Rest'), findsOneWidget);
  });

  testWidgets('a rest day sums up the week and the last session', (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed();
    await _logMonday(database);
    await _pump(tester, database, DateTime(2026, 11, 3));

    expect(find.text('Rest day'), findsOneWidget);
    final week = find.byKey(const Key('week-summary'));
    await _scrollTo(tester, week);
    expect(
      find.descendant(
        of: find.byKey(const Key('week-sessions')),
        matching: find.text('1/3'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('week-reps')),
        matching: find.text('98.7%'),
      ),
      findsOneWidget,
    );
    await _scrollTo(tester, find.byKey(const Key('last-session-detail')));
    expect(find.byKey(const Key('last-session')), findsOneWidget);
  });
}

void _glance() {
  test('day cells keep the part of a workout name that tells it apart', () {
    expect(shortWorkoutLabel('Pierna A'), 'Pierna');
    expect(shortWorkoutLabel('Workout A'), 'A');
    expect(shortWorkoutLabel('Día de peso muerto'), 'Peso');
    expect(shortWorkoutLabel('Día de press de banca'), 'Banca');
    expect(shortWorkoutLabel('Press day'), 'Press');
    expect(shortWorkoutLabel('Day 1'), 'Day 1');
    expect(shortWorkoutLabel('Workout'), 'Workout');
  });

  testWidgets('the week counts what is done and names each day', (
    tester,
  ) async {
    _usePhone(tester);
    final database = await _seed();
    await _logMonday(database);
    await _pump(tester, database, DateTime(2026, 11, 4));
    expect(find.text('1 of 3 workouts this week'), findsOneWidget);
    Finder cell(int index, Finder inside) => find.descendant(
      of: find.byKey(Key('week-day-$index')),
      matching: inside,
    );
    expect(cell(0, find.byIcon(Icons.check)), findsOneWidget);
    expect(cell(1, find.text('–')), findsOneWidget);
    expect(cell(2, find.text('B')), findsOneWidget);
  });

  testWidgets('a missed workout is done today with one tap', (tester) async {
    _usePhone(tester);
    final database = await _seed();
    await _logMonday(database);
    // Wednesday held Workout B and passed.
    await _pump(tester, database, DateTime(2026, 11, 5));
    expect(find.text('Rest day'), findsOneWidget);
    expect(find.text('Workout B not logged · Yesterday'), findsOneWidget);
    await tester.tap(find.byKey(const Key('missed-today')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('missed-workouts')), findsNothing);
    expect(find.text('Workout B'), findsOneWidget);
    expect(find.byKey(const Key('home-train')), findsOneWidget);
  });

  testWidgets('a long workout folds so Train stays close', (tester) async {
    _usePhone(tester);
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final repository = GymRepository(database);
    final id = await repository.createRoutine('Long');
    await repository.setCurrentRoutine(id);
    final workout = await repository.createWorkout(
      routineId: id,
      name: 'Everything',
      linkWeekday: DateTime.monday,
    );
    for (final exercise in Exercise.catalog.take(8)) {
      await repository.addExercise(
        workoutId: workout,
        exercise: exercise,
        targetWeightKg: 20,
      );
    }
    await _pump(tester, database, DateTime(2026, 11, 2));
    expect(find.byType(HomeExerciseRow), findsNWidgets(5));
    await _scrollTo(tester, find.byKey(const Key('home-more-exercises')));
    expect(find.text('Show 3 more'), findsOneWidget);
    await tester.tap(find.byKey(const Key('home-more-exercises')));
    await tester.pumpAndSettle();
    expect(find.byType(HomeExerciseRow), findsNWidgets(8));
  });
}

Future<void> _logMonday(AppDatabase database) async {
  final repository = GymRepository(database);
  final home = await repository.loadHome(DateTime(2026, 11, 2));
  final today = home.today as TodayWorkout;
  await repository.logSession(
    routineId: home.routineId!,
    loggedOn: DateTime(2026, 11, 2),
    workoutId: today.workoutId,
    lifts: const [
      LoggedLift(exercise: Exercise.squat, weightKg: 20, reps: [5, 5, 5, 5, 5]),
      LoggedLift(
        exercise: Exercise.benchPress,
        weightKg: 20,
        reps: [5, 5, 5, 5, 4],
      ),
      LoggedLift(
        exercise: Exercise.barbellRow,
        weightKg: 30,
        reps: [5, 5, 5, 5, 5],
      ),
    ],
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

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    300,
    scrollable: find
        .descendant(
          of: find.byType(ListView).first,
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

void _usePhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
