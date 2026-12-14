import 'package:drift/drift.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/equipment_item.dart';
import 'package:gym_app/domain/exercise.dart';

/// The user's equipment items and which exercises use them.
extension EquipmentQueries on GymRepository {
  EquipmentItem _item(EquipmentItemRow row) => EquipmentItem(
    id: row.id,
    name: row.name,
    base: Equipment.fromStorage(row.base),
    notes: row.notes,
    incrementKg: row.incrementKg,
  );

  /// Every equipment item, by name.
  Future<List<EquipmentItem>> equipmentItems() async {
    final rows = await (database.select(
      database.equipmentItems,
    )..orderBy([(row) => OrderingTerm.asc(row.name)])).get();
    return [for (final row in rows) _item(row)];
  }

  String _cleanName(String name) {
    final clean = name.trim();
    if (clean.isEmpty) {
      throw ArgumentError('Enter a name.');
    }
    return clean;
  }

  double? _cleanIncrement(double? kg) {
    if (kg == null) {
      return null;
    }
    if (kg <= 0 || kg.isNaN || kg.isInfinite) {
      throw ArgumentError('Enter a weight increment.');
    }
    return kg;
  }

  String? _cleanNotes(String? notes) {
    final clean = notes?.trim();
    return clean == null || clean.isEmpty ? null : clean;
  }

