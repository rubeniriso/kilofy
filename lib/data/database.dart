import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

@DataClassName('AppSetting')
class AppSettings extends Table {
  IntColumn get id => integer()();
  IntColumn get currentRoutineId =>
      integer().nullable().references(Routines, #id)();

  /// Shows advanced features such as RPE progression.
  BoolColumn get advancedMode => boolean().withDefault(const Constant(false))();

  /// Bar of the user's gym, in kilograms. Read by the plate calculator.
  RealColumn get barKg => real().withDefault(const Constant(20))();

  /// Plates of the user's gym in kilograms, comma separated, heaviest first.
  TextColumn get platesKg =>
      text().withDefault(const Constant('25,20,15,10,5,2.5,1.25'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The user's body weight, one entry per day.
@DataClassName('BodyWeight')
class BodyWeights extends Table {
  /// ISO date, `YYYY-MM-DD`.
  TextColumn get day => text()();
  RealColumn get weightKg => real()();

  /// `manual` (typed in the app) or `health` (read from Health Connect).
  /// A manual entry is never replaced by an imported one.
  TextColumn get source => text().withDefault(const Constant('manual'))();

  @override
  Set<Column<Object>> get primaryKey => {day};
}

@DataClassName('Routine')
class Routines extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// Monday a 12-week template starts. A custom pattern stores its start
  /// date here instead, and that date does not have to be a Monday.
  TextColumn get anchorMonday => text().nullable()();

  /// `static` follows the week. `dynamic` is chosen each day.
  TextColumn get kind => text().withDefault(const Constant('static'))();
  BoolColumn get incrementsEnabled =>
      boolean().withDefault(const Constant(true))();

  /// Added after a finished session. Zero adds nothing.
  RealColumn get incrementAmount => real().withDefault(const Constant(2.5))();

  /// `kg` adds that many kilograms. `percent` adds that share of the weight.
  TextColumn get incrementUnit => text().withDefault(const Constant('kg'))();

  /// Default rest between strength sets, in seconds.
  IntColumn get restSeconds => integer().withDefault(const Constant(90))();

  /// Weekday (1 Monday … 7 Sunday) a weekly routine's week starts on.
  IntColumn get weekStart => integer().withDefault(const Constant(1))();

  /// Default rest after the last set of an exercise, before the next one.
  IntColumn get exerciseRestSeconds =>
      integer().withDefault(const Constant(120))();

  /// How lifts move forward. See `ProgressionMode`. Separate from [kind].
  TextColumn get progressionMode =>
      text().withDefault(const Constant('linear_weight'))();

  /// Linear volume: `reps` or `sets`, how many to add, and the rep-range top.
  TextColumn get volumeTarget => text().withDefault(const Constant('reps'))();
  IntColumn get volumeStep => integer().withDefault(const Constant(1))();
  IntColumn get volumeMaxReps => integer().nullable()();

  /// Linear weight deloads. See `DeloadSettings`.
  BoolColumn get deloadEnabled => boolean().withDefault(const Constant(true))();
  IntColumn get deloadAfter => integer().withDefault(const Constant(3))();
  RealColumn get deloadPercent => real().withDefault(const Constant(10))();

  /// RPE progression rules. See `RpeSettings`.
  RealColumn get rpeTarget => real().withDefault(const Constant(8))();
  TextColumn get rpeAdjust => text().withDefault(const Constant('weight'))();
  RealColumn get rpeKgPerPoint => real().withDefault(const Constant(2.5))();
  IntColumn get rpeRepsPerPoint => integer().withDefault(const Constant(1))();
}

@DataClassName('Workout')
class Workouts extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get routineId => integer().references(Routines, #id)();
  TextColumn get name => text()();
  IntColumn get position => integer()();

  /// Override the routine rests for this workout. Null uses the routine.
  IntColumn get setRestSeconds => integer().nullable()();
  IntColumn get exerciseRestSeconds => integer().nullable()();
}

@DataClassName('WorkoutExercise')
class WorkoutExercises extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get workoutId => integer().references(Workouts, #id)();
  IntColumn get position => integer()();

  /// Exercises of one workout with the same group are done in rounds, with
  /// no rest between them: two make a superset, three or more a circuit.
  /// Members are next to each other. Null is no group.
  IntColumn get groupId => integer().nullable()();

  /// Rest after each round of the group. Same on every member. Null uses
  /// the rest between exercises.
  IntColumn get groupRestSeconds => integer().nullable()();
  IntColumn get sets => integer()();
  IntColumn get reps => integer()();

  /// Top of a rep range. Null, or equal to [reps], is a fixed rep count.
  IntColumn get repsMax => integer().nullable()();
  TextColumn get exercise => text().map(const ExerciseConverter())();
  RealColumn get targetWeightKg => real().nullable()();

  /// Jogging length in seconds.
  ///
  /// Databases created before schema 7 stored whole minutes. That upgrade
  /// multiplies the stored value by 60.
  IntColumn get targetMinutes => integer().nullable()();
  RealColumn get targetSpeedKmh => real().nullable()();

  /// Overrides the routine rest. Null uses the routine default.
  IntColumn get restSeconds => integer().nullable()();

  /// Overrides the routine increment. Null uses the routine default.
  RealColumn get incrementAmount => real().nullable()();
  TextColumn get incrementUnit => text().nullable()();

  /// Overrides the routine volume step. Null uses the routine default.
  IntColumn get volumeStep => integer().nullable()();

  /// Fixed note shown every session, such as "Rack on hole 12".
  TextColumn get note => text().nullable()();

  /// Sets by time (reps are seconds) or by reps. Null follows the exercise
  /// (`Exercise.timed`, such as the plank).
  BoolColumn get timed => boolean().nullable()();

  /// The user's equipment item this exercise is done with by default.
  /// Progression reads the history of that item.
  IntColumn get equipmentId => integer().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {workoutId, exercise},
  ];
}

@DataClassName('SprintIntervalTarget')
class SprintIntervalTargets extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get workoutExerciseId =>
      integer().references(WorkoutExercises, #id)();
  IntColumn get intervalIndex => integer()();
  RealColumn get speedKmh => real()();
  IntColumn get durationSeconds => integer()();
  TextColumn get durationUnit => text()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {workoutExerciseId, intervalIndex},
  ];
}

/// Sets of a strength exercise planned one by one. An exercise without rows
/// here repeats its `sets × reps` at its target weight. Warm-ups come first.
@DataClassName('WorkoutSetTarget')
class WorkoutSetTargets extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get workoutExerciseId =>
      integer().references(WorkoutExercises, #id)();
  IntColumn get setIndex => integer()();
  BoolColumn get isWarmup => boolean().withDefault(const Constant(false))();

  /// A drop set: straight after the set before it, with no rest.
  BoolColumn get isDrop => boolean().withDefault(const Constant(false))();

  /// A drop's weight as a share (%) of the set it drops from. Null uses
  /// [weightKg].
  RealColumn get dropPercent => real().nullable()();
  RealColumn get weightKg => real().nullable()();
  IntColumn get reps => integer()();
  IntColumn get repsMax => integer().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {workoutExerciseId, setIndex},
  ];
}

