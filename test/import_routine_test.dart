import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/backup/backup_files.dart';

import 'backup_test.dart' show FakeFiles;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final template = jsonEncode({
    'format': 'gym-template',
    'name': 'Torso de Ana',
    'workouts': <Object>[],
  });

  testWidgets('imports a routine from a .json file', (tester) async {
    final files = FakeFiles()..toPick = _file(template);
    await _openImport(tester, files);

    await tester.tap(find.byKey(const Key('import-file')));
    await _settle(tester);

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Torso de Ana'), findsWidgets);
  });

  testWidgets('imports a routine from pasted text', (tester) async {
    await _openImport(tester, FakeFiles());

    await tester.enterText(find.byKey(const Key('import-text')), template);
    await tester.tap(find.widgetWithText(TextButton, 'Import'));
    await _settle(tester);

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Torso de Ana'), findsWidgets);
  });

  testWidgets('a wrong file or a cancelled picker keeps the dialog open', (
    tester,
  ) async {
    final files = FakeFiles();
    await _openImport(tester, files);
    final pick = find.byKey(const Key('import-file'));
    final error = find.text('That file is not a template.');

    await tester.tap(pick);
    await _settle(tester);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(error, findsNothing);

    for (final wrong in ['not json', '[]', '{"format":"other"}']) {
      files.toPick = _file(wrong);
      await tester.tap(pick);
      await _settle(tester);
      expect(error, findsOneWidget, reason: wrong);
    }
    files.toPick = PickedBackup('photo.json', utf8.encode('é').sublist(1));
    await tester.tap(pick);
    await _settle(tester);
    expect(error, findsOneWidget);

    files.toPick = _file(template);
    await tester.tap(pick);
    await _settle(tester);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Torso de Ana'), findsWidgets);
  });
}

PickedBackup _file(String text) =>
    PickedBackup('rutina.json', utf8.encode(text));

Future<void> _openImport(WidgetTester tester, FakeFiles files) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    GymApp(clock: () => DateTime(2026, 11, 2), backupFiles: files),
  );
  await tester.pumpAndSettle();
  final button = find.text('Import routine');
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}
