import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/rest_alerts/rest_alert_settings.dart';
import 'package:gym_app/rest_alerts/rest_alerts.dart';

import 'train_helpers.dart';

class _FakeAlerts implements RestAlerts {
  final shown = <RestSnapshot>[];
  var cancels = 0;
  final buttons = StreamController<RestAction>.broadcast();

  @override
  Stream<RestAction> get actions => buttons.stream;

  @override
  Future<void> show(RestSnapshot rest, RestAlertSettings settings) async {
    shown.add(rest);
  }

  var alertCancels = 0;

  @override
  Future<void> cancelAlerts() async => alertCancels++;

  @override
  Future<void> cancel() async => cancels++;
}

void main() {
  final day = DateTime(2026, 11, 2);

  testWidgets('the rest notification follows the autopilot and its buttons', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final alerts = _FakeAlerts();
    final database = await _seed();
    await tester.pumpWidget(
      GymApp(database: database, clock: () => day, restAlerts: alerts),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Train'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(alerts.shown, isEmpty);
    await tester.tap(find.byKey(const Key('autopilot-start')));
    await tester.pump();
    // The set being done shows too.
    expect(alerts.shown, hasLength(1));
    expect(alerts.shown.single.endsAt, isNull);
    expect(alerts.shown.single.copy.title, 'Squat · Set 1 of 5');
    expect(alerts.shown.single.copy.body, '20 kg × 5');
    alerts.shown.clear();

    await tester.tap(find.text('Set done'));
    await tester.pump();
    expect(alerts.shown, hasLength(1));
    final first = alerts.shown.single;
    expect(first.copy.title, startsWith('Rest until '));
    expect(first.copy.body, startsWith('Up next: Squat · set 2'));

    // Ticking the countdown does not reschedule anything.
    await tester.pump(const Duration(seconds: 2));
    expect(alerts.shown, hasLength(1));

    // The notification's buttons move the same timer as the screen.
    alerts.buttons.add(RestAction.add);
    await _tick(tester);
    expect(find.text('of 1:40'), findsOneWidget);
    expect(
      alerts.shown.last.endsAt!.difference(first.endsAt!),
      const Duration(seconds: 10),
    );

    alerts.buttons.add(RestAction.subtract);
    await _tick(tester);
    expect(find.text('of 1:30'), findsOneWidget);
    expect(alerts.shown.last.endsAt, first.endsAt);

    // A button on the screen updates the notification too.
    await tapTrainMenu(tester, 'rest-minus-30');
    await tester.pump();
    expect(
      first.endsAt!.difference(alerts.shown.last.endsAt!),
      const Duration(seconds: 30),
    );

    alerts.buttons.add(RestAction.skip);
    await _tick(tester);
    expect(find.text('Set 2 of 5'), findsOneWidget);
    expect(alerts.alertCancels, 1);
    expect(alerts.shown.last.endsAt, isNull);

    await tapTrainMenu(tester, 'autopilot-end');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-end-confirm')));
    await tester.pumpAndSettle();
  });
}

/// A button on the notification arrives outside a frame. The screen picks
/// it up on the next tick of the rest countdown.
Future<void> _tick(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

Future<AppDatabase> _seed() async {
  final database = AppDatabase.memory();
  addTearDown(database.close);
  final repository = GymRepository(database);
  await repository.createFromTemplate(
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
  final routine = (await repository.listRoutines()).single;
  await repository.setRestSeconds(routine.id, 90);
  return database;
}
