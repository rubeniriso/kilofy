import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app.dart';
import 'package:gym_app/backup/backup_settings.dart';

import 'backup_test.dart' show FakeFiles;

void main() {
  testWidgets('drawer opens the backup screen and a backup shows its totals', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final files = FakeFiles();
    final settings = BackupSettings();
    await tester.pumpWidget(
      GymApp(
        clock: () => DateTime(2026, 12, 11, 20, 14),
        backupFiles: files,
        backupSettings: settings,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('drawer-backup')));
    await tester.pumpAndSettle();

    expect(find.text('No backup yet'), findsOneWidget);
    await tester.tap(find.byKey(const Key('backup-now')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('backup-save')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(files.saved.keys, ['kilo-2026-12-11.json']);
    expect(find.text('Today'), findsOneWidget);
    expect(find.byKey(const Key('backup-totals')), findsOneWidget);

    await tester.tap(find.byKey(const Key('backup-weekly')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(settings.weekly, isTrue);
    expect(find.text('Kilo · keeps the last 5'), findsOneWidget);
  });
}
