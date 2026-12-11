import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:gym_app/integrations/home_widget_data.dart';
import 'package:home_widget/home_widget.dart';

/// Link the widget's «Train» button opens.
final trainUri = Uri.parse('kilo://train');

/// Home screen widgets. Tests and desktop use [NoHomeWidget].
abstract class HomeWidgetGateway {
  Future<void> publish(WidgetSnapshot snapshot, {required DateTime nextDay});

  /// The link the app was opened from, if a widget opened it.
  Future<Uri?> launchedFrom();

  /// Links tapped in a widget while the app runs.
  Stream<Uri?> get clicks;
}

class NoHomeWidget implements HomeWidgetGateway {
  const NoHomeWidget();

  @override
  Future<void> publish(
    WidgetSnapshot snapshot, {
    required DateTime nextDay,
  }) async {}

  @override
  Future<Uri?> launchedFrom() async => null;

  @override
  Stream<Uri?> get clicks => const Stream.empty();
}

class AndroidHomeWidget implements HomeWidgetGateway {
  const AndroidHomeWidget();

  static const _providers = [
    'com.example.gym_app.TodayWidgetProvider',
    'com.example.gym_app.WeekWidgetProvider',
  ];

  static bool get supported => Platform.isAndroid;

  @override
  Future<void> publish(
    WidgetSnapshot snapshot, {
    required DateTime nextDay,
  }) async {
    try {
      for (final MapEntry(:key, :value) in snapshot.toData().entries) {
        await HomeWidget.saveWidgetData<Object>(key, value);
      }
      for (final provider in _providers) {
        await HomeWidget.updateWidget(qualifiedAndroidName: provider);
      }
      // Redraw just after midnight: the widget then shows tomorrow's values.
      for (final provider in _providers) {
        await HomeWidget.scheduleWidgetUpdates([
          nextDay.add(const Duration(minutes: 1)),
        ], qualifiedAndroidName: provider);
      }
    } on Object catch (error) {
      debugPrint('Home widget update failed: $error');
    }
  }

  @override
  Future<Uri?> launchedFrom() async {
    try {
      return await HomeWidget.initiallyLaunchedFromHomeWidget();
    } on Object {
      return null;
    }
  }

  @override
  Stream<Uri?> get clicks => HomeWidget.widgetClicked;
}
