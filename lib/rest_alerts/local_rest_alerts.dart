import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:gym_app/rest_alerts/rest_alert_schedule.dart';
import 'package:gym_app/rest_alerts/rest_alert_settings.dart';
import 'package:gym_app/rest_alerts/rest_alerts.dart';
import 'package:timezone/timezone.dart' as tz;

const _portName = 'kilo_rest_actions';

/// The notification that stays while Train mode runs: the set being done or
/// the rest countdown.
const _ongoingId = 4099;

/// The sound at the end of a rest.
const _restId = 4100;

/// Each heads-up gets its own id, so they do not replace each other.
int _warningId(int secondsLeft) => 4101 + secondsLeft;

const _timerChannelId = 'rest_timer';
const _icon = 'ic_stat_kilo';

/// The app logo, shown large in the notification.
const _logo = 'notification_logo';
const _brandColor = Color(0xFF1E6FD9);

/// Runs in a background isolate when a notification button is pressed while
/// the app is not in front. It hands the button to the app's main isolate.
@pragma('vm:entry-point')
void restNotificationBackgroundTap(NotificationResponse response) {
  IsolateNameServer.lookupPortByName(_portName)?.send(response.actionId);
}

/// Android notifications for the rest timer: an ongoing countdown with
/// −/+/skip buttons, a short sound 5 s before the end and another at the end.
/// The alerts are scheduled with the alarm manager, so they sound with the
/// app in the background or the screen locked.
class LocalRestAlerts implements RestAlerts {
  LocalRestAlerts({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  final _actions = StreamController<RestAction>.broadcast();
  final _port = ReceivePort();
  Future<bool>? _ready;
  var _exact = false;

  @override
  Stream<RestAction> get actions => _actions.stream;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<bool> _init() => _ready ??= _initialize();

  Future<bool> _initialize() async {
    IsolateNameServer.removePortNameMapping(_portName);
    IsolateNameServer.registerPortWithName(_port.sendPort, _portName);
    _port.listen((message) => _onAction(message as String?));
    final ok = await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_icon),
      ),
      onDidReceiveNotificationResponse: (response) =>
          _onAction(response.actionId),
      onDidReceiveBackgroundNotificationResponse: restNotificationBackgroundTap,
    );
    final android = _android;
    if (android != null) {
      await android.requestNotificationsPermission();
      _exact = await android.canScheduleExactNotifications() ?? false;
    }
    return ok ?? false;
  }

  void _onAction(String? id) {
    final action = RestAction.fromId(id);
    if (action != null) {
      _actions.add(action);
    }
  }

  @override
  Future<void> show(RestSnapshot rest, RestAlertSettings settings) async {
    if (!await _init()) {
      return;
    }
    final copy = rest.copy;
    final now = DateTime.now();
    final endsAt = rest.endsAt;
    await _plugin.show(
      id: _ongoingId,
      title: copy.title,
      body: copy.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _timerChannelId,
          copy.timerChannel,
          importance: Importance.low,
          priority: Priority.low,
          playSound: false,
          enableVibration: false,
          silent: true,
          ongoing: true,
          autoCancel: false,
          onlyAlertOnce: true,
          // The media layout is the large one, like a music player: the
          // logo as artwork, a big title and the buttons.
          styleInformation: const MediaStyleInformation(),
          largeIcon: const DrawableResourceAndroidBitmap(_logo),
          color: _brandColor,
          category: endsAt == null
              ? AndroidNotificationCategory.workout
              : AndroidNotificationCategory.stopwatch,
          visibility: NotificationVisibility.public,
          showWhen: endsAt != null,
          when: endsAt?.millisecondsSinceEpoch,
          usesChronometer: endsAt != null,
          chronometerCountDown: endsAt != null,
          actions: endsAt == null
              ? const []
              : [
                  AndroidNotificationAction(
                    RestAction.subtract.id,
                    copy.subtract,
                    cancelNotification: false,
                  ),
                  AndroidNotificationAction(
                    RestAction.add.id,
                    copy.add,
                    cancelNotification: false,
                  ),
                  AndroidNotificationAction(
                    RestAction.skip.id,
                    copy.skip,
                    cancelNotification: false,
                  ),
                ],
        ),
      ),
    );
    if (endsAt == null) {
      return;
    }
    await cancelAlerts();
    final schedule = restAlertSchedule(
      endsAt: endsAt,
      now: now,
      warnings: settings.warnings,
    );
    for (final alert in schedule) {
      final warning = alert.kind == RestAlertKind.warning;
      await _plugin.zonedSchedule(
        id: warning ? _warningId(alert.secondsLeft) : _restId,
        scheduledDate: tz.TZDateTime.from(alert.at, tz.UTC),
        title: warning ? copy.warningTitle(alert.secondsLeft) : copy.endTitle,
        body: copy.body,
        androidScheduleMode: _exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        notificationDetails: NotificationDetails(
          android: _alertDetails(alert.kind, copy, settings),
        ),
      );
    }
  }

  AndroidNotificationDetails _alertDetails(
    RestAlertKind kind,
    RestCopy copy,
    RestAlertSettings settings,
  ) {
    final warning = kind == RestAlertKind.warning;
    final sound = settings.sound;
    final vibration = settings.vibration;
    // Sound and vibration belong to the channel on Android 8+, so each
    // combination gets its own channel.
    final channel =
        'rest_${kind.name}_${sound ? 's' : 'm'}${vibration ? 'v' : 'n'}';
    return AndroidNotificationDetails(
      channel,
      copy.alertChannel,
      importance: sound || vibration ? Importance.high : Importance.low,
      priority: Priority.high,
      playSound: sound,
      sound: sound
          ? RawResourceAndroidNotificationSound(
              warning ? 'rest_warning' : 'rest_end',
            )
          : null,
      enableVibration: vibration,
      vibrationPattern: vibration
          ? Int64List.fromList(warning ? [0, 150] : [0, 300, 150, 300])
          : null,
      category: AndroidNotificationCategory.alarm,
      visibility: NotificationVisibility.public,
      timeoutAfter: warning ? 5000 : 15000,
    );
  }

  @override
  Future<void> cancel() async {
    if (_ready == null) {
      return;
    }
    await _plugin.cancel(id: _ongoingId);
    await cancelAlerts();
  }

  @override
  Future<void> cancelAlerts() async {
    if (_ready == null) {
      return;
    }
    await _plugin.cancel(id: _restId);
    for (final seconds in restWarningChoices) {
      await _plugin.cancel(id: _warningId(seconds));
    }
  }
}

/// Notifications on the phone, nothing on the desktop window or in tests.
RestAlerts platformRestAlerts() {
  if (!kIsWeb && Platform.isAndroid) {
    return LocalRestAlerts();
  }
  return NoopRestAlerts();
}
