import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/autopilot/autopilot_header.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/widgets/rep_range.dart';

const _bar = 48.0;
const _bottom = 800 - _bar;

void main() {
  final monday = DateTime(2026, 11, 2);

  testWidgets('every screen ends above the navigation bar', (tester) async {
    _usePhoneWithBar(tester);
    final database = AppDatabase.memory();
    addTearDown(database.close);
    final id = await GymRepository(database).createFromTemplate(
      name: 'StrongLifts',
      anchorMonday: monday,
      startWeightsKg: {
        for (final exercise in Exercise.strongLifts) exercise: 40,
      },
    );
    final workout = (await GymRepository(database).routineDetails(id))
        .workouts
        .first
        .id;
    await tester.pumpWidget(GymApp(database: database, clock: () => monday));
    await tester.pumpAndSettle();

    for (final path in [
      '/',
      '/log',
      '/autopilot',
      '/plan',
      '/progress',
      '/more',
      '/bodyweight',
      '/weights',
      '/equipment',
      '/records',
      '/health',
      '/backup',
      '/exercises',
      '/exercises/squat/history',
      '/routines',
      '/routines/new',
      '/routines/new/template',
      '/routines/$id',
      '/routines/$id?tab=1',
      '/routines/$id?tab=2',
      '/routines/$id/days/2026-11-02',
      '/routines/$id/progress',
      '/routines/$id/workouts/$workout',
    ]) {
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go(path);
      await tester.pumpAndSettle();
      // The screen is what follows the running workout bar in the shell.
      final screen = find
          .ancestor(
            of: find.byType(AutopilotHeader),
            matching: find.byType(Column),
          )
          .first;
      expect(
        tester.getRect(screen).bottom,
        lessThanOrEqualTo(_bottom),
        reason: path,
      );
      expect(tester.takeException(), isNull, reason: path);
    }
  });

  testWidgets('the reps sheet saves from above the navigation bar', (
    tester,
  ) async {
    _usePhoneWithBar(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => pickRangeReps(
              context,
              title: 'Bench',
              range: const RepRange(4, 6),
              reps: 5,
              saveLabel: (reps) => 'Save $reps',
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byKey(const Key('rep-range-save'))).bottom,
      lessThanOrEqualTo(_bottom),
    );
  });
}

void _usePhoneWithBar(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  tester.view.padding = const FakeViewPadding(top: 72, bottom: _bar * 3);
  tester.view.viewPadding = const FakeViewPadding(top: 72, bottom: _bar * 3);
  addTearDown(tester.view.reset);
}
