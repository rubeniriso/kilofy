import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/backup/backup.dart';
import 'package:gym_app/backup/backup_files.dart';
import 'package:gym_app/backup/backup_service.dart';
import 'package:gym_app/backup/backup_settings.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';

class FakeFiles implements BackupFiles {
  final saved = <String, Uint8List>{};
  final folder = <String, Uint8List>{};
  PickedBackup? toPick;
  bool lost = false;

  @override
  Future<bool> saveAs(String name, Uint8List bytes) async {
    saved[name] = bytes;
    return true;
  }

  @override
  Future<void> share(String name, Uint8List bytes) async {
    saved[name] = bytes;
  }

  @override
  Future<PickedBackup?> pickBackup() async => toPick;

  @override
  Future<FolderEntry?> pickFolder() async => const FolderEntry('Kilo', 'uri');

  @override
  Future<void> writeToFolder(
    String folderUri,
    String name,
    Uint8List bytes,
  ) async {
    if (lost) {
      throw const FolderLostException();
    }
    folder[name] = bytes;
  }

  @override
  Future<List<FolderEntry>> listFolder(String folderUri) async => [
    for (final name in folder.keys) FolderEntry(name, name),
  ];

  @override
  Future<void> delete(FolderEntry entry) async => folder.remove(entry.uri);
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  AppDatabase open() {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    return database;
  }

  Future<int> fill(AppDatabase db) async {
    final repository = GymRepository(db);
    final id = await repository.createRoutine('Week');
    final push = await repository.createWorkout(
      routineId: id,
      name: 'Push',
      linkWeekday: DateTime.thursday,
    );
    await repository.addExercise(
      workoutId: push,
      exercise: Exercise.benchPress,
      targetWeightKg: 40,
    );
    await repository.createExercise(
      name: 'Landmine press',
      muscleGroup: MuscleGroup.shoulders,
      equipment: Equipment.barbell,
      kind: ExerciseKind.strength,
    );
    await repository.logSession(
      routineId: id,
      loggedOn: DateTime(2026, 12, 10),
      workoutId: push,
      lifts: const [
        LoggedLift(exercise: Exercise.benchPress, weightKg: 40, reps: [5, 5]),
      ],
    );
    await repository.setCurrentRoutine(id);
    return id;
  }

  Map<String, dynamic> tablesOf(String text) =>
      (jsonDecode(text) as Map<String, dynamic>)['tables']
          as Map<String, dynamic>;

  test('export then restore into an empty database keeps the data', () async {
    final source = open();
    final routine = await fill(source);
    final text = await exportBackup(source, preferences: {'theme': 'dark'});

    final target = open();
    final backup = BackupFile.parse(text, currentSchema: target.schemaVersion);
    expect(backup.summary.routines, 1);
    expect(backup.summary.sessions, 1);
    expect(backup.summary.sets, 2);
    expect(backup.preferences, {'theme': 'dark'});
    await restoreBackup(target, backup);

    expect(tablesOf(await exportBackup(target)), tablesOf(text));
    final home = await GymRepository(target).loadHome(DateTime(2026, 12, 11));
    expect(home.routineId, routine);
  });

  test('restore replaces what was there', () async {
    final source = open();
    await fill(source);
    final text = await exportBackup(source);

    final target = open();
    final other = GymRepository(target);
    await other.createRoutine('Old');
    await other.createRoutine('Older');
    await restoreBackup(
      target,
      BackupFile.parse(text, currentSchema: target.schemaVersion),
    );
    final names = (await GymRepository(
      target,
    ).listRoutines()).map((r) => r.name);
    expect(names, ['Week']);
  });

  test('an older schema restores with defaults for newer columns', () async {
    final source = open();
    await fill(source);
    final data = jsonDecode(await exportBackup(source)) as Map<String, dynamic>;
    data['schemaVersion'] = 15;
    final tables = data['tables'] as Map<String, dynamic>;
    for (final row in tables['routines'] as List) {
      (row as Map).remove('week_start');
    }
    tables.remove('day_picks');

    final target = open();
    await restoreBackup(
      target,
      BackupFile.parse(jsonEncode(data), currentSchema: target.schemaVersion),
    );
    final routines = await target.select(target.routines).get();
    expect(routines.single.weekStart, 1);
  });

  test('a schema 6 backup gets jogging minutes as seconds', () {
    final text = jsonEncode({
      'format': backupFormat,
      'schemaVersion': 6,
      'tables': {
        'workout_exercises': [
          {'id': 1, 'target_minutes': 20},
        ],
      },
    });
    final backup = BackupFile.parse(text, currentSchema: 17);
    expect(backup.tables['workout_exercises']!.single['target_minutes'], 1200);
  });

