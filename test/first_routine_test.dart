import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/exercise_suggestions.dart';
import 'package:gym_app/home_tips_controller.dart';
import 'package:gym_app/locale_controller.dart';

/// Height of the Android buttons, which nothing may sit under.
const _bar = 48.0;

final _tuesday = DateTime(2026, 11, 3);

void main() {
  testWidgets('from an empty Home to the first workout, with its tips', (
    tester,
  ) async {
    final database = await _open(tester);
    final tips = HomeTipsController();
    await _pump(tester, database, tips);

    expect(find.text('Create your first routine'), findsOneWidget);
    expect(find.text('Example'), findsOneWidget);
    expect(find.byKey(const Key('home-import')), findsOneWidget);
    _expectAboveBar(tester, find.byKey(const Key('home-restore')));
    _expectAboveBar(tester, find.byKey(const Key('new-routine')));
    await tester.tap(find.byKey(const Key('new-routine')));
    await tester.pumpAndSettle();

    // Step 1: only what fits the chosen days.
    expect(find.text('Step 1 of 3'), findsOneWidget);
    expect(find.byKey(const Key('program-full_body')), findsOneWidget);
    expect(find.byKey(const Key('program-upper_lower')), findsNothing);
    await tester.tap(find.text('4 days'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('program-full_body')), findsNothing);
    expect(find.text('Continue with Upper / Lower'), findsOneWidget);
    _expectAboveBar(tester, find.byKey(const Key('program-next')));
    await _next(tester);

    // Step 2: no weights known.
    expect(find.text('Step 2 of 3'), findsOneWidget);
    await _next(tester);
    expect(find.text('Enter a weight for every exercise.'), findsOneWidget);
    final bar = find.byKey(const Key('program-use-bar'));
    await tester.ensureVisible(bar);
    await tester.pumpAndSettle();
    await tester.tap(bar);
    await tester.pumpAndSettle();
    expect(_weight(tester, Exercise.squat), '20');
    final more = find.byKey(const Key('program-more-squat'));
    await tester.ensureVisible(more);
    await tester.tap(more);
    await tester.pumpAndSettle();
    expect(_weight(tester, Exercise.squat), '22.5');
    await _next(tester);

    // Step 3: Tuesday is Lower A until Monday's Upper A is dragged over it.
    expect(find.text('Step 3 of 3'), findsOneWidget);
    expect(_firstLine(tester), 'You start today with Lower A.');

    final handle = find.descendant(
      of: find.byKey(const Key('program-day-0')),
      matching: find.byIcon(Icons.drag_indicator),
    );
    final distance =
        tester.getCenter(find.byKey(const Key('program-day-1'))).dy -
        tester.getCenter(find.byKey(const Key('program-day-0'))).dy +
        20;
    final drag = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 100));
    for (var step = 0; step < 10; step++) {
      await drag.moveBy(Offset(0, distance / 10));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await drag.up();
    await tester.pumpAndSettle();
    expect(_firstLine(tester), 'You start today with Upper A.');
    _expectAboveBar(tester, find.byKey(const Key('program-create')));
    await tester.tap(find.byKey(const Key('program-create')));
    await tester.pumpAndSettle();

    // Home, with the tips over it once.
    for (final title in [
      'Your routine is ready',
      'Your week at a glance',
      'Change it any time',
    ]) {
      expect(find.text(title), findsOneWidget);
      _expectAboveBar(tester, find.byKey(const Key('home-tip')));
      await tester.tap(find.byKey(const Key('home-tip-next')));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const Key('home-tip')), findsNothing);
    expect(tips.pending, isFalse);
    expect(find.text('Upper A'), findsOneWidget);
  });

  testWidgets('going back keeps the weights and leaves from step 1', (
    tester,
  ) async {
    final database = await _open(tester);
    await _pump(tester, database, HomeTipsController());
    await tester.tap(find.byKey(const Key('new-routine')));
    await tester.pumpAndSettle();
    await _next(tester);
    await tester.enterText(find.byKey(const Key('program-weight-squat')), '80');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 3'), findsOneWidget);
    await _next(tester);
    expect(_weight(tester, Exercise.squat), '80');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Create your first routine'), findsOneWidget);
  });

  testWidgets('5/3/1 asks for one-rep maxes, not for the bar', (tester) async {
    final database = await _open(tester);
    await _pump(tester, database, HomeTipsController());
    await tester.tap(find.byKey(const Key('new-routine')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('4 days'));
    await tester.pumpAndSettle();
    final program = find.byKey(const Key('program-five_three_one'));
    await tester.ensureVisible(program);
    await tester.pumpAndSettle();
    await tester.tap(program);
    await _next(tester);
    expect(find.textContaining('lift once'), findsOneWidget);
    expect(find.byKey(const Key('program-use-bar')), findsNothing);
  });

  testWidgets('with a routine from before there are no tips', (tester) async {
    final database = await _open(tester);
    await GymRepository(database).createFromTemplate(
      name: 'StrongLifts',
      anchorMonday: DateTime(2026, 11, 2),
      startWeightsKg: {for (final lift in Exercise.strongLifts) lift: 40},
    );
    await _pump(tester, database, HomeTipsController());
    expect(find.byKey(const Key('home-tip')), findsNothing);
    expect(find.text('Create your first routine'), findsNothing);
  });

  testWidgets('routines without a current one ask to choose', (tester) async {
    final database = await _open(tester);
    await GymRepository(database).createRoutine('Push');
    await _pump(tester, database, HomeTipsController());
    expect(find.text('Choose your routine'), findsOneWidget);
    await tester.tap(find.byKey(const Key('home-routines')));
    await tester.pumpAndSettle();
    expect(find.text('Push'), findsOneWidget);
  });

  testWidgets('the steps fit a small phone with large text in Spanish', (
    tester,
  ) async {
    final database = await _open(tester);
    tester.view.physicalSize = const Size(960, 1920);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final locale = LocaleController()..setLanguage(AppLanguage.spanish);
    await tester.pumpWidget(
      GymApp(database: database, clock: () => _tuesday, locale: locale),
    );
    await tester.pumpAndSettle();
    expect(find.text('Crea tu primera rutina'), findsOneWidget);
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .push('/routines/new');
    await tester.pumpAndSettle();
    await _next(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('program-use-bar')),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byKey(const Key('program-use-bar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('program-use-bar')));
    await tester.pumpAndSettle();
    await _next(tester);
    expect(find.text('Paso 3 de 3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a routine from scratch is guided until it has a workout day', (
    tester,
  ) async {
    final database = await _open(tester);
    await _pump(tester, database, HomeTipsController());
    final repository = GymRepository(database);
    final id = await repository.createRoutine('Mine');
    await repository.setCurrentRoutine(id);
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .push('/routines/$id?tab=3');
    await tester.pumpAndSettle();
    final next = find.byKey(const Key('routine-guide-next'));

    expect(find.text('Create the first workout'), findsOneWidget);
    await tester.tap(next);
    await tester.pumpAndSettle();
    // An empty workout suggests the main lifts and can't go on the week yet.
    expect(find.byKey(const Key('workout-choose-days')), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('suggest-squat')));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Add exercises'), findsOneWidget);

    final workout = (await repository.routineDetails(id)).workouts.single.id;
    await tester.tap(next);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('suggest-squat')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('suggest-squat')));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Weight (kg)'), '60');
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('suggest-squat')), findsNothing);

    final days = find.byKey(const Key('workout-choose-days'));
    await tester.ensureVisible(days);
    await tester.pumpAndSettle();
    await tester.tap(days);
    await tester.pumpAndSettle();
    _expectAboveBar(tester, find.byKey(const Key('guide-days-save')));
    await tester.tap(find.byKey(const Key('guide-day-2')));
    await tester.tap(find.byKey(const Key('guide-day-5')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('guide-days-save')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('routine-guide')), findsNothing);
    final week = (await repository.routineDetails(id)).days;
    expect(
      [
        for (final day in week)
          if (day.workoutId == workout) day.weekday,
      ],
      [DateTime.tuesday, DateTime.friday],
    );
  });

  testWidgets('Home keeps guiding an unfinished routine', (tester) async {
    final database = await _open(tester);
    final repository = GymRepository(database);
    final id = await repository.createRoutine('Mine');
    await repository.setCurrentRoutine(id);
    await _pump(tester, database, HomeTipsController()..arm());
    expect(find.text('Finish your routine'), findsOneWidget);
    expect(find.byKey(const Key('routine-guide-next')), findsOneWidget);
    expect(find.byKey(const Key('home-tip')), findsNothing);
  });

  test('suggestions come from what usually goes together', () {
    expect(suggestExercises({}), Exercise.strongLifts.take(3));
    final push = suggestExercises({Exercise.benchPress, Exercise.lateralRaise});
    expect(push, contains(Exercise.overheadPress));
    expect(push, isNot(contains(Exercise.benchPress)));
    expect(
      suggestExercises({
        const Exercise(
          storageKey: 'custom_x',
          label: 'X',
          muscleGroup: MuscleGroup.chest,
          equipment: Equipment.dumbbell,
          custom: true,
        ),
      }),
      isEmpty,
    );
  });

  test('the tips show once, and only after an empty Home', () {
    final tips = HomeTipsController();
    expect(tips.pending, isFalse);
    tips.arm();
    expect(tips.pending, isTrue);
    final restarted = HomeTipsController()..apply(tips.toJson());
    expect(restarted.pending, isTrue);
    restarted.finish();
    final later = HomeTipsController()
      ..apply(restarted.toJson())
      ..arm();
    expect(later.pending, isFalse);
  });
}

Future<AppDatabase> _open(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(1080, 2400)
    ..devicePixelRatio = 3
    ..padding = const FakeViewPadding(bottom: _bar * 3)
    ..viewPadding = const FakeViewPadding(bottom: _bar * 3);
  addTearDown(tester.view.reset);
  final database = AppDatabase.memory();
  addTearDown(database.close);
  return database;
}

Future<void> _pump(
  WidgetTester tester,
  AppDatabase database,
  HomeTipsController tips,
) async {
  await tester.pumpWidget(
    GymApp(database: database, clock: () => _tuesday, homeTips: tips),
  );
  await tester.pumpAndSettle();
}

Future<void> _next(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('program-next')));
  await tester.pumpAndSettle();
}

String _weight(WidgetTester tester, Exercise lift) => tester
    .widget<TextField>(find.byKey(Key('program-weight-${lift.storageKey}')))
    .controller!
    .text;

String? _firstLine(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('program-first'))).data;

void _expectAboveBar(WidgetTester tester, Finder finder) {
  final screen = tester.view.physicalSize.height / tester.view.devicePixelRatio;
  expect(tester.getRect(finder).bottom, lessThanOrEqualTo(screen - _bar));
}
