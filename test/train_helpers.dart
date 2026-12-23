import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/widgets/rep_range.dart';

/// Picks an entry of the ⋮ menu of the train screen.
Future<void> tapTrainMenu(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(const Key('autopilot-more')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.tap(find.byKey(Key(key)));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// Swipes to the next set (or the previous one) on the train screen.
Future<void> swipeSet(WidgetTester tester, {required bool forward}) async {
  await tester.fling(
    find.byKey(const Key('autopilot-swipe')),
    Offset(forward ? -300 : 300, 0),
    1000,
  );
  await tester.pump();
}

/// The weight and the reps of the set on the train screen.
void expectTrainSet(WidgetTester tester, String load, int reps) {
  expect(
    tester.widget<Text>(find.byKey(const Key('autopilot-load'))).data,
    load,
  );
  expect(
    tester
        .widget<RepRangeRuler>(find.byKey(const Key('autopilot-rep-ruler')))
        .value,
    reps,
  );
}
