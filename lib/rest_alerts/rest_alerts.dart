import 'dart:async';

import 'package:clock/clock.dart';

import 'package:gym_app/rest_alerts/rest_alert_settings.dart';

/// Seconds that the +/− buttons of the rest notification add or take away.
const restNotificationStep = 10;

/// A button pressed on the rest notification.
enum RestAction {
  subtract('rest_subtract'),
  add('rest_add'),
  skip('rest_skip');

  const RestAction(this.id);

  final String id;

  static RestAction? fromId(String? id) {
    for (final action in values) {
      if (action.id == id) {
        return action;
      }
    }
    return null;
  }
}

/// Localized text shown on the rest notification and its alerts.
class RestCopy {
  const RestCopy({
    required this.title,
    required this.body,
    required this.warningTemplate,
    required this.endTitle,
    required this.subtract,
    required this.add,
    required this.skip,
    required this.timerChannel,
    required this.alertChannel,
  });

  /// Title of the countdown, e.g. "Rest · Bench press".
  final String title;

  /// What comes next, e.g. "Up next: Bench press, set 3".
  final String body;

  /// Title of a heads-up before the end, with `{s}` for the seconds left.
  final String warningTemplate;

  /// Title of the heads-up [seconds] before the end.
  String warningTitle(int seconds) =>
      warningTemplate.replaceAll('{s}', '$seconds');
  final String endTitle;
  final String subtract;
  final String add;
  final String skip;
  final String timerChannel;
  final String alertChannel;

  @override
  bool operator ==(Object other) =>
      other is RestCopy &&
      other.title == title &&
      other.body == body &&
      other.warningTemplate == warningTemplate &&
      other.endTitle == endTitle &&
      other.subtract == subtract &&
      other.add == add &&
      other.skip == skip &&
      other.timerChannel == timerChannel &&
      other.alertChannel == alertChannel;

  @override
  int get hashCode => Object.hash(
    title,
    body,
    warningTemplate,
    endTitle,
    subtract,
    add,
    skip,
    timerChannel,
    alertChannel,
  );
}

/// A rest in progress.
class RestSnapshot {
  const RestSnapshot({required this.endsAt, required this.copy});

  final DateTime endsAt;
  final RestCopy copy;

  @override
  bool operator ==(Object other) =>
      other is RestSnapshot && other.endsAt == endsAt && other.copy == copy;

  @override
  int get hashCode => Object.hash(endsAt, copy);
}

/// Shows the rest countdown outside the app and plays its alerts, even with
/// the app in the background or the screen locked.
abstract class RestAlerts {
  /// Buttons pressed on the notification.
  Stream<RestAction> get actions;

  /// Shows or updates the countdown and (re)schedules its alerts.
  Future<void> show(RestSnapshot rest, RestAlertSettings settings);

  /// Removes the countdown and any pending alert.
  Future<void> cancel();
}

/// Used where there are no notifications, such as the desktop window and
/// tests.
class NoopRestAlerts implements RestAlerts {
  @override
  Stream<RestAction> get actions => const Stream.empty();

  @override
  Future<void> show(RestSnapshot rest, RestAlertSettings settings) async {}

  @override
  Future<void> cancel() async {}
}

DateTime _now() => clock.now();

/// Keeps [RestAlerts] in step with the rest state of the autopilot.
///
/// Call [update] with the current rest (or null when not resting) every time
/// it changes. A rest that runs out on its own keeps its end alert, so the
/// sound is not cut. A rest that is skipped, and leaving the autopilot
/// ([dispose]), remove everything.
class RestAlertsSync {
  RestAlertsSync(this.alerts, this.settings, {DateTime Function()? clock})
    : _clock = clock ?? _now {
    settings.addListener(_onSettings);
  }

  final RestAlerts alerts;
  final RestAlertSettings settings;
  final DateTime Function() _clock;
  RestSnapshot? _last;

  Future<void> update(RestSnapshot? rest) async {
    final last = _last;
    if (rest == null) {
      if (last == null) {
        return;
      }
      _last = null;
      if (_clock().isBefore(last.endsAt)) {
        await alerts.cancel();
      }
      return;
    }
    if (rest == last) {
      return;
    }
    _last = rest;
    if (!rest.endsAt.isAfter(_clock())) {
      return;
    }
    await alerts.show(rest, settings);
  }

  void _onSettings() {
    final last = _last;
    if (last != null && last.endsAt.isAfter(_clock())) {
      unawaited(alerts.show(last, settings));
    }
  }

  Future<void> dispose() async {
    settings.removeListener(_onSettings);
    _last = null;
    await alerts.cancel();
  }
}
