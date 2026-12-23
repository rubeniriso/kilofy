import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/theme_mode_controller.dart';

import 'nav_helpers.dart';

void main() {
  testWidgets('Home is empty and the bottom bar switches tabs', (
    tester,
  ) async {
    await tester.pumpWidget(const GymApp());
    await tester.pumpAndSettle();

    expect(find.text('Kilofy'), findsOneWidget);
    expect(find.text('Create your first routine'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.text('Create your first routine')))
          .useMaterial3,
      isTrue,
    );

    await openTab(tester, 'plan');
    expect(find.text('No routines yet.'), findsOneWidget);

    // Back from any tab goes to Today first.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Create your first routine'), findsOneWidget);

    await openTab(tester, 'progress');
    await openTab(tester, 'more');
    expect(find.byKey(const Key('more-exercises')), findsOneWidget);
    await openTab(tester, '');
    expect(find.text('Kilofy'), findsOneWidget);
    expect(find.text('Create your first routine'), findsOneWidget);
  });

  testWidgets('the screens opened from a tab have no bottom bar', (
    tester,
  ) async {
    await tester.pumpWidget(const GymApp());
    await tester.pumpAndSettle();
    await openMore(tester, 'exercises');
    expect(find.byType(NavigationBar), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('more-exercises')), findsOneWidget);
  });

  testWidgets('a New routine button sits below the last routine', (
    tester,
  ) async {
    await tester.pumpWidget(GymApp(clock: () => DateTime(2026, 11, 2)));
    await tester.pumpAndSettle();

    // Home without routines still offers it.
    expect(find.text('Create your first routine'), findsOneWidget);
    expect(find.byKey(const Key('new-routine')), findsOneWidget);
    await tester.tap(find.byKey(const Key('new-routine')));
    await tester.pumpAndSettle();
    final empty = find.byKey(const ValueKey('program-empty'));
    await tester.scrollUntilVisible(
      empty,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(empty);
    await tester.pumpAndSettle();
    await tester.tap(empty);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Push');
    await tester.tap(find.widgetWithText(TextButton, 'Create'));
    await tester.pumpAndSettle();
    // Its editor replaced the steps, so back returns to Home.
    expect(find.text('Typical week'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await openRoutines(tester);

    final button = find.byKey(const Key('new-routine'));
    expect(button, findsOneWidget);
    expect(
      tester.getTopLeft(button).dy,
      greaterThan(tester.getBottomLeft(find.text('Push')).dy),
    );
  });

  testWidgets('theme follows the system until the switch overrides it', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    final themeMode = ThemeModeController();
    await tester.pumpWidget(GymApp(themeMode: themeMode));
    await tester.pumpAndSettle();

    Brightness brightness() {
      return Theme.of(tester.element(find.byType(NavigationBar)))
          .brightness;
    }

    expect(themeMode.mode, ThemeMode.system);
    expect(brightness(), Brightness.dark);

    await openMore(tester, 'theme');
    await tester.tap(find.byKey(const Key('theme-light')));
    await tester.pumpAndSettle();

    expect(themeMode.mode, ThemeMode.light);
    expect(brightness(), Brightness.light);

    await openMore(tester, 'theme');
    await tester.tap(find.byKey(const Key('theme-dark')));
    await tester.pumpAndSettle();

    expect(themeMode.mode, ThemeMode.dark);
    expect(brightness(), Brightness.dark);

    await openMore(tester, 'theme');
    await tester.tap(find.byKey(const Key('theme-system')));
    await tester.pumpAndSettle();

    expect(themeMode.mode, ThemeMode.system);
    expect(brightness(), Brightness.dark);
  });
}
