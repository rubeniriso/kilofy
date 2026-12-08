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

  /// Title, e.g. "Rest until 16:42" during a rest or "Bench press · Set 2
  /// of 5" during a set.
  final String title;

  /// More detail, e.g. "Up next: Bench press, set 3" or "60 kg × 5".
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

/// Where a workout in Train mode is: a rest that ends at [endsAt], or a set
/// being done when [endsAt] is null.
class RestSnapshot {
  const RestSnapshot({required this.endsAt, required this.copy});

  final DateTime? endsAt;
  final RestCopy copy;

  bool get resting => endsAt != null;

  @override
  bool operator ==(Object other) =>
      other is RestSnapshot && other.endsAt == endsAt && other.copy == copy;

  @override
  int get hashCode => Object.hash(endsAt, copy);
}

/// Shows the workout outside the app while Train mode runs: the set being
/// done, or the rest countdown with its alerts, which sound even with the
/// app in the background or the screen locked.
abstract class RestAlerts {
  /// Buttons pressed on the notification.
  Stream<RestAction> get actions;

  /// Shows or updates the notification. For a rest it also (re)schedules
  /// the alerts.
  Future<void> show(RestSnapshot rest, RestAlertSettings settings);

  /// Removes the alerts still to come, and leaves the notification.
  Future<void> cancelAlerts();

  /// Removes the notification and any pending alert.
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
  Future<void> cancelAlerts() async {}

  @override
  Future<void> cancel() async {}
}

DateTime _now() => clock.now();

/// Keeps [RestAlerts] in step with Train mode.
///
/// Call [update] with the current snapshot every time it changes, and with
/// null once the workout ends. A rest that runs out on its own keeps its end
/// alert, so the sound is not cut. A rest that is skipped loses the alerts
/// still to come. Ending the workout ([update] with null, or [dispose])
/// removes everything.
class RestAlertsSync {
  RestAlertsSync(this.alerts, this.settings, {DateTime Function()? clock})
    : _clock = clock ?? _now {
    settings.addListener(_onSettings);
  }

  final RestAlerts alerts;
  final RestAlertSettings settings;
  final DateTime Function() _clock;
  RestSnapshot? _last;

  bool _restAhead(RestSnapshot? rest) {
    final endsAt = rest?.endsAt;
    return endsAt != null && endsAt.isAfter(_clock());
  }

  Future<void> update(RestSnapshot? rest) async {
    final last = _last;
    if (rest == null) {
      if (last == null) {
        return;
      }
      _last = null;
      await alerts.cancel();
      return;
    }
    if (rest == last) {
      return;
    }
    if (rest.resting && !_restAhead(rest)) {
      // A rest cut to zero: the next set comes right up.
      return;
    }
    _last = rest;
    if (!rest.resting && _restAhead(last)) {
      // The rest was skipped: its alerts must not sound.
      await alerts.cancelAlerts();
    }
    await alerts.show(rest, settings);
  }

  void _onSettings() {
    final last = _last;
    if (_restAhead(last)) {
      unawaited(alerts.show(last!, settings));
    }
  }

  Future<void> dispose() async {
    settings.removeListener(_onSettings);
    _last = null;
    await alerts.cancel();
  }
}
