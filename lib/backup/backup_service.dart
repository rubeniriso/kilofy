import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:gym_app/backup/backup.dart';
import 'package:gym_app/backup/backup_files.dart';
import 'package:gym_app/backup/backup_settings.dart';
import 'package:gym_app/data/database.dart';

/// How many weekly backups stay in the folder.
const keptWeeklyBackups = 5;

/// What [BackupService.runWeeklyIfDue] did.
enum WeeklyResult { notDue, saved, folderLost }

/// Makes and restores backups, and keeps the backup settings up to date.
class BackupService {
  BackupService({
    required this.db,
    required this.settings,
    required this.files,
    required this.readPreferences,
    required this.applyPreferences,
    this.safetyDirectory,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final AppDatabase db;
  final BackupSettings settings;
  final BackupFiles files;
  final Map<String, dynamic> Function() readPreferences;
  final void Function(Map<String, dynamic>) applyPreferences;

  /// Where the copy made before a restore goes. Null skips the file (tests).
  final Directory? safetyDirectory;
  final DateTime Function() _clock;

  Future<({String name, Uint8List bytes})> _build() async {
    final now = _clock();
    final text = await exportBackup(
      db,
      preferences: readPreferences(),
      now: now,
    );
    return (name: backupFileName(now), bytes: utf8.encode(text));
  }

  Future<void> _record(String name) async {
    settings.recordBackup(
      at: _clock(),
      name: name,
      summary: await summarizeDatabase(db),
      sessionId: await latestSessionId(db),
    );
  }

  /// Opens the save dialog. Returns false when cancelled.
  Future<bool> saveAs() async {
    final file = await _build();
    if (!await files.saveAs(file.name, file.bytes)) {
      return false;
    }
    await _record(file.name);
    return true;
  }

  Future<void> share() async {
    final file = await _build();
    await files.share(file.name, file.bytes);
    await _record(file.name);
  }

  /// Opens the picker and checks the file. Null when cancelled. Throws
  /// [BackupException] for a file that can't be restored.
  Future<({String name, BackupFile backup})?> pick() async {
    final picked = await files.pickBackup();
    if (picked == null) {
      return null;
    }
    final String text;
    try {
      text = utf8.decode(picked.bytes);
    } on FormatException {
      throw const BackupException(BackupProblem.invalid, 'utf8');
    }
    return (
      name: picked.name,
      backup: BackupFile.parse(text, currentSchema: db.schemaVersion),
    );
  }

  /// Saves what is there now, then replaces it with [backup].
  Future<void> restore(BackupFile backup) async {
    final directory = safetyDirectory;
    if (directory != null) {
      final now = _clock();
      final text = await exportBackup(
        db,
        preferences: readPreferences(),
        now: now,
      );
      await directory.create(recursive: true);
      final stamp = now.toIso8601String().replaceAll(RegExp('[:.]'), '-');
      await File('${directory.path}/kilo-before-restore-$stamp.json')
          .writeAsString(text, flush: true);
      await _pruneSafetyCopies(directory);
    }
    await restoreBackup(db, backup);
    final preferences = backup.preferences;
    if (preferences != null) {
      applyPreferences(preferences);
    }
  }

  Future<void> _pruneSafetyCopies(Directory directory) async {
    final copies =
        directory
            .listSync()
            .whereType<File>()
            .where((f) => f.path.contains('kilo-before-restore-'))
            .toList()
          ..sort((a, b) => b.path.compareTo(a.path));
    for (final old in copies.skip(3)) {
      await old.delete();
    }
  }

  /// Asks for the weekly folder and turns the weekly backup on.
  Future<bool> chooseFolder() async {
    final folder = await files.pickFolder();
    if (folder == null) {
      return false;
    }
    settings.setFolder(folder.uri, folder.name);
    settings.setWeekly(true);
    return true;
  }

  /// Saves a backup in the weekly folder when the last one is 7 days old
  /// and sessions were logged since. Keeps the newest [keptWeeklyBackups].
  Future<WeeklyResult> runWeeklyIfDue() async {
    final folder = settings.folderUri;
    if (!settings.weekly || folder == null || settings.folderLost) {
      return WeeklyResult.notDue;
    }
    final last = settings.lastAt;
    if (last != null && _clock().difference(last) < const Duration(days: 7)) {
      return WeeklyResult.notDue;
    }
    if (await latestSessionId(db) <= settings.lastSessionId) {
      return WeeklyResult.notDue;
    }
    final file = await _build();
    try {
      await files.writeToFolder(folder, file.name, file.bytes);
    } on FolderLostException catch (error) {
      debugPrint('Weekly backup folder lost: ${error.cause}');
      settings.markFolderLost();
      return WeeklyResult.folderLost;
    }
    await _record(file.name);
    await _pruneFolder(folder);
    return WeeklyResult.saved;
  }

  Future<void> _pruneFolder(String folder) async {
    try {
      final pattern = RegExp(r'^kilo-\d{4}-\d{2}-\d{2}.*\.json$');
      final backups =
          (await files.listFolder(folder))
              .where((f) => pattern.hasMatch(f.name))
              .toList()
            ..sort((a, b) => b.name.compareTo(a.name));
      for (final old in backups.skip(keptWeeklyBackups)) {
        await files.delete(old);
      }
    } on Object catch (error) {
      debugPrint('Could not prune old backups: $error');
    }
  }
}
