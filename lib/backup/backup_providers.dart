import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/app_preferences.dart';
import 'package:gym_app/backup/backup_files.dart';
import 'package:gym_app/backup/backup_service.dart';
import 'package:gym_app/backup/backup_settings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/rest_alerts/rest_alert_providers.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

final backupSettingsProvider = Provider<BackupSettings>((ref) {
  final settings = BackupSettings();
  ref.onDispose(settings.dispose);
  return settings;
});

/// System pickers and the share sheet. Tests pass a fake.
final backupFilesProvider = Provider<BackupFiles>(
  (ref) => PlatformBackupFiles(),
);

final backupServiceProvider = FutureProvider<BackupService>((ref) async {
  final db = await ref.watch(databaseProvider.future);
  final themeMode = ref.watch(themeModeControllerProvider);
  final locale = ref.watch(localeControllerProvider);
  final weightUnit = ref.watch(weightUnitControllerProvider);
  final restAlerts = ref.watch(restAlertSettingsProvider);
  final testing = Platform.environment.containsKey('FLUTTER_TEST');
  return BackupService(
    db: db,
    settings: ref.watch(backupSettingsProvider),
    files: ref.watch(backupFilesProvider),
    clock: ref.watch(clockProvider),
    safetyDirectory: testing
        ? null
        : Directory(
            p.join((await getApplicationDocumentsDirectory()).path, 'backups'),
          ),
    readPreferences: () => preferencesToJson(
      themeMode: themeMode,
      locale: locale,
      restAlerts: restAlerts,
      weightUnit: weightUnit,
    ),
    applyPreferences: (data) => applyPreferences(
      data,
      themeMode: themeMode,
      locale: locale,
      restAlerts: restAlerts,
      weightUnit: weightUnit,
    ),
  );
});
