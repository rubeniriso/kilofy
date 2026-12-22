import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/theme_mode_controller.dart';

void main() {
  testWidgets('Home is empty and the drawer opens Routines from the left', (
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

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();

    expect(find.byType(Drawer), findsOneWidget);
    expect(tester.getRect(find.byType(Drawer)).left, 0);
    expect(
      Directionality.of(tester.element(find.byType(Drawer))),
      TextDirection.ltr,
    );

    await tester.tap(find.widgetWithText(ListTile, 'Routines'));
    await tester.pumpAndSettle();

    expect(find.text('Routines'), findsOneWidget);
    expect(find.text('No routines yet.'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Kilofy'), findsOneWidget);
    expect(find.text('Create your first routine'), findsOneWidget);

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Routines'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Home'));
    await tester.pumpAndSettle();

    expect(find.text('Kilofy'), findsOneWidget);
    expect(find.text('Create your first routine'), findsOneWidget);
    expect(find.byType(Drawer), findsNothing);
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
    expect(find.text('Workouts'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Routines'));
    await tester.pumpAndSettle();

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
      return Theme.of(tester.element(find.text('Create your first routine')))
          .brightness;
    }

    expect(themeMode.mode, ThemeMode.system);
    expect(brightness(), Brightness.dark);

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await _showInDrawer(tester, const Key('theme-light'));
    await tester.tap(find.byKey(const Key('theme-light')));
    await tester.pumpAndSettle();

    expect(themeMode.mode, ThemeMode.light);
    expect(brightness(), Brightness.light);

    await tester.tap(find.byKey(const Key('theme-dark')));
    await tester.pumpAndSettle();

    expect(themeMode.mode, ThemeMode.dark);
    expect(brightness(), Brightness.dark);

    await tester.tap(find.byKey(const Key('theme-system')));
    await tester.pumpAndSettle();

    expect(themeMode.mode, ThemeMode.system);
    expect(brightness(), Brightness.dark);
  });
}

Future<void> _showInDrawer(WidgetTester tester, Key key) async {
  await tester.scrollUntilVisible(
    find.byKey(key),
    200,
    scrollable: find
        .descendant(of: find.byType(Drawer), matching: find.byType(Scrollable))
        .first,
  );
  await tester.pumpAndSettle();
}
