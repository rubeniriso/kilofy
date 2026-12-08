import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/rest_alerts/rest_alert_providers.dart';
import 'package:gym_app/rest_alerts/rest_alert_schedule.dart';
import 'package:gym_app/rest_alerts/rest_alert_settings.dart';
import 'package:gym_app/rest_alerts/rest_alerts.dart';

class _FakeAlerts implements RestAlerts {
  final shown = <RestSnapshot>[];
  var cancels = 0;

  @override
  Stream<RestAction> get actions => const Stream.empty();

  @override
  Future<void> show(RestSnapshot rest, RestAlertSettings settings) async {
    shown.add(rest);
  }

  @override
  Future<void> cancel() async => cancels++;
}

void main() {
  final t0 = DateTime(2026, 12, 6, 10);

  group('restAlertSchedule', () {
    test('warns 5 s before the end and alerts at the end', () {
      final endsAt = t0.add(const Duration(seconds: 90));
      expect(restAlertSchedule(endsAt: endsAt, now: t0), [
        RestAlertTime(
          RestAlertKind.warning,
          t0.add(const Duration(seconds: 85)),
          secondsLeft: 5,
        ),
        RestAlertTime(RestAlertKind.end, endsAt),
      ]);
    });

    test('can warn several times, earliest first', () {
      final endsAt = t0.add(const Duration(seconds: 45));
      expect(
        restAlertSchedule(endsAt: endsAt, now: t0, warnings: {5, 60, 30}),
        [
          RestAlertTime(
            RestAlertKind.warning,
            t0.add(const Duration(seconds: 15)),
            secondsLeft: 30,
          ),
          RestAlertTime(
            RestAlertKind.warning,
            t0.add(const Duration(seconds: 40)),
            secondsLeft: 5,
          ),
          RestAlertTime(RestAlertKind.end, endsAt),
        ],
      );
    });

    test('drops the warning when less than 5 s are left', () {
      final endsAt = t0.add(const Duration(seconds: 4));
      expect(restAlertSchedule(endsAt: endsAt, now: t0), [
        RestAlertTime(RestAlertKind.end, endsAt),
      ]);
    });

    test('has nothing for a rest that is already over', () {
      expect(restAlertSchedule(endsAt: t0, now: t0), isEmpty);
    });
  });

  group('RestAlertsSync', () {
    late DateTime now;
    late _FakeAlerts alerts;
    late RestAlertSettings settings;
    late RestAlertsSync sync;
    final copy = restCopy(
      const AppStrings(Locale('es')),
      exercise: 'Press banca',
      upNext: 'Press banca, serie 2',
    );
    RestSnapshot rest(int seconds) => RestSnapshot(
      endsAt: t0.add(Duration(seconds: seconds)),
      copy: copy,
    );

    setUp(() {
      now = t0;
      alerts = _FakeAlerts();
      settings = RestAlertSettings();
      sync = RestAlertsSync(alerts, settings, clock: () => now);
    });

    test('shows a rest once and again when its end moves', () async {
      await sync.update(rest(90));
      await sync.update(rest(90));
      expect(alerts.shown, hasLength(1));

      await sync.update(rest(100));
      await sync.update(rest(80));
      expect(alerts.shown.map((r) => r.endsAt), [
        t0.add(const Duration(seconds: 90)),
        t0.add(const Duration(seconds: 100)),
        t0.add(const Duration(seconds: 80)),
      ]);
    });

    test('a skipped rest removes the notification', () async {
      await sync.update(rest(90));
      now = t0.add(const Duration(seconds: 30));
      await sync.update(null);
      expect(alerts.cancels, 1);
    });

    test('a rest that runs out keeps its end alert', () async {
      await sync.update(rest(90));
      now = t0.add(const Duration(seconds: 90));
      await sync.update(null);
      expect(alerts.cancels, 0);
    });

    test('a rest cut to zero shows nothing', () async {
      await sync.update(rest(0));
      expect(alerts.shown, isEmpty);
    });

    test('changing sound or vibration reschedules the alerts', () async {
      await sync.update(rest(90));
      settings.setSound(false);
      await Future<void>.delayed(Duration.zero);
      expect(alerts.shown, hasLength(2));
    });

    test('leaving the autopilot removes everything', () async {
      await sync.update(rest(90));
      await sync.dispose();
      expect(alerts.cancels, 1);
      settings.setVibration(false);
      expect(alerts.shown, hasLength(1));
    });
  });

  test('notification copy is localized', () {
    final copy = restCopy(
      const AppStrings(Locale('es')),
      exercise: 'Sentadilla',
    );
    expect(copy.title, 'Descanso · Sentadilla');
    expect(copy.body, 'Última serie');
    expect(copy.warningTitle(5), 'El descanso acaba en 5 s');
    expect(copy.warningTitle(30), 'El descanso acaba en 30 s');
    expect(copy.skip, 'Saltar');
    expect(copy.add, '+10 s');
  });
}
