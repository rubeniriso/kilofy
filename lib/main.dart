import 'package:flutter/widgets.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/app_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await AppPreferences.openOnDevice();
  runApp(
    GymApp(
      themeMode: preferences.themeMode,
      locale: preferences.locale,
      weightUnit: preferences.weightUnit,
      restAlertSettings: preferences.restAlerts,
      backupSettings: preferences.backup,
      healthSettings: preferences.health,
      homeTips: preferences.homeTips,
      updateSettings: preferences.updates,
    ),
  );
}
