import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/widgets/bottom_sheet.dart';

void main() {
  const navBar = 48.0;

  Future<void> openSheet(WidgetTester tester, {double keyboard = 0}) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(bottom: navBar);
    tester.view.viewPadding = const FakeViewPadding(bottom: navBar);
    tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showAppBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (context) => Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.viewInsetsOf(context).bottom,
                  ),
                  child: FilledButton(
                    key: const Key('save'),
                    onPressed: () {},
                    child: const Text('Save'),
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('sheet buttons stay above the system navigation bar', (
    tester,
  ) async {
    await openSheet(tester);
    final save = tester.getRect(find.byKey(const Key('save')));
    expect(save.bottom, lessThanOrEqualTo(800 - navBar));
  });

  testWidgets('the keyboard does not add the navigation bar twice', (
    tester,
  ) async {
    await openSheet(tester, keyboard: 300);
    final save = tester.getRect(find.byKey(const Key('save')));
    expect(save.bottom, closeTo(800 - 300, 1));
  });
}
