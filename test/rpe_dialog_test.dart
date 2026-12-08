import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/widgets/strength_set_row.dart';

void main() {
  Future<EditedSet?> open(WidgetTester tester, {required bool askRpe}) async {
    EditedSet? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await editStrengthSet(
                context,
                weightKg: 60,
                reps: 5,
                askRpe: askRpe,
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    if (askRpe) {
      await tester.enterText(find.byKey(const Key('edit-set-rpe')), '8.5');
    }
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('the set dialog asks for RPE only in advanced mode', (
    tester,
  ) async {
    final plain = await open(tester, askRpe: false);
    expect(find.byKey(const Key('edit-set-rpe')), findsNothing);
    expect(plain!.rpe, isNull);

    final advanced = await open(tester, askRpe: true);
    expect(advanced!.rpe, 8.5);
    expect(advanced.weightKg, 60);
  });

  testWidgets('the set sheet steps weight and reps with − and +', (
    tester,
  ) async {
    EditedSet? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await editStrengthSet(context, weightKg: 60, reps: 5);
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    await tester.tap(find.byKey(const Key('edit-set-weight-plus')));
    await tester.tap(find.byKey(const Key('edit-set-reps-minus')));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(result!.weightKg, 62.5);
    expect(result!.reps, 4);
  });
}