  /// Adds an item, and links it to [exercise] when given. Returns its id.
  Future<int> createEquipment({
    required String name,
    required Equipment base,
    String? notes,
    double? incrementKg,
    Exercise? exercise,
  }) {
    final clean = _cleanName(name);
    final step = _cleanIncrement(incrementKg);
    return database.transaction(() async {
      final id = await database
          .into(database.equipmentItems)
          .insert(
            EquipmentItemsCompanion.insert(
              name: clean,
              base: base.name,
              notes: Value(_cleanNotes(notes)),
              incrementKg: Value(step),
            ),
          );
      if (exercise != null) {
        await database
            .into(database.exerciseEquipment)
            .insert(
              ExerciseEquipmentCompanion.insert(
                exercise: exercise,
                equipmentId: id,
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
      return id;
    });
  }

  Future<void> updateEquipment(
    int id, {
    required String name,
    required Equipment base,
    String? notes,
    double? incrementKg,
  }) async {
    final updated =
        await (database.update(
          database.equipmentItems,
        )..where((row) => row.id.equals(id))).write(
          EquipmentItemsCompanion(
            name: Value(_cleanName(name)),
            base: Value(base.name),
            notes: Value(_cleanNotes(notes)),
            incrementKg: Value(_cleanIncrement(incrementKg)),
          ),
        );
    if (updated == 0) {
      throw ArgumentError('That equipment is gone.');
    }
  }

  /// Deletes an item. Sets logged with it keep their weights and lose the
  /// item; exercises using it by default fall back to none.
  Future<void> deleteEquipment(int id) {
    return database.transaction(() async {
      await (database.delete(
        database.exerciseEquipment,
      )..where((row) => row.equipmentId.equals(id))).go();
      await (database.update(database.setLogs)
            ..where((row) => row.equipmentId.equals(id)))
          .write(const SetLogsCompanion(equipmentId: Value(null)));
      await (database.update(database.workoutExercises)
            ..where((row) => row.equipmentId.equals(id)))
          .write(const WorkoutExercisesCompanion(equipmentId: Value(null)));
      await (database.delete(
        database.equipmentItems,
      )..where((row) => row.id.equals(id))).go();
    });
  }

  /// Items [exercise] can be done with, by name.
  Future<List<EquipmentItem>> equipmentFor(Exercise exercise) async {
    final query =
        database.select(database.equipmentItems).join([
            innerJoin(
              database.exerciseEquipment,
              database.exerciseEquipment.equipmentId.equalsExp(
                database.equipmentItems.id,
              ),
            ),
          ])
          ..where(database.exerciseEquipment.exercise.equalsValue(exercise))
          ..orderBy([OrderingTerm.asc(database.equipmentItems.name)]);
    final rows = await query.get();
    return [
      for (final row in rows) _item(row.readTable(database.equipmentItems)),
    ];
  }

  /// Sets which items [exercise] can be done with. Workouts that used an
  /// item taken away by default fall back to none.
  Future<void> setEquipmentFor(Exercise exercise, Set<int> ids) {
    return database.transaction(() async {
      await (database.delete(
        database.exerciseEquipment,
      )..where((row) => row.exercise.equalsValue(exercise))).go();
      for (final id in ids) {
        await database
            .into(database.exerciseEquipment)
            .insert(
              ExerciseEquipmentCompanion.insert(
                exercise: exercise,
                equipmentId: id,
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
      await (database.update(database.workoutExercises)..where(
            (row) =>
                row.exercise.equalsValue(exercise) &
                row.equipmentId.isNotNull() &
                row.equipmentId.isNotIn(ids),
          ))
          .write(const WorkoutExercisesCompanion(equipmentId: Value(null)));
    });
  }

  /// The item workout exercise [workoutExerciseId] uses by default. Null
  /// for none. The item becomes available for the exercise if it wasn't.
  Future<void> setDefaultEquipment(int workoutExerciseId, int? id) {
    return database.transaction(() async {
      final row = await (database.select(
        database.workoutExercises,
      )..where((row) => row.id.equals(workoutExerciseId))).getSingleOrNull();
      if (row == null) {
        throw ArgumentError('That exercise is gone.');
      }
      if (id != null) {
        await database
            .into(database.exerciseEquipment)
            .insert(
              ExerciseEquipmentCompanion.insert(
                exercise: row.exercise,
                equipmentId: id,
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
      await (database.update(database.workoutExercises)
            ..where((row) => row.id.equals(workoutExerciseId)))
          .write(WorkoutExercisesCompanion(equipmentId: Value(id)));
    });
  }

  /// Weight of the last work set of [exercise] done with item [id] before
  /// [before], in any routine. Null when it was never used.
  Future<double?> lastWeightWith(
    Exercise exercise,
    int id, {
    required String beforeIso,
  }) async {
    final row = await database
        .customSelect(
          '''
          SELECT sl.weight_kg AS weight_kg
          FROM set_logs sl
          JOIN exercise_logs el ON el.id = sl.exercise_log_id
          JOIN sessions s ON s.id = el.session_id
          WHERE el.exercise = ? AND sl.equipment_id = ?
            AND sl.is_warmup = 0 AND sl.is_drop = 0
            AND sl.weight_kg IS NOT NULL
            AND s.logged_on < ?
          ORDER BY s.logged_on DESC, s.id DESC, sl.set_index DESC
          LIMIT 1
          ''',
          variables: [
            Variable.withString(exercise.storageKey),
            Variable.withInt(id),
            Variable.withString(beforeIso),
          ],
        )
        .getSingleOrNull();
    return row?.readNullable<double>('weight_kg');
  }

  /// Marks every set of [exercise] logged on [loggedOn] in [routineId] as
  /// done with item [id] (null for none).
  Future<void> setLoggedEquipment({
    required int routineId,
    required DateTime loggedOn,
    required Exercise exercise,
    required int? id,
  }) async {
    await database.customUpdate(
      '''
      UPDATE set_logs SET equipment_id = ?
      WHERE exercise_log_id IN (
        SELECT el.id FROM exercise_logs el
        JOIN sessions s ON s.id = el.session_id
        WHERE s.routine_id = ? AND s.logged_on = ? AND el.exercise = ?
      )
      ''',
      variables: [
        Variable<int>(id),
        Variable.withInt(routineId),
        Variable.withString(formatIsoDate(loggedOn)),
        Variable.withString(exercise.storageKey),
      ],
      updates: {database.setLogs},
    );
  }
}
