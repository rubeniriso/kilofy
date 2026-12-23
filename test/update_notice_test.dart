import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/app_preferences.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/updates/update_gateway.dart';
import 'package:gym_app/updates/update_settings.dart';

import 'nav_helpers.dart';

class FakeUpdates implements UpdateGateway {
  FakeUpdates(this.version);

  int? version;
  var works = true;
  var checks = 0;
  var updates = 0;

  @override
  Future<int?> availableVersion() async {
    checks++;
    return version;
  }

  @override
  Future<bool> update() async {
    updates++;
    return works;
  }
}

final _notice = find.byKey(const Key('update-notice'));

void main() {
  late DateTime now;

  setUp(() => now = DateTime(2026, 11, 2, 10));

  Future<void> pump(
    WidgetTester tester,
    FakeUpdates updates, {
    UpdateSettings? settings,
    AppDatabase? database,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      GymApp(
        database: database,
        clock: () => now,
        updates: updates,
        updateSettings: settings,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> reopen(WidgetTester tester) async {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('says nothing when the app is up to date', (tester) async {
    await pump(tester, FakeUpdates(null));
    expect(_notice, findsNothing);
    await openTab(tester, 'more');
    expect(find.byKey(const Key('more-update')), findsNothing);
  });

  testWidgets('a new version can be installed from Home', (tester) async {
    final updates = FakeUpdates(7);
    await pump(tester, updates);
    expect(_notice, findsOneWidget);

    await tester.tap(find.byKey(const Key('update-now')));
    await tester.pumpAndSettle();
    expect(updates.updates, 1);
    expect(find.byType(SnackBar), findsNothing);

    updates.works = false;
    await tester.tap(find.byKey(const Key('update-now')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.text('Could not update. Try from Google Play.'),
      findsOneWidget,
    );
  });

  testWidgets('"Not now" lasts until the next version', (tester) async {
    final updates = FakeUpdates(7);
    final settings = UpdateSettings();
    await pump(tester, updates, settings: settings);
    await tester.tap(find.byKey(const Key('update-later')));
    await tester.pumpAndSettle();
    expect(_notice, findsNothing);
    expect(settings.dismissed, 7);

    // More still offers it.
    await openTab(tester, 'more');
    await tester.tap(find.byKey(const Key('more-update')));
    await tester.pumpAndSettle();
    expect(updates.updates, 1);

    await openTab(tester, '');
    expect(_notice, findsNothing);
    updates.version = 8;
    now = now.add(const Duration(hours: 7));
    await reopen(tester);
    expect(_notice, findsOneWidget);
  });

  testWidgets('coming back asks the store again only after a while', (
    tester,
  ) async {
    final updates = FakeUpdates(null);
    await pump(tester, updates);
    expect(updates.checks, 1);
    await reopen(tester);
    expect(updates.checks, 1);
    now = now.add(const Duration(hours: 6));
    updates.version = 7;
    await reopen(tester);
    expect(updates.checks, 2);
    expect(_notice, findsOneWidget);
  });

  testWidgets('waits while a workout runs', (tester) async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    await GymRepository(database).createFromTemplate(
      name: 'StrongLifts',
      anchorMonday: DateTime(2026, 11, 2),
      startWeightsKg: {
        Exercise.squat: 20,
        Exercise.deadlift: 40,
        Exercise.benchPress: 20,
        Exercise.overheadPress: 20,
        Exercise.barbellRow: 30,
      },
    );
    await pump(tester, FakeUpdates(7), database: database);
    expect(_notice, findsOneWidget);

    await tester.tap(find.text('Train'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('autopilot-start')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('nav-')), findsOneWidget);
    expect(_notice, findsNothing);
  });

  test('the update put off survives a restart', () async {
    final directory = Directory.systemTemp.createTempSync('updates');
    addTearDown(() => directory.deleteSync(recursive: true));
    final file = File('${directory.path}/preferences.json');
    final first = AppPreferences(file);
    await first.load();
    first.updates.dismiss(7);
    await first.flush();
    first.dispose();

    final second = AppPreferences(file);
    await second.load();
    expect(second.updates.dismissed, 7);
    second.dispose();
  });
}
