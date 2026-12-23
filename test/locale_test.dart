import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/locale_controller.dart';
import 'package:gym_app/widgets/strength_set_row.dart';

void main() {
  test('system language uses Spanish only when the platform is Spanish', () {
    final controller = LocaleController();
    expect(controller.resolve(const Locale('es', 'ES')).languageCode, 'es');
    expect(controller.resolve(const Locale('es')).languageCode, 'es');
    expect(controller.resolve(const Locale('en', 'US')).languageCode, 'en');
    expect(controller.resolve(const Locale('fr')).languageCode, 'en');

    controller.setLanguage(AppLanguage.spanish);
    expect(controller.resolve(const Locale('en')).languageCode, 'es');

    controller.setLanguage(AppLanguage.english);
    expect(controller.resolve(const Locale('es')).languageCode, 'en');
  });

  test('Spanish weights use a decimal comma', () {
    const spanish = AppStrings(Locale('es'));
    const english = AppStrings(Locale('en'));
    expect(spanish.weightWithUnit(77.5), '77,5 kg');
    expect(english.weightWithUnit(77.5), '77.5 kg');
    expect(spanish.number(8.5), '8,5');
    expect(spanish.parseWeightText('77,5'), 77.5);
    expect(
      strengthSetLabel(-12.5, 8, exercise: Exercise.pullUp, strings: spanish),
      '−12,5 kg × 8',
    );
  });

  test('built-in lifts keep a recognizable Spanish name', () {
    const spanish = AppStrings(Locale('es'));
    expect(spanish.exerciseName(Exercise.squat), 'Sentadilla');
    expect(spanish.exerciseName(Exercise.benchPress), 'Press de banca');
    expect(spanish.exerciseName(Exercise.deadlift), 'Peso muerto');
    expect(spanish.exerciseName(Exercise.overheadPress), 'Press militar');
    expect(spanish.exerciseName(Exercise.barbellRow), 'Remo con barra');
    expect(spanish.exerciseName(Exercise.hipThrust), 'Hip thrust');
    expect(spanish.exerciseName(Exercise.arnoldPress), 'Press Arnold');
    expect(spanish.exerciseName(Exercise.latPulldown), 'Jalón al pecho');
    expect(spanish.exerciseName(Exercise.cableCurl), 'Curl en polea');
    expect(spanish.exerciseName(Exercise.tricepsPushdown), 'Jalón de tríceps');
    expect(spanish.text('All'), 'Todos');
    expect(spanish.muscleGroup(MuscleGroup.chest), 'Pecho');
    expect(spanish.muscleGroup(MuscleGroup.back), 'Espalda');
    expect(spanish.equipment(Equipment.cable), 'Polea');
    expect(spanish.equipment(Equipment.barbell), 'Barra');
    expect(spanish.equipment(Equipment.dumbbell), 'Mancuernas');
    for (final exercise in Exercise.builtIn) {
      expect(
        spanish.exerciseName(exercise),
        isNot(exercise.label),
        reason: exercise.storageKey,
      );
    }

    final custom = Exercise(
      storageKey: 'custom_face_pull',
      label: 'Face Pull',
      muscleGroup: MuscleGroup.shoulders,
      equipment: Equipment.dumbbell,
      custom: true,
    );
    expect(spanish.exerciseName(custom), 'Face Pull');
  });

  testWidgets('the drawer switches the UI to Spanish', (tester) async {
    await tester.pumpWidget(const GymApp());
    await tester.pumpAndSettle();

    expect(find.text('Kilofy'), findsOneWidget);
    expect(find.text('Create your first routine'), findsOneWidget);

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await _showInDrawer(tester, const Key('language-spanish'));
    await tester.tap(find.byKey(const Key('language-spanish')));
    await tester.pumpAndSettle();

    expect(find.text('Crea tu primera rutina'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Idioma'),
      -100,
      scrollable: find
          .descendant(
            of: find.byType(Drawer),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Idioma'), findsOneWidget);
    await _showInDrawer(tester, const Key('language-english'));
    expect(find.text('Español'), findsOneWidget);

    await tester.tap(find.byKey(const Key('language-english')));
    await tester.pumpAndSettle();

    expect(find.text('Create your first routine'), findsOneWidget);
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