  test('a broken file changes nothing', () async {
    final db = open();
    await fill(db);
    final before = await exportBackup(db);

    expect(
      () => BackupFile.parse('{not json', currentSchema: db.schemaVersion),
      throwsA(
        isA<BackupException>().having(
          (e) => e.problem,
          'problem',
          BackupProblem.invalid,
        ),
      ),
    );
    expect(
      () => BackupFile.parse('{"format":"x"}', currentSchema: 17),
      throwsA(isA<BackupException>()),
    );

    // Valid JSON, but a session points at a workout that doesn't exist.
    final data = jsonDecode(before) as Map<String, dynamic>;
    final tables = data['tables'] as Map<String, dynamic>;
    ((tables['sessions'] as List).single as Map)['workout_id'] = 999;
    await expectLater(
      restoreBackup(
        db,
        BackupFile.parse(jsonEncode(data), currentSchema: db.schemaVersion),
      ),
      throwsA(isA<BackupException>()),
    );
    expect(tablesOf(await exportBackup(db)), tablesOf(before));
  });

  test('a newer schema is refused', () {
    final text = jsonEncode({
      'format': backupFormat,
      'schemaVersion': 999,
      'tables': <String, dynamic>{},
    });
    expect(
      () => BackupFile.parse(text, currentSchema: 17),
      throwsA(
        isA<BackupException>().having(
          (e) => e.problem,
          'problem',
          BackupProblem.tooNew,
        ),
      ),
    );
  });

  group('service', () {
    late DateTime now;
    late AppDatabase db;
    late FakeFiles files;
    late BackupSettings settings;
    late BackupService service;
    Map<String, dynamic>? applied;

    setUp(() {
      now = DateTime(2026, 12, 11, 20, 14);
      db = AppDatabase.memory();
      files = FakeFiles();
      settings = BackupSettings();
      applied = null;
      service = BackupService(
        db: db,
        settings: settings,
        files: files,
        clock: () => now,
        readPreferences: () => {'theme': 'light'},
        applyPreferences: (data) => applied = data,
      );
    });

    tearDown(() => db.close());

    test('save records the last backup and its totals', () async {
      await fill(db);
      expect(await service.saveAs(), isTrue);
      expect(files.saved.keys, ['kilo-2026-12-11.json']);
      expect(settings.lastAt, now);
      expect(settings.lastName, 'kilo-2026-12-11.json');
      expect(settings.lastSummary!.sessions, 1);
      expect(settings.lastSummary!.sets, 2);
    });

    test('restore applies the preferences of the backup', () async {
      await fill(db);
      final text = await exportBackup(db, preferences: {'theme': 'dark'});
      files.toPick = PickedBackup('kilo.json', utf8.encode(text));
      final picked = await service.pick();
      await service.restore(picked!.backup);
      expect(applied, {'theme': 'dark'});
    });

    test('weekly backup waits for new sessions and 7 days', () async {
      await service.chooseFolder();
      expect(settings.weekly, isTrue);
      expect(await service.runWeeklyIfDue(), WeeklyResult.notDue);

      await fill(db);
      expect(await service.runWeeklyIfDue(), WeeklyResult.saved);
      expect(files.folder.keys, ['kilo-2026-12-11.json']);

      now = now.add(const Duration(days: 8));
      expect(
        await service.runWeeklyIfDue(),
        WeeklyResult.notDue,
        reason: 'no new sessions',
      );
    });

    test('weekly backup keeps the newest five', () async {
      await service.chooseFolder();
      final repository = GymRepository(db);
      final routine = await fill(db);
      final workout = (await repository.routineDetails(routine))
          .workouts
          .first
          .id;
      for (var i = 0; i < 7; i++) {
        await repository.logSession(
          routineId: routine,
          loggedOn: now,
          workoutId: workout,
          lifts: const [
            LoggedLift(exercise: Exercise.benchPress, weightKg: 40, reps: [5]),
          ],
        );
        expect(await service.runWeeklyIfDue(), WeeklyResult.saved);
        now = now.add(const Duration(days: 7));
      }
      expect(files.folder.length, keptWeeklyBackups);
      expect(files.folder.keys, isNot(contains('kilo-2026-12-11.json')));
    });

    test('a lost folder asks to choose it again', () async {
      await service.chooseFolder();
      await fill(db);
      files.lost = true;
      expect(await service.runWeeklyIfDue(), WeeklyResult.folderLost);
      expect(settings.folderLost, isTrue);
      expect(await service.runWeeklyIfDue(), WeeklyResult.notDue);
      await service.chooseFolder();
      expect(settings.folderLost, isFalse);
    });
  });
}
