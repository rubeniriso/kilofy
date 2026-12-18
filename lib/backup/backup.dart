import 'dart:convert';

import 'package:gym_app/data/database.dart';
import 'package:gym_app/domain/exercise.dart';

/// Marks a Kilofy backup file.
const backupFormat = 'kilo-backup';

/// Why a backup file can't be restored.
enum BackupProblem {
  /// Not JSON, not a Kilofy backup, or rows the database refuses.
  invalid,

  /// Made by a newer version of the app, with a schema this one can't read.
  tooNew,
}

class BackupException implements Exception {
  const BackupException(this.problem, [this.detail]);

  final BackupProblem problem;
  final String? detail;

  @override
  String toString() => 'BackupException(${problem.name}: $detail)';
}

/// What a backup holds, for the confirmation dialog and the backup screen.
class BackupSummary {
  const BackupSummary({
    required this.routines,
    required this.sessions,
    required this.sets,
    this.exportedAt,
    this.currentRoutineId,
  });

  final int routines;
  final int sessions;
  final int sets;
  final DateTime? exportedAt;
  final int? currentRoutineId;

  Map<String, dynamic> toJson() => {
    'routines': routines,
    'sessions': sessions,
    'sets': sets,
  };

  static BackupSummary? fromJson(Object? data) {
    if (data is! Map) {
      return null;
    }
    int read(String key) => (data[key] as num?)?.toInt() ?? 0;
    return BackupSummary(
      routines: read('routines'),
      sessions: read('sessions'),
      sets: read('sets'),
    );
  }
}

/// A parsed backup file, checked and ready to restore.
class BackupFile {
  BackupFile._(this.schemaVersion, this.tables, this.preferences, this.summary);

  final int schemaVersion;
  final Map<String, List<Map<String, Object?>>> tables;

  /// Theme, language and rest alert choices. See `AppPreferences`.
  final Map<String, dynamic>? preferences;
  final BackupSummary summary;

  /// Reads and checks a backup. Throws [BackupException] when it is not a
  /// Kilofy backup, or comes from a newer schema than [currentSchema].
  static BackupFile parse(String text, {required int currentSchema}) {
    final Object? data;
    try {
      data = jsonDecode(text);
    } on FormatException catch (error) {
      throw BackupException(BackupProblem.invalid, error.message);
    }
    if (data is! Map<String, dynamic> || data['format'] != backupFormat) {
      throw const BackupException(BackupProblem.invalid, 'format');
    }
    final version = data['schemaVersion'];
    if (version is! int || version < 1) {
      throw const BackupException(BackupProblem.invalid, 'schemaVersion');
    }
    if (version > currentSchema) {
      throw BackupException(BackupProblem.tooNew, '$version');
    }
    final rawTables = data['tables'];
    if (rawTables is! Map<String, dynamic>) {
      throw const BackupException(BackupProblem.invalid, 'tables');
    }
    final tables = <String, List<Map<String, Object?>>>{};
    for (final entry in rawTables.entries) {
      final rows = entry.value;
      if (rows is! List) {
        throw BackupException(BackupProblem.invalid, entry.key);
      }
      tables[entry.key] = [
        for (final row in rows)
          if (row is Map<String, dynamic>)
            row
          else
            throw BackupException(BackupProblem.invalid, entry.key),
      ];
    }
    _upgrade(tables, from: version, to: currentSchema);
    final preferences = data['preferences'];
    final settings = tables['app_settings'] ?? const [];
    return BackupFile._(
      version,
      tables,
      preferences is Map<String, dynamic> ? preferences : null,
      BackupSummary(
        routines: tables['routines']?.length ?? 0,
        sessions: tables['sessions']?.length ?? 0,
        sets: tables['set_logs']?.length ?? 0,
        exportedAt: DateTime.tryParse('${data['exportedAt']}'),
        currentRoutineId: settings.isEmpty
            ? null
            : (settings.first['current_routine_id'] as num?)?.toInt(),
      ),
    );
  }
}

