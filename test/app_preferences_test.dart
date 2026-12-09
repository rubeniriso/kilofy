import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app_preferences.dart';
import 'package:gym_app/locale_controller.dart';

void main() {
  late Directory directory;
  late File file;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('prefs');
    file = File('${directory.path}/preferences.json');
  });

  tearDown(() => directory.deleteSync(recursive: true));

  test('choices survive a restart', () async {
    final first = AppPreferences(file);
    await first.load();
    expect(first.themeMode.mode, ThemeMode.system);
    expect(first.locale.language, AppLanguage.system);

    first.themeMode.setMode(ThemeMode.dark);
    first.locale.setLanguage(AppLanguage.spanish);
    first.restAlerts.setSound(false);
    first.restAlerts.setWarning(5, false);
    first.restAlerts.setWarning(10, true);
    await first.flush();
    first.dispose();

    final second = AppPreferences(file);
    await second.load();
    expect(second.themeMode.mode, ThemeMode.dark);
    expect(second.locale.language, AppLanguage.spanish);
    expect(second.restAlerts.sound, isFalse);
    expect(second.restAlerts.vibration, isTrue);
    expect(second.restAlerts.warnings, {10});
    second.dispose();
  });

  test('a broken file keeps the defaults and is overwritten', () async {
    file.writeAsStringSync('{not json');
    final preferences = AppPreferences(file);
    await preferences.load();
    expect(preferences.themeMode.mode, ThemeMode.system);

    preferences.themeMode.setMode(ThemeMode.light);
    await preferences.flush();
    expect(file.readAsStringSync(), contains('"theme":"light"'));
    preferences.dispose();
  });
}
