import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gym_app/backup/backup_settings.dart';
import 'package:gym_app/home_tips_controller.dart';
import 'package:gym_app/integrations/health_settings.dart';
import 'package:gym_app/locale_controller.dart';
import 'package:gym_app/rest_alerts/rest_alert_settings.dart';
import 'package:gym_app/domain/units.dart';
import 'package:gym_app/theme_mode_controller.dart';
import 'package:gym_app/updates/update_settings.dart';
import 'package:gym_app/weight_unit_controller.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Theme, language and rest alert choices kept in a small JSON file, so they
/// survive closing the app. [load] runs before the first frame, so the app
/// opens with the saved theme and language right away.
class AppPreferences {
  AppPreferences(this.file);

  final File file;

  final themeMode = ThemeModeController();
  final locale = LocaleController();
  final restAlerts = RestAlertSettings();
  final weightUnit = WeightUnitController();
  final backup = BackupSettings();
  final health = HealthSettings();
  final homeTips = HomeTipsController();
  final updates = UpdateSettings();

  Future<void> _pending = Future.value();

  static Future<AppPreferences> openOnDevice() async {
    final directory = await getApplicationDocumentsDirectory();
    final preferences = AppPreferences(
      File(p.join(directory.path, 'preferences.json')),
    );
    await preferences.load();
    return preferences;
  }

  /// Reads the file into the controllers and saves every later change.
  /// A missing or broken file leaves the defaults.
  Future<void> load() async {
    try {
      if (await file.exists()) {
        final data = jsonDecode(await file.readAsString());
        if (data is Map<String, dynamic>) {
          apply(data);
        }
      }
    } on Object catch (error) {
      debugPrint('Could not read preferences: $error');
    }
    themeMode.addListener(_save);
    locale.addListener(_save);
    restAlerts.addListener(_save);
    weightUnit.addListener(_save);
    backup.addListener(_save);
    health.addListener(_save);
    homeTips.addListener(_save);
    updates.addListener(_save);
  }

  @visibleForTesting
  void apply(Map<String, dynamic> data) {
    applyPreferences(
      data,
      themeMode: themeMode,
      locale: locale,
      restAlerts: restAlerts,
      weightUnit: weightUnit,
    );
    if (data['backup'] case final Map<String, dynamic> saved) {
      backup.apply(saved);
    }
    if (data['health'] case final Map<String, dynamic> saved) {
      health.apply(saved);
    }
    if (data['homeTips'] case final Map<String, dynamic> saved) {
      homeTips.apply(saved);
    }
    if (data['updates'] case final Map<String, dynamic> saved) {
      updates.apply(saved);
    }
  }

  Map<String, dynamic> toJson() => {
    ...preferencesToJson(
      themeMode: themeMode,
      locale: locale,
      restAlerts: restAlerts,
      weightUnit: weightUnit,
    ),
    'backup': backup.toJson(),
    'health': health.toJson(),
    'homeTips': homeTips.toJson(),
    'updates': updates.toJson(),
  };

  /// Writes are chained so an older snapshot never lands after a newer one.
  void _save() {
    final text = jsonEncode(toJson());
    _pending = _pending.then((_) async {
      try {
        await file.parent.create(recursive: true);
        final temp = File('${file.path}.tmp');
        await temp.writeAsString(text, flush: true);
        await temp.rename(file.path);
      } on Object catch (error) {
        debugPrint('Could not save preferences: $error');
      }
    });
  }

  /// Completes once every change so far is on disk.
  Future<void> flush() => _pending;

  void dispose() {
    themeMode.dispose();
    locale.dispose();
    restAlerts.dispose();
    weightUnit.dispose();
    backup.dispose();
    health.dispose();
    homeTips.dispose();
    updates.dispose();
  }
}

/// The choices a backup carries: theme, language and rest alerts.
Map<String, dynamic> preferencesToJson({
  required ThemeModeController themeMode,
  required LocaleController locale,
  required RestAlertSettings restAlerts,
  WeightUnitController? weightUnit,
}) => {
  if (weightUnit != null) 'weightUnit': weightUnit.unit.label,
  'theme': themeMode.mode.name,
  'language': locale.language.name,
  'restSound': restAlerts.sound,
  'restVibration': restAlerts.vibration,
  'restWarnings': (restAlerts.warnings.toList()..sort()),
  'holdPrepSeconds': restAlerts.prepSeconds,
};

/// Applies what [preferencesToJson] wrote. Unknown values are skipped.
void applyPreferences(
  Map<String, dynamic> data, {
  required ThemeModeController themeMode,
  required LocaleController locale,
  required RestAlertSettings restAlerts,
  WeightUnitController? weightUnit,
}) {
  if (data['weightUnit'] case final String unit) {
    weightUnit?.setUnit(WeightUnit.fromStorage(unit));
  }
  final theme = ThemeMode.values.asNameMap()[data['theme']];
  if (theme != null) {
    themeMode.setMode(theme);
  }
  final language = AppLanguage.values.asNameMap()[data['language']];
  if (language != null) {
    locale.setLanguage(language);
  }
  if (data['restSound'] case final bool sound) {
    restAlerts.setSound(sound);
  }
  if (data['restVibration'] case final bool vibration) {
    restAlerts.setVibration(vibration);
  }
  if (data['holdPrepSeconds'] case final int seconds) {
    restAlerts.setPrepSeconds(seconds);
  }
  if (data['restWarnings'] case final List<dynamic> warnings) {
    final wanted = warnings.whereType<int>().toSet();
    for (final seconds in {...restAlerts.warnings, ...wanted}) {
      restAlerts.setWarning(seconds, wanted.contains(seconds));
    }
  }
}