@DataClassName('RoutineWeekday')
class RoutineWeekdays extends Table {
  IntColumn get routineId => integer().references(Routines, #id)();
  IntColumn get weekday => integer()();
  BoolColumn get isRest => boolean()();
  IntColumn get workoutId => integer().nullable().references(Workouts, #id)();

  @override
  Set<Column<Object>> get primaryKey => {routineId, weekday};
}

@DataClassName('TrainingSlot')
class TrainingSlots extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get routineId => integer().references(Routines, #id)();
  IntColumn get sequenceIndex => integer()();
  IntColumn get workoutId => integer().references(Workouts, #id)();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {routineId, sequenceIndex},
  ];
}

@DataClassName('ExerciseStart')
class ExerciseStarts extends Table {
  IntColumn get routineId => integer().references(Routines, #id)();
  TextColumn get exercise => text().map(const ExerciseConverter())();
  RealColumn get startWeightKg => real()();

  @override
  Set<Column<Object>> get primaryKey => {routineId, exercise};
}

@DataClassName('Session')
class Sessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get routineId => integer().references(Routines, #id)();
  TextColumn get loggedOn => text()();
  IntColumn get trainingSlotId =>
      integer().nullable().references(TrainingSlots, #id)();
  IntColumn get workoutId => integer().references(Workouts, #id)();

  /// When Train was started, and when the workout was finished. Older
  /// sessions and past days logged by hand have neither.
  DateTimeColumn get startedAt => dateTime().nullable()();
  DateTimeColumn get finishedAt => dateTime().nullable()();

  /// How full the gym was, from 1 (empty) to 5 (packed), asked when the
  /// workout ends. Null when the lifter skipped the question.
  IntColumn get gymCrowd => integer().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {routineId, loggedOn},
  ];
}

@DataClassName('ExerciseLog')
class ExerciseLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId => integer().references(Sessions, #id)();
  TextColumn get exercise => text().map(const ExerciseConverter())();
  RealColumn get weightKg => real()();

  /// Reps this log belongs to, so 4-rep and 8-rep bench stay separate.
  IntColumn get targetReps => integer().nullable()();
}

@DataClassName('CustomExercise')
class CustomExercises extends Table {
  TextColumn get storageKey => text()();
  TextColumn get name => text()();
  TextColumn get muscleGroup => text()();
  TextColumn get equipment => text()();
  TextColumn get kind => text().withDefault(const Constant('strength'))();

  @override
  Set<Column<Object>> get primaryKey => {storageKey};
}

@DataClassName('DayPick')
class DayPicks extends Table {
  IntColumn get routineId => integer().references(Routines, #id)();
  TextColumn get day => text()();

  /// The workout done that day instead of the planned one. Null when
  /// [isRest] turns the day into rest.
  IntColumn get workoutId => integer().nullable().references(Workouts, #id)();
  BoolColumn get isRest => boolean().withDefault(const Constant(false))();

  /// The date (YYYY-MM-DD) whose workout was moved here, for "From
  /// Thursday" labels. Null for a plain swap. The origin day keeps a rest
  /// row.
  TextColumn get movedFrom => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {routineId, day};
}

/// The next workouts of a dynamic routine in an order the lifter chose,
/// from [since] on. Sessions logged since then take their workout off the
/// front; once it runs out the rotation goes on.
@DataClassName('UpcomingWorkoutRow')
class UpcomingWorkouts extends Table {
  IntColumn get routineId => integer().references(Routines, #id)();
  IntColumn get position => integer()();
  IntColumn get workoutId => integer().references(Workouts, #id)();

  /// YYYY-MM-DD the order was set.
  TextColumn get since => text()();

  @override
  Set<Column<Object>> get primaryKey => {routineId, position};
}

@DataClassName('SetLog')
class SetLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get exerciseLogId => integer().references(ExerciseLogs, #id)();
  IntColumn get setIndex => integer()();
  IntColumn get reps => integer()();

  /// Strength sets keep their own weight. Cardio leaves this empty.
  RealColumn get weightKg => real().nullable()();

  /// Jogging and sprinting. Strength leaves these empty.
  RealColumn get speedKmh => real().nullable()();
  IntColumn get durationSeconds => integer().nullable()();
  TextColumn get durationUnit => text().nullable()();

  /// Warm-up sets do not count for progression or volume.
  BoolColumn get isWarmup => boolean().withDefault(const Constant(false))();

  /// Drop sets count for volume, not for progression or records.
  BoolColumn get isDrop => boolean().withDefault(const Constant(false))();

  /// Done by time: [reps] are the seconds held.
  BoolColumn get isTimed => boolean().withDefault(const Constant(false))();

  /// The user's equipment item the set was done with. Null for none.
  IntColumn get equipmentId => integer().nullable()();

  /// How hard the set felt, 1 to 10. Advanced mode only.
  RealColumn get rpe => real().nullable()();

  /// When the set was ticked off. Empty for sets logged afterwards.
  DateTimeColumn get completedAt => dateTime().nullable()();

  /// Rep range the set aimed at (4–6), so the log keeps it even if the
  /// plan changes later. Empty for a fixed rep count and for warm-ups.
  IntColumn get repsMin => integer().nullable()();
  IntColumn get repsMax => integer().nullable()();
}

/// A piece of equipment of the user's gym, such as "Inside cable". Two
/// items of one kind can weigh differently, so sets keep which one was used.
@DataClassName('EquipmentItemRow')
class EquipmentItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();

  /// Storage key of the base [Equipment] kind.
  TextColumn get base => text()();
  TextColumn get notes => text().nullable()();

  /// Weight step of this item, such as a cable stack's plates. Null uses
  /// the routine increment.
  RealColumn get incrementKg => real().nullable()();
}

/// Which equipment items an exercise can be done with.
@DataClassName('ExerciseEquipmentRow')
class ExerciseEquipment extends Table {
  TextColumn get exercise => text().map(const ExerciseConverter())();
  IntColumn get equipmentId => integer().references(EquipmentItems, #id)();

  @override
  Set<Column<Object>> get primaryKey => {exercise, equipmentId};
}

/// A note on the workout of [day], or on one [exercise] in it. The day is
/// the key, so a note can be written before the first set is logged.
@DataClassName('SessionNote')
class SessionNotes extends Table {
  IntColumn get routineId => integer().references(Routines, #id)();

  /// YYYY-MM-DD.
  TextColumn get day => text()();

  /// Storage key of the exercise, or empty for the whole session.
  TextColumn get exercise => text().withDefault(const Constant(''))();
  TextColumn get body => text()();

  @override
  Set<Column<Object>> get primaryKey => {routineId, day, exercise};
}

/// How the user answered a run of skipped workouts.
@DataClassName('ScheduleAdjustment')
class ScheduleAdjustments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get routineId => integer().references(Routines, #id)();

  /// First real day the answer applies to, as YYYY-MM-DD.
  TextColumn get fromDay => text()();

  /// Days the calendar moves forward. A skip stores zero.
  IntColumn get shiftDays => integer()();

  /// `shift` or `skip`.
  TextColumn get kind => text()();
}

/// A change to the next instances of one exercise in one workout, set after
/// logging it. The routine itself is left alone.
@DataClassName('NextAdjustment')
class NextAdjustments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get routineId => integer().references(Routines, #id)();
  IntColumn get workoutId => integer().references(Workouts, #id)();
  TextColumn get exercise => text().map(const ExerciseConverter())();

  /// Day of the session it was set after, as YYYY-MM-DD. It applies to the
  /// sessions of [workoutId] logged after that day.
  TextColumn get afterDay => text()();

  /// How many later sessions of the workout it covers.
  IntColumn get instances => integer()();
  RealColumn get deltaKg => real().withDefault(const Constant(0))();
  IntColumn get deltaSets => integer().withDefault(const Constant(0))();
  IntColumn get deltaReps => integer().withDefault(const Constant(0))();
}

/// The strength part of one day's workout when it no longer matches the
/// routine: sets or exercises added or removed, swaps, warm-ups added on
/// the fly. Train and the log both read it, so a change made in one shows
/// in the other. Only rows for the day's workout count.
@DataClassName('DayPlanRow')
class DayPlanExercises extends Table {
  IntColumn get routineId => integer()();

  /// YYYY-MM-DD.
  TextColumn get day => text()();
  IntColumn get workoutId => integer()();
  IntColumn get position => integer()();
  TextColumn get exercise => text().map(const ExerciseConverter())();

  /// Storage key of the workout's exercise this one stands for. Null for
  /// an exercise added that day.
  TextColumn get origin => text().nullable()();

  /// Superset or circuit, as on `workout_exercises`.
  IntColumn get groupId => integer().nullable()();

  /// The sets, warm-ups first, as a JSON list. See `DayPlanSet`.
  TextColumn get sets => text()();

  @override
  Set<Column<Object>> get primaryKey => {routineId, day, position};
}

/// Changes made to one day's workout, newest last, so they can be undone.
/// Each row keeps the day as it was before the change.
@DataClassName('DayHistoryRow')
class DayHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get routineId => integer()();

  /// YYYY-MM-DD.
  TextColumn get day => text()();

  /// What the change did, as an English key the UI translates.
  TextColumn get label => text()();

  /// Exercise the change was about, if any.
  TextColumn get detail => text().withDefault(const Constant(''))();
  DateTimeColumn get at => dateTime()();

  /// The strength logs and the day plan before the change, as JSON.
  TextColumn get snapshot => text()();
}

@DriftDatabase(
  tables: [
    AppSettings,
    BodyWeights,
    Routines,
    Workouts,
    WorkoutExercises,
    RoutineWeekdays,
    TrainingSlots,
    ExerciseStarts,
    Sessions,
    ExerciseLogs,
    SetLogs,
    SprintIntervalTargets,
    WorkoutSetTargets,
    DayPicks,
    CustomExercises,
    ScheduleAdjustments,
    NextAdjustments,
    SessionNotes,
    DayPlanExercises,
    DayHistory,
    EquipmentItems,
    ExerciseEquipment,
    UpcomingWorkouts,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  AppDatabase.memory() : super(NativeDatabase.memory());

  static Future<AppDatabase> openOnDevice() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'gym.sqlite'));
    return AppDatabase(NativeDatabase.createInBackground(file));
  }

  Future<bool> _hasColumn(String table, String column) async {
    final rows = await customSelect('PRAGMA table_info($table)').get();
    return rows.any((row) => row.read<String>('name') == column);
  }

  @override
  int get schemaVersion => 30;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.addColumn(setLogs, setLogs.speedKmh);
        await migrator.addColumn(setLogs, setLogs.durationSeconds);
        await migrator.addColumn(setLogs, setLogs.durationUnit);
      }
      if (from < 3) {
        await migrator.addColumn(
          workoutExercises,
          workoutExercises.targetWeightKg,
        );
        await migrator.addColumn(
          workoutExercises,
          workoutExercises.targetMinutes,
        );
        await migrator.addColumn(
          workoutExercises,
          workoutExercises.targetSpeedKmh,
        );
        await customStatement('''
          UPDATE workout_exercises
          SET target_weight_kg = (
            SELECT es.start_weight_kg
            FROM exercise_starts es
            INNER JOIN workouts w ON w.id = workout_exercises.workout_id
            WHERE es.routine_id = w.routine_id
              AND es.exercise = workout_exercises.exercise
          )
          WHERE target_weight_kg IS NULL
        ''');
      }
      if (from < 4) {
        await migrator.createTable(sprintIntervalTargets);
      }
      if (from < 5) {
        await migrator.addColumn(routines, routines.kind);
        await migrator.addColumn(routines, routines.incrementsEnabled);
        await migrator.addColumn(exerciseLogs, exerciseLogs.targetReps);
        await migrator.createTable(dayPicks);
      }
      if (from < 6) {
        await migrator.addColumn(routines, routines.restSeconds);
        await migrator.addColumn(
          workoutExercises,
          workoutExercises.restSeconds,
        );
        await migrator.addColumn(setLogs, setLogs.weightKg);
      }
      if (from < 7) {
        await customStatement('''
          UPDATE workout_exercises
          SET target_minutes = target_minutes * 60
          WHERE target_minutes IS NOT NULL
        ''');
      }
      if (from < 8) {
        await migrator.addColumn(routines, routines.incrementAmount);
        await migrator.addColumn(routines, routines.incrementUnit);
        await migrator.addColumn(
          workoutExercises,
          workoutExercises.incrementAmount,
        );
        await migrator.addColumn(
          workoutExercises,
          workoutExercises.incrementUnit,
        );
        await customStatement('''
          UPDATE routines
          SET increment_amount = 0
          WHERE increments_enabled = 0
        ''');
      }
      if (from < 9) {
        await migrator.createTable(customExercises);
      }
      if (from < 10) {
        await migrator.addColumn(routines, routines.exerciseRestSeconds);
        await migrator.addColumn(workouts, workouts.setRestSeconds);
        await migrator.addColumn(workouts, workouts.exerciseRestSeconds);
        await migrator.addColumn(workoutExercises, workoutExercises.repsMax);
        await migrator.addColumn(setLogs, setLogs.isWarmup);
        await migrator.createTable(workoutSetTargets);
        // Autopilot used the set rest between exercises too. Keep that.
        await customStatement(
          'UPDATE routines SET exercise_rest_seconds = rest_seconds',
        );
      }
      if (from < 11) {
        await migrator.addColumn(routines, routines.progressionMode);
      }
      if (from < 12) {
        await migrator.addColumn(routines, routines.volumeTarget);
        await migrator.addColumn(routines, routines.volumeStep);
        await migrator.addColumn(routines, routines.volumeMaxReps);
        await migrator.addColumn(workoutExercises, workoutExercises.volumeStep);
      }
      if (from < 13) {
        await migrator.createTable(scheduleAdjustments);
      }
      if (from < 14) {
        await migrator.addColumn(appSettings, appSettings.advancedMode);
        await migrator.addColumn(routines, routines.rpeTarget);
        await migrator.addColumn(routines, routines.rpeAdjust);
        await migrator.addColumn(routines, routines.rpeKgPerPoint);
        await migrator.addColumn(routines, routines.rpeRepsPerPoint);
        await migrator.addColumn(setLogs, setLogs.rpe);
      }
      if (from < 15) {
        await migrator.createTable(nextAdjustments);
      }
      if (from < 16) {
        await migrator.addColumn(routines, routines.weekStart);
      }
      if (from < 17) {
        // A day can be swapped to rest, so the workout becomes optional.
        await migrator.alterTable(
          TableMigration(dayPicks, newColumns: [dayPicks.isRest]),
        );
      }
      if (from < 18) {
        await migrator.addColumn(sessions, sessions.startedAt);
        await migrator.addColumn(sessions, sessions.finishedAt);
        await migrator.addColumn(setLogs, setLogs.completedAt);
      }
      if (from < 19) {
        await migrator.addColumn(workoutExercises, workoutExercises.note);
        await migrator.createTable(sessionNotes);
      }
      if (from < 20) {
        await migrator.addColumn(appSettings, appSettings.barKg);
        await migrator.addColumn(appSettings, appSettings.platesKg);
        await migrator.addColumn(routines, routines.deloadEnabled);
        await migrator.addColumn(routines, routines.deloadAfter);
        await migrator.addColumn(routines, routines.deloadPercent);
      }
      if (from < 21) {
        await migrator.createTable(bodyWeights);
      }
      if (from < 22) {
        await migrator.addColumn(workoutExercises, workoutExercises.groupId);
        await migrator.addColumn(
          workoutExercises,
          workoutExercises.groupRestSeconds,
        );
      }
      if (from >= 21 && from < 23) {
        // Older databases got the table with this column in `createTable`.
        await migrator.addColumn(bodyWeights, bodyWeights.source);
      }
      if (from < 24) {
        await migrator.addColumn(setLogs, setLogs.repsMin);
        await migrator.addColumn(setLogs, setLogs.repsMax);
      }
      if (from < 25) {
        await migrator.createTable(dayPlanExercises);
        await migrator.createTable(dayHistory);
      }
      if (from < 26) {
        // Older steps may have created these tables with today's columns.
        for (final (TableInfo table, GeneratedColumn column) in [
          (setLogs, setLogs.isDrop),
          (workoutSetTargets, workoutSetTargets.isDrop),
          (workoutSetTargets, workoutSetTargets.dropPercent),
        ]) {
          if (!await _hasColumn(table.actualTableName, column.name)) {
            await migrator.addColumn(table, column);
          }
        }
      }
      if (from < 27) {
        for (final (TableInfo table, GeneratedColumn column) in [
          (workoutExercises, workoutExercises.timed),
          (setLogs, setLogs.isTimed),
        ]) {
          if (!await _hasColumn(table.actualTableName, column.name)) {
            await migrator.addColumn(table, column);
          }
        }
        // Sets of exercises held for time were already seconds.
        await customStatement(
          "UPDATE set_logs SET is_timed = 1 WHERE exercise_log_id IN "
          "(SELECT id FROM exercise_logs WHERE exercise IN "
          "(${Exercise.catalog.where((e) => e.timed).map((e) => "'${e.storageKey}'").join(',')}))",
        );
      }
      if (from < 28) {
        await migrator.createTable(equipmentItems);
        await migrator.createTable(exerciseEquipment);
        for (final (TableInfo table, GeneratedColumn column) in [
          (workoutExercises, workoutExercises.equipmentId),
          (setLogs, setLogs.equipmentId),
        ]) {
          if (!await _hasColumn(table.actualTableName, column.name)) {
            await migrator.addColumn(table, column);
          }
        }
      }
      if (from < 29) {
        if (!await _hasColumn(dayPicks.actualTableName, 'moved_from')) {
          await migrator.addColumn(dayPicks, dayPicks.movedFrom);
        }
        await migrator.createTable(upcomingWorkouts);
      }
      if (from < 30) {
        if (!await _hasColumn(sessions.actualTableName, 'gym_crowd')) {
          await migrator.addColumn(sessions, sessions.gymCrowd);
        }
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement(
        'INSERT OR IGNORE INTO app_settings (id, current_routine_id) VALUES (1, NULL)',
      );
    },
  );
}
