import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/rest_alerts/local_rest_alerts.dart';
import 'package:gym_app/rest_alerts/rest_alert_schedule.dart';
import 'package:gym_app/rest_alerts/rest_alert_settings.dart';
import 'package:gym_app/rest_alerts/rest_alerts.dart';

final restAlertSettingsProvider = Provider<RestAlertSettings>((ref) {
  final settings = RestAlertSettings();
  ref.onDispose(settings.dispose);
  return settings;
});

/// Notifications for the rest timer. Tests and the desktop window get a
/// version that does nothing.
final restAlertsProvider = Provider<RestAlerts>((ref) => platformRestAlerts());

/// Text for the Train notification during a rest that ends at [endsAt].
/// [upNext] is the line about what comes next, if anything.
RestCopy restCopy(AppStrings s, {required DateTime endsAt, String? upNext}) {
  return _copy(
    s,
    title: s.restUntil(endsAt),
    body: upNext ?? s.text('Last set'),
  );
}

/// Text for the Train notification while a set is being done.
RestCopy setCopy(AppStrings s, {required String title, required String body}) {
  return _copy(s, title: title, body: body);
}

RestCopy _copy(AppStrings s, {required String title, required String body}) {
  return RestCopy(
    title: title,
    body: body,
    warningTemplate: s.text('Rest ends in {s} s'),
    endTitle: s.text('Rest is over'),
    subtract: '−$restNotificationStep s',
    add: '+$restNotificationStep s',
    skip: s.text('Skip'),
    timerChannel: s.text('Rest timer'),
    alertChannel: s.text('Rest alerts'),
  );
}

/// Get-ready lengths offered before automatic timed sets.
const holdPrepChoices = [0, 3, 5, 10];

/// Text for the Train notification while a timed set counts down.
RestCopy holdCopy(
  AppStrings s, {
  required DateTime endsAt,
  required String exercise,
}) {
  return RestCopy(
    title: '$exercise · ${s.holdUntil(endsAt)}',
    body: s.text('Timed set'),
    warningTemplate: s.text('Set ends in {s} s'),
    endTitle: s.text('Time is up'),
    subtract: '−$restNotificationStep s',
    add: '+$restNotificationStep s',
    skip: s.text('Finish'),
    timerChannel: s.text('Rest timer'),
    alertChannel: s.text('Rest alerts'),
  );
}

/// Sound and vibration switches for the drawer.
class RestAlertSettingsTiles extends ConsumerWidget {
  const RestAlertSettingsTiles({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(restAlertSettingsProvider);
    final s = context.s;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SwitchListTile(
            key: const Key('rest-sound'),
            secondary: const Icon(Icons.volume_up_outlined),
            title: Text(s.text('Sound')),
            value: settings.sound,
            onChanged: settings.setSound,
          ),
          SwitchListTile(
            key: const Key('rest-vibration'),
            secondary: const Icon(Icons.vibration),
            title: Text(s.text('Vibration')),
            value: settings.vibration,
            onChanged: settings.setVibration,
          ),
          ListTile(
            leading: const Icon(Icons.notifications_active_outlined),
            title: Text(s.text('Heads-up before the end')),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final seconds in restWarningChoices)
                    FilterChip(
                      key: Key('rest-warning-$seconds'),
                      label: Text('$seconds s'),
                      selected: settings.warnings.contains(seconds),
                      onSelected: (on) => settings.setWarning(seconds, on),
                    ),
                ],
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.timer_outlined),
            title: Text(s.text('Get ready before timed sets')),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final seconds in holdPrepChoices)
                    ChoiceChip(
                      key: Key('hold-prep-$seconds'),
                      label: Text('$seconds s'),
                      selected: settings.prepSeconds == seconds,
                      onSelected: (_) => settings.setPrepSeconds(seconds),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
