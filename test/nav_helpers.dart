import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Opens a tab of the bottom bar: '' (Today), 'plan', 'progress' or 'more'.
Future<void> openTab(WidgetTester tester, String tab) async {
  await tester.tap(find.byKey(Key('nav-$tab')));
  await tester.pumpAndSettle();
}

/// Opens a screen listed on More, such as 'exercises' or 'backup'.
Future<void> openMore(WidgetTester tester, String entry) async {
  await openTab(tester, 'more');
  final row = find.byKey(Key('more-$entry'));
  await tester.scrollUntilVisible(
    row,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(row);
  await tester.pumpAndSettle();
  await tester.tap(row);
  await tester.pumpAndSettle();
}

/// Opens the list of routines from Plan. Without a current routine Plan is
/// the list.
Future<void> openRoutines(WidgetTester tester) async {
  await openTab(tester, 'plan');
  final change = find.byKey(const Key('plan-change-routine'));
  if (change.evaluate().isNotEmpty) {
    await tester.tap(change);
    await tester.pumpAndSettle();
  }
}

/// Shows this week (0), the month (1) or the routine itself (2) of the
/// routine on screen.
Future<void> openRoutineView(WidgetTester tester, int view) async {
  await tester.tap(find.byKey(Key('routine-view-$view')));
  await tester.pumpAndSettle();
}

/// Opens an entry of the ⋮ menu of the routine on screen.
Future<void> tapRoutineMenu(WidgetTester tester, String entry) async {
  await tester.tap(find.byKey(const Key('routine-more')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(entry)));
  await tester.pumpAndSettle();
}

/// Picks [value] in one of the catalog's filter menus.
Future<void> pickFilter(WidgetTester tester, String name, String value) async {
  await tester.tap(find.byKey(Key('filter-$name')));
  await tester.pumpAndSettle();
  final option = find.byKey(Key('$name-$value')).last;
  await tester.ensureVisible(option);
  await tester.tap(option);
  await tester.pumpAndSettle();
}