/// Changes rows written by an older schema so they fit this one. Columns
/// added later need nothing here: restore leaves them to their defaults.
/// Add a step whenever a migration changes what stored values mean.
void _upgrade(
  Map<String, List<Map<String, Object?>>> tables, {
  required int from,
  required int to,
}) {
  if (from < 7) {
    // Jogging length went from minutes to seconds.
    for (final row in tables['workout_exercises'] ?? const []) {
      final minutes = row['target_minutes'];
      if (minutes is num) {
        row['target_minutes'] = minutes.toInt() * 60;
      }
    }
  }
  if (from < 10) {
    // Train used the set rest between exercises too.
    for (final row in tables['routines'] ?? const []) {
      row['exercise_rest_seconds'] ??= row['rest_seconds'];
    }
  }
  if (from < 27) {
    // Sets of timed exercises (the plank) became timed sets.
    final timedLogs = <Object?>{
      for (final row in tables['exercise_logs'] ?? const [])
        if (_catalogTimed(row['exercise'])) row['id'],
    };
    for (final row in tables['set_logs'] ?? const []) {
      if (timedLogs.contains(row['exercise_log_id'])) {
        row['is_timed'] = 1;
      }
    }
  }
}

bool _catalogTimed(Object? key) {
  if (key is! String) {
    return false;
  }
  try {
    return Exercise.fromStorage(key).timed;
  } on ArgumentError {
    return false;
  }
}

/// Writes every table of the database, plus [preferences], as JSON.
Future<String> exportBackup(
  AppDatabase db, {
  Map<String, dynamic>? preferences,
  DateTime? now,
}) async {
  final tables = <String, List<Map<String, Object?>>>{};
  for (final table in db.allTables) {
    final rows = await db
        .customSelect('SELECT * FROM "${table.actualTableName}"')
        .get();
    tables[table.actualTableName] = [for (final row in rows) row.data];
  }
  return const JsonEncoder.withIndent(' ').convert({
    'format': backupFormat,
    'schemaVersion': db.schemaVersion,
    'exportedAt': (now ?? DateTime.now()).toIso8601String(),
    'preferences': ?preferences,
    'tables': tables,
  });
}

/// Counts what the database holds now, in the backup screen's terms.
Future<BackupSummary> summarizeDatabase(AppDatabase db) async {
  Future<int> count(String table) async {
    final row = await db
        .customSelect('SELECT COUNT(*) AS n FROM "$table"')
        .getSingle();
    return row.read<int>('n');
  }

  return BackupSummary(
    routines: await count('routines'),
    sessions: await count('sessions'),
    sets: await count('set_logs'),
  );
}

/// Highest session id, so a later check can tell whether new sessions were
/// logged since.
Future<int> latestSessionId(AppDatabase db) async {
  final row = await db
      .customSelect('SELECT COALESCE(MAX(id), 0) AS n FROM sessions')
      .getSingle();
  return row.read<int>('n');
}

/// Replaces every row of the database with [backup], in one transaction.
/// If any row is refused nothing changes and [BackupException] is thrown.
Future<void> restoreBackup(AppDatabase db, BackupFile backup) async {
  try {
    await db.transaction(() async {
      await db.customStatement('PRAGMA defer_foreign_keys = ON');
      for (final table in db.allTables.toList().reversed) {
        await db.customStatement('DELETE FROM "${table.actualTableName}"');
      }
      for (final table in db.allTables) {
        final rows = backup.tables[table.actualTableName];
        if (rows == null) {
          continue;
        }
        final known = {for (final c in table.$columns) c.name};
        for (final row in rows) {
          final columns = [
            for (final key in row.keys)
              if (known.contains(key)) key,
          ];
          if (columns.isEmpty) {
            continue;
          }
          final names = columns.map((c) => '"$c"').join(', ');
          final marks = List.filled(columns.length, '?').join(', ');
          await db.customStatement(
            'INSERT INTO "${table.actualTableName}" ($names) VALUES ($marks)',
            [for (final c in columns) _sqlValue(row[c])],
          );
        }
      }
      // The app expects its one settings row.
      await db.customStatement(
        'INSERT OR IGNORE INTO app_settings (id, current_routine_id) '
        'VALUES (1, NULL)',
      );
      final broken = await db.customSelect('PRAGMA foreign_key_check').get();
      if (broken.isNotEmpty) {
        throw const BackupException(BackupProblem.invalid, 'foreign keys');
      }
    });
  } on BackupException {
    rethrow;
  } on Object catch (error) {
    throw BackupException(BackupProblem.invalid, '$error');
  }
  db.markTablesUpdated(db.allTables);
}

Object? _sqlValue(Object? value) {
  return switch (value) {
    null || int() || double() || String() => value,
    bool() => value ? 1 : 0,
    _ => throw BackupException(BackupProblem.invalid, '$value'),
  };
}

/// File name for a backup made on [day]: `kilo-2026-12-09.json`.
String backupFileName(DateTime day) {
  String two(int n) => n.toString().padLeft(2, '0');
  return 'kilo-${day.year}-${two(day.month)}-${two(day.day)}.json';
}
