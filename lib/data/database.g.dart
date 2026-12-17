// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $RoutinesTable extends Routines with TableInfo<$RoutinesTable, Routine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _anchorMondayMeta = const VerificationMeta(
    'anchorMonday',
  );
  @override
  late final GeneratedColumn<String> anchorMonday = GeneratedColumn<String>(
    'anchor_monday',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('static'),
  );
  static const VerificationMeta _incrementsEnabledMeta = const VerificationMeta(
    'incrementsEnabled',
  );
  @override
  late final GeneratedColumn<bool> incrementsEnabled = GeneratedColumn<bool>(
    'increments_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("increments_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _incrementAmountMeta = const VerificationMeta(
    'incrementAmount',
  );
  @override
  late final GeneratedColumn<double> incrementAmount = GeneratedColumn<double>(
    'increment_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(2.5),
  );
  static const VerificationMeta _incrementUnitMeta = const VerificationMeta(
    'incrementUnit',
  );
  @override
  late final GeneratedColumn<String> incrementUnit = GeneratedColumn<String>(
    'increment_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('kg'),
  );
  static const VerificationMeta _restSecondsMeta = const VerificationMeta(
    'restSeconds',
  );
  @override
  late final GeneratedColumn<int> restSeconds = GeneratedColumn<int>(
    'rest_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(90),
  );
  static const VerificationMeta _weekStartMeta = const VerificationMeta(
    'weekStart',
  );
  @override
  late final GeneratedColumn<int> weekStart = GeneratedColumn<int>(
    'week_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _exerciseRestSecondsMeta =
      const VerificationMeta('exerciseRestSeconds');
  @override
  late final GeneratedColumn<int> exerciseRestSeconds = GeneratedColumn<int>(
    'exercise_rest_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(120),
  );
  static const VerificationMeta _progressionModeMeta = const VerificationMeta(
    'progressionMode',
  );
  @override
  late final GeneratedColumn<String> progressionMode = GeneratedColumn<String>(
    'progression_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('linear_weight'),
  );
  static const VerificationMeta _volumeTargetMeta = const VerificationMeta(
    'volumeTarget',
  );
  @override
  late final GeneratedColumn<String> volumeTarget = GeneratedColumn<String>(
    'volume_target',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('reps'),
  );
  static const VerificationMeta _volumeStepMeta = const VerificationMeta(
    'volumeStep',
  );
  @override
  late final GeneratedColumn<int> volumeStep = GeneratedColumn<int>(
    'volume_step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _volumeMaxRepsMeta = const VerificationMeta(
    'volumeMaxReps',
  );
  @override
  late final GeneratedColumn<int> volumeMaxReps = GeneratedColumn<int>(
    'volume_max_reps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deloadEnabledMeta = const VerificationMeta(
    'deloadEnabled',
  );
  @override
  late final GeneratedColumn<bool> deloadEnabled = GeneratedColumn<bool>(
    'deload_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deload_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _deloadAfterMeta = const VerificationMeta(
    'deloadAfter',
  );
  @override
  late final GeneratedColumn<int> deloadAfter = GeneratedColumn<int>(
    'deload_after',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _deloadPercentMeta = const VerificationMeta(
    'deloadPercent',
  );
  @override
  late final GeneratedColumn<double> deloadPercent = GeneratedColumn<double>(
    'deload_percent',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(10),
  );
  static const VerificationMeta _rpeTargetMeta = const VerificationMeta(
    'rpeTarget',
  );
  @override
  late final GeneratedColumn<double> rpeTarget = GeneratedColumn<double>(
    'rpe_target',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(8),
  );
  static const VerificationMeta _rpeAdjustMeta = const VerificationMeta(
    'rpeAdjust',
  );
  @override
  late final GeneratedColumn<String> rpeAdjust = GeneratedColumn<String>(
    'rpe_adjust',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('weight'),
  );
  static const VerificationMeta _rpeKgPerPointMeta = const VerificationMeta(
    'rpeKgPerPoint',
  );
  @override
  late final GeneratedColumn<double> rpeKgPerPoint = GeneratedColumn<double>(
    'rpe_kg_per_point',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(2.5),
  );
  static const VerificationMeta _rpeRepsPerPointMeta = const VerificationMeta(
    'rpeRepsPerPoint',
  );
  @override
  late final GeneratedColumn<int> rpeRepsPerPoint = GeneratedColumn<int>(
    'rpe_reps_per_point',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    createdAt,
    anchorMonday,
    kind,
    incrementsEnabled,
    incrementAmount,
    incrementUnit,
    restSeconds,
    weekStart,
    exerciseRestSeconds,
    progressionMode,
    volumeTarget,
    volumeStep,
    volumeMaxReps,
    deloadEnabled,
    deloadAfter,
    deloadPercent,
    rpeTarget,
    rpeAdjust,
    rpeKgPerPoint,
    rpeRepsPerPoint,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routines';
  @override
  VerificationContext validateIntegrity(
    Insertable<Routine> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('anchor_monday')) {
      context.handle(
        _anchorMondayMeta,
        anchorMonday.isAcceptableOrUnknown(
          data['anchor_monday']!,
          _anchorMondayMeta,
        ),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('increments_enabled')) {
      context.handle(
        _incrementsEnabledMeta,
        incrementsEnabled.isAcceptableOrUnknown(
          data['increments_enabled']!,
          _incrementsEnabledMeta,
        ),
      );
    }
    if (data.containsKey('increment_amount')) {
      context.handle(
        _incrementAmountMeta,
        incrementAmount.isAcceptableOrUnknown(
          data['increment_amount']!,
          _incrementAmountMeta,
        ),
      );
    }
    if (data.containsKey('increment_unit')) {
      context.handle(
        _incrementUnitMeta,
        incrementUnit.isAcceptableOrUnknown(
          data['increment_unit']!,
          _incrementUnitMeta,
        ),
      );
    }
    if (data.containsKey('rest_seconds')) {
      context.handle(
        _restSecondsMeta,
        restSeconds.isAcceptableOrUnknown(
          data['rest_seconds']!,
          _restSecondsMeta,
        ),
      );
    }
    if (data.containsKey('week_start')) {
      context.handle(
        _weekStartMeta,
        weekStart.isAcceptableOrUnknown(data['week_start']!, _weekStartMeta),
      );
    }
    if (data.containsKey('exercise_rest_seconds')) {
      context.handle(
        _exerciseRestSecondsMeta,
        exerciseRestSeconds.isAcceptableOrUnknown(
          data['exercise_rest_seconds']!,
          _exerciseRestSecondsMeta,
        ),
      );
    }
    if (data.containsKey('progression_mode')) {
      context.handle(
        _progressionModeMeta,
        progressionMode.isAcceptableOrUnknown(
          data['progression_mode']!,
          _progressionModeMeta,
        ),
      );
    }
    if (data.containsKey('volume_target')) {
      context.handle(
        _volumeTargetMeta,
        volumeTarget.isAcceptableOrUnknown(
          data['volume_target']!,
          _volumeTargetMeta,
        ),
      );
    }
    if (data.containsKey('volume_step')) {
      context.handle(
        _volumeStepMeta,
        volumeStep.isAcceptableOrUnknown(data['volume_step']!, _volumeStepMeta),
      );
    }
    if (data.containsKey('volume_max_reps')) {
      context.handle(
        _volumeMaxRepsMeta,
        volumeMaxReps.isAcceptableOrUnknown(
          data['volume_max_reps']!,
          _volumeMaxRepsMeta,
        ),
      );
    }
    if (data.containsKey('deload_enabled')) {
      context.handle(
        _deloadEnabledMeta,
        deloadEnabled.isAcceptableOrUnknown(
          data['deload_enabled']!,
          _deloadEnabledMeta,
        ),
      );
    }
    if (data.containsKey('deload_after')) {
      context.handle(
        _deloadAfterMeta,
        deloadAfter.isAcceptableOrUnknown(
          data['deload_after']!,
          _deloadAfterMeta,
        ),
      );
    }
    if (data.containsKey('deload_percent')) {
      context.handle(
        _deloadPercentMeta,
        deloadPercent.isAcceptableOrUnknown(
          data['deload_percent']!,
          _deloadPercentMeta,
        ),
      );
    }
    if (data.containsKey('rpe_target')) {
      context.handle(
        _rpeTargetMeta,
        rpeTarget.isAcceptableOrUnknown(data['rpe_target']!, _rpeTargetMeta),
      );
    }
    if (data.containsKey('rpe_adjust')) {
      context.handle(
        _rpeAdjustMeta,
        rpeAdjust.isAcceptableOrUnknown(data['rpe_adjust']!, _rpeAdjustMeta),
      );
    }
    if (data.containsKey('rpe_kg_per_point')) {
      context.handle(
        _rpeKgPerPointMeta,
        rpeKgPerPoint.isAcceptableOrUnknown(
          data['rpe_kg_per_point']!,
          _rpeKgPerPointMeta,
        ),
      );
    }
    if (data.containsKey('rpe_reps_per_point')) {
      context.handle(
        _rpeRepsPerPointMeta,
        rpeRepsPerPoint.isAcceptableOrUnknown(
          data['rpe_reps_per_point']!,
          _rpeRepsPerPointMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Routine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Routine(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      anchorMonday: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anchor_monday'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      incrementsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}increments_enabled'],
      )!,
      incrementAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}increment_amount'],
      )!,
      incrementUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}increment_unit'],
      )!,
      restSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_seconds'],
      )!,
      weekStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}week_start'],
      )!,
      exerciseRestSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exercise_rest_seconds'],
      )!,
      progressionMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}progression_mode'],
      )!,
      volumeTarget: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}volume_target'],
      )!,
      volumeStep: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}volume_step'],
      )!,
      volumeMaxReps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}volume_max_reps'],
      ),
      deloadEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deload_enabled'],
      )!,
      deloadAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deload_after'],
      )!,
      deloadPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}deload_percent'],
      )!,
      rpeTarget: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rpe_target'],
      )!,
      rpeAdjust: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rpe_adjust'],
      )!,
      rpeKgPerPoint: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rpe_kg_per_point'],
      )!,
      rpeRepsPerPoint: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rpe_reps_per_point'],
      )!,
    );
  }

  @override
  $RoutinesTable createAlias(String alias) {
    return $RoutinesTable(attachedDatabase, alias);
  }
}

class Routine extends DataClass implements Insertable<Routine> {
  final int id;
  final String name;
  final DateTime createdAt;

  /// Monday a 12-week template starts. A custom pattern stores its start
  /// date here instead, and that date does not have to be a Monday.
  final String? anchorMonday;

  /// `static` follows the week. `dynamic` is chosen each day.
  final String kind;
  final bool incrementsEnabled;

  /// Added after a finished session. Zero adds nothing.
  final double incrementAmount;

  /// `kg` adds that many kilograms. `percent` adds that share of the weight.
  final String incrementUnit;

  /// Default rest between strength sets, in seconds.
  final int restSeconds;

  /// Weekday (1 Monday … 7 Sunday) a weekly routine's week starts on.
  final int weekStart;

  /// Default rest after the last set of an exercise, before the next one.
  final int exerciseRestSeconds;

  /// How lifts move forward. See `ProgressionMode`. Separate from [kind].
  final String progressionMode;

  /// Linear volume: `reps` or `sets`, how many to add, and the rep-range top.
  final String volumeTarget;
  final int volumeStep;
  final int? volumeMaxReps;

  /// Linear weight deloads. See `DeloadSettings`.
  final bool deloadEnabled;
  final int deloadAfter;
  final double deloadPercent;

  /// RPE progression rules. See `RpeSettings`.
  final double rpeTarget;
  final String rpeAdjust;
  final double rpeKgPerPoint;
  final int rpeRepsPerPoint;
  const Routine({
    required this.id,
    required this.name,
    required this.createdAt,
    this.anchorMonday,
    required this.kind,
    required this.incrementsEnabled,
    required this.incrementAmount,
    required this.incrementUnit,
    required this.restSeconds,
    required this.weekStart,
    required this.exerciseRestSeconds,
    required this.progressionMode,
    required this.volumeTarget,
    required this.volumeStep,
    this.volumeMaxReps,
    required this.deloadEnabled,
    required this.deloadAfter,
    required this.deloadPercent,
    required this.rpeTarget,
    required this.rpeAdjust,
    required this.rpeKgPerPoint,
    required this.rpeRepsPerPoint,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || anchorMonday != null) {
      map['anchor_monday'] = Variable<String>(anchorMonday);
    }
    map['kind'] = Variable<String>(kind);
    map['increments_enabled'] = Variable<bool>(incrementsEnabled);
    map['increment_amount'] = Variable<double>(incrementAmount);
    map['increment_unit'] = Variable<String>(incrementUnit);
    map['rest_seconds'] = Variable<int>(restSeconds);
    map['week_start'] = Variable<int>(weekStart);
    map['exercise_rest_seconds'] = Variable<int>(exerciseRestSeconds);
    map['progression_mode'] = Variable<String>(progressionMode);
    map['volume_target'] = Variable<String>(volumeTarget);
    map['volume_step'] = Variable<int>(volumeStep);
    if (!nullToAbsent || volumeMaxReps != null) {
      map['volume_max_reps'] = Variable<int>(volumeMaxReps);
    }
    map['deload_enabled'] = Variable<bool>(deloadEnabled);
    map['deload_after'] = Variable<int>(deloadAfter);
    map['deload_percent'] = Variable<double>(deloadPercent);
    map['rpe_target'] = Variable<double>(rpeTarget);
    map['rpe_adjust'] = Variable<String>(rpeAdjust);
    map['rpe_kg_per_point'] = Variable<double>(rpeKgPerPoint);
    map['rpe_reps_per_point'] = Variable<int>(rpeRepsPerPoint);
    return map;
  }

  RoutinesCompanion toCompanion(bool nullToAbsent) {
    return RoutinesCompanion(
      id: Value(id),
      name: Value(name),
      createdAt: Value(createdAt),
      anchorMonday: anchorMonday == null && nullToAbsent
          ? const Value.absent()
          : Value(anchorMonday),
      kind: Value(kind),
      incrementsEnabled: Value(incrementsEnabled),
      incrementAmount: Value(incrementAmount),
      incrementUnit: Value(incrementUnit),
      restSeconds: Value(restSeconds),
      weekStart: Value(weekStart),
      exerciseRestSeconds: Value(exerciseRestSeconds),
      progressionMode: Value(progressionMode),
      volumeTarget: Value(volumeTarget),
      volumeStep: Value(volumeStep),
      volumeMaxReps: volumeMaxReps == null && nullToAbsent
          ? const Value.absent()
          : Value(volumeMaxReps),
      deloadEnabled: Value(deloadEnabled),
      deloadAfter: Value(deloadAfter),
      deloadPercent: Value(deloadPercent),
      rpeTarget: Value(rpeTarget),
      rpeAdjust: Value(rpeAdjust),
      rpeKgPerPoint: Value(rpeKgPerPoint),
      rpeRepsPerPoint: Value(rpeRepsPerPoint),
    );
  }

  factory Routine.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Routine(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      anchorMonday: serializer.fromJson<String?>(json['anchorMonday']),
      kind: serializer.fromJson<String>(json['kind']),
      incrementsEnabled: serializer.fromJson<bool>(json['incrementsEnabled']),
      incrementAmount: serializer.fromJson<double>(json['incrementAmount']),
      incrementUnit: serializer.fromJson<String>(json['incrementUnit']),
      restSeconds: serializer.fromJson<int>(json['restSeconds']),
      weekStart: serializer.fromJson<int>(json['weekStart']),
      exerciseRestSeconds: serializer.fromJson<int>(
        json['exerciseRestSeconds'],
      ),
      progressionMode: serializer.fromJson<String>(json['progressionMode']),
      volumeTarget: serializer.fromJson<String>(json['volumeTarget']),
      volumeStep: serializer.fromJson<int>(json['volumeStep']),
      volumeMaxReps: serializer.fromJson<int?>(json['volumeMaxReps']),
      deloadEnabled: serializer.fromJson<bool>(json['deloadEnabled']),
      deloadAfter: serializer.fromJson<int>(json['deloadAfter']),
      deloadPercent: serializer.fromJson<double>(json['deloadPercent']),
      rpeTarget: serializer.fromJson<double>(json['rpeTarget']),
      rpeAdjust: serializer.fromJson<String>(json['rpeAdjust']),
      rpeKgPerPoint: serializer.fromJson<double>(json['rpeKgPerPoint']),
      rpeRepsPerPoint: serializer.fromJson<int>(json['rpeRepsPerPoint']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'anchorMonday': serializer.toJson<String?>(anchorMonday),
      'kind': serializer.toJson<String>(kind),
      'incrementsEnabled': serializer.toJson<bool>(incrementsEnabled),
      'incrementAmount': serializer.toJson<double>(incrementAmount),
      'incrementUnit': serializer.toJson<String>(incrementUnit),
      'restSeconds': serializer.toJson<int>(restSeconds),
      'weekStart': serializer.toJson<int>(weekStart),
      'exerciseRestSeconds': serializer.toJson<int>(exerciseRestSeconds),
      'progressionMode': serializer.toJson<String>(progressionMode),
      'volumeTarget': serializer.toJson<String>(volumeTarget),
      'volumeStep': serializer.toJson<int>(volumeStep),
      'volumeMaxReps': serializer.toJson<int?>(volumeMaxReps),
      'deloadEnabled': serializer.toJson<bool>(deloadEnabled),
      'deloadAfter': serializer.toJson<int>(deloadAfter),
      'deloadPercent': serializer.toJson<double>(deloadPercent),
      'rpeTarget': serializer.toJson<double>(rpeTarget),
      'rpeAdjust': serializer.toJson<String>(rpeAdjust),
      'rpeKgPerPoint': serializer.toJson<double>(rpeKgPerPoint),
      'rpeRepsPerPoint': serializer.toJson<int>(rpeRepsPerPoint),
    };
  }

  Routine copyWith({
    int? id,
    String? name,
    DateTime? createdAt,
    Value<String?> anchorMonday = const Value.absent(),
    String? kind,
    bool? incrementsEnabled,
    double? incrementAmount,
    String? incrementUnit,
    int? restSeconds,
    int? weekStart,
    int? exerciseRestSeconds,
    String? progressionMode,
    String? volumeTarget,
    int? volumeStep,
    Value<int?> volumeMaxReps = const Value.absent(),
    bool? deloadEnabled,
    int? deloadAfter,
    double? deloadPercent,
    double? rpeTarget,
    String? rpeAdjust,
    double? rpeKgPerPoint,
    int? rpeRepsPerPoint,
  }) => Routine(
    id: id ?? this.id,
    name: name ?? this.name,
    createdAt: createdAt ?? this.createdAt,
    anchorMonday: anchorMonday.present ? anchorMonday.value : this.anchorMonday,
    kind: kind ?? this.kind,
    incrementsEnabled: incrementsEnabled ?? this.incrementsEnabled,
    incrementAmount: incrementAmount ?? this.incrementAmount,
    incrementUnit: incrementUnit ?? this.incrementUnit,
    restSeconds: restSeconds ?? this.restSeconds,
    weekStart: weekStart ?? this.weekStart,
    exerciseRestSeconds: exerciseRestSeconds ?? this.exerciseRestSeconds,
    progressionMode: progressionMode ?? this.progressionMode,
    volumeTarget: volumeTarget ?? this.volumeTarget,
    volumeStep: volumeStep ?? this.volumeStep,
    volumeMaxReps: volumeMaxReps.present
        ? volumeMaxReps.value
        : this.volumeMaxReps,
    deloadEnabled: deloadEnabled ?? this.deloadEnabled,
    deloadAfter: deloadAfter ?? this.deloadAfter,
    deloadPercent: deloadPercent ?? this.deloadPercent,
    rpeTarget: rpeTarget ?? this.rpeTarget,
    rpeAdjust: rpeAdjust ?? this.rpeAdjust,
    rpeKgPerPoint: rpeKgPerPoint ?? this.rpeKgPerPoint,
    rpeRepsPerPoint: rpeRepsPerPoint ?? this.rpeRepsPerPoint,
  );
  Routine copyWithCompanion(RoutinesCompanion data) {
    return Routine(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      anchorMonday: data.anchorMonday.present
          ? data.anchorMonday.value
          : this.anchorMonday,
      kind: data.kind.present ? data.kind.value : this.kind,
      incrementsEnabled: data.incrementsEnabled.present
          ? data.incrementsEnabled.value
          : this.incrementsEnabled,
      incrementAmount: data.incrementAmount.present
          ? data.incrementAmount.value
          : this.incrementAmount,
      incrementUnit: data.incrementUnit.present
          ? data.incrementUnit.value
          : this.incrementUnit,
      restSeconds: data.restSeconds.present
          ? data.restSeconds.value
          : this.restSeconds,
      weekStart: data.weekStart.present ? data.weekStart.value : this.weekStart,
      exerciseRestSeconds: data.exerciseRestSeconds.present
          ? data.exerciseRestSeconds.value
          : this.exerciseRestSeconds,
      progressionMode: data.progressionMode.present
          ? data.progressionMode.value
          : this.progressionMode,
      volumeTarget: data.volumeTarget.present
          ? data.volumeTarget.value
          : this.volumeTarget,
      volumeStep: data.volumeStep.present
          ? data.volumeStep.value
          : this.volumeStep,
      volumeMaxReps: data.volumeMaxReps.present
          ? data.volumeMaxReps.value
          : this.volumeMaxReps,
      deloadEnabled: data.deloadEnabled.present
          ? data.deloadEnabled.value
          : this.deloadEnabled,
      deloadAfter: data.deloadAfter.present
          ? data.deloadAfter.value
          : this.deloadAfter,
      deloadPercent: data.deloadPercent.present
          ? data.deloadPercent.value
          : this.deloadPercent,
      rpeTarget: data.rpeTarget.present ? data.rpeTarget.value : this.rpeTarget,
      rpeAdjust: data.rpeAdjust.present ? data.rpeAdjust.value : this.rpeAdjust,
      rpeKgPerPoint: data.rpeKgPerPoint.present
          ? data.rpeKgPerPoint.value
          : this.rpeKgPerPoint,
      rpeRepsPerPoint: data.rpeRepsPerPoint.present
          ? data.rpeRepsPerPoint.value
          : this.rpeRepsPerPoint,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Routine(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('anchorMonday: $anchorMonday, ')
          ..write('kind: $kind, ')
          ..write('incrementsEnabled: $incrementsEnabled, ')
          ..write('incrementAmount: $incrementAmount, ')
          ..write('incrementUnit: $incrementUnit, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('weekStart: $weekStart, ')
          ..write('exerciseRestSeconds: $exerciseRestSeconds, ')
          ..write('progressionMode: $progressionMode, ')
          ..write('volumeTarget: $volumeTarget, ')
          ..write('volumeStep: $volumeStep, ')
          ..write('volumeMaxReps: $volumeMaxReps, ')
          ..write('deloadEnabled: $deloadEnabled, ')
          ..write('deloadAfter: $deloadAfter, ')
          ..write('deloadPercent: $deloadPercent, ')
          ..write('rpeTarget: $rpeTarget, ')
          ..write('rpeAdjust: $rpeAdjust, ')
          ..write('rpeKgPerPoint: $rpeKgPerPoint, ')
          ..write('rpeRepsPerPoint: $rpeRepsPerPoint')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    name,
    createdAt,
    anchorMonday,
    kind,
    incrementsEnabled,
    incrementAmount,
    incrementUnit,
    restSeconds,
    weekStart,
    exerciseRestSeconds,
    progressionMode,
    volumeTarget,
    volumeStep,
    volumeMaxReps,
    deloadEnabled,
    deloadAfter,
    deloadPercent,
    rpeTarget,
    rpeAdjust,
    rpeKgPerPoint,
    rpeRepsPerPoint,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Routine &&
          other.id == this.id &&
          other.name == this.name &&
          other.createdAt == this.createdAt &&
          other.anchorMonday == this.anchorMonday &&
          other.kind == this.kind &&
          other.incrementsEnabled == this.incrementsEnabled &&
          other.incrementAmount == this.incrementAmount &&
          other.incrementUnit == this.incrementUnit &&
          other.restSeconds == this.restSeconds &&
          other.weekStart == this.weekStart &&
          other.exerciseRestSeconds == this.exerciseRestSeconds &&
          other.progressionMode == this.progressionMode &&
          other.volumeTarget == this.volumeTarget &&
          other.volumeStep == this.volumeStep &&
          other.volumeMaxReps == this.volumeMaxReps &&
          other.deloadEnabled == this.deloadEnabled &&
          other.deloadAfter == this.deloadAfter &&
          other.deloadPercent == this.deloadPercent &&
          other.rpeTarget == this.rpeTarget &&
          other.rpeAdjust == this.rpeAdjust &&
          other.rpeKgPerPoint == this.rpeKgPerPoint &&
          other.rpeRepsPerPoint == this.rpeRepsPerPoint);
}

class RoutinesCompanion extends UpdateCompanion<Routine> {
  final Value<int> id;
  final Value<String> name;
  final Value<DateTime> createdAt;
  final Value<String?> anchorMonday;
  final Value<String> kind;
  final Value<bool> incrementsEnabled;
  final Value<double> incrementAmount;
  final Value<String> incrementUnit;
  final Value<int> restSeconds;
  final Value<int> weekStart;
  final Value<int> exerciseRestSeconds;
  final Value<String> progressionMode;
  final Value<String> volumeTarget;
  final Value<int> volumeStep;
  final Value<int?> volumeMaxReps;
  final Value<bool> deloadEnabled;
  final Value<int> deloadAfter;
  final Value<double> deloadPercent;
  final Value<double> rpeTarget;
  final Value<String> rpeAdjust;
  final Value<double> rpeKgPerPoint;
  final Value<int> rpeRepsPerPoint;
  const RoutinesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.anchorMonday = const Value.absent(),
    this.kind = const Value.absent(),
    this.incrementsEnabled = const Value.absent(),
    this.incrementAmount = const Value.absent(),
    this.incrementUnit = const Value.absent(),
    this.restSeconds = const Value.absent(),
    this.weekStart = const Value.absent(),
    this.exerciseRestSeconds = const Value.absent(),
    this.progressionMode = const Value.absent(),
    this.volumeTarget = const Value.absent(),
    this.volumeStep = const Value.absent(),
    this.volumeMaxReps = const Value.absent(),
    this.deloadEnabled = const Value.absent(),
    this.deloadAfter = const Value.absent(),
    this.deloadPercent = const Value.absent(),
    this.rpeTarget = const Value.absent(),
    this.rpeAdjust = const Value.absent(),
    this.rpeKgPerPoint = const Value.absent(),
    this.rpeRepsPerPoint = const Value.absent(),
  });
  RoutinesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.createdAt = const Value.absent(),
    this.anchorMonday = const Value.absent(),
    this.kind = const Value.absent(),
    this.incrementsEnabled = const Value.absent(),
    this.incrementAmount = const Value.absent(),
    this.incrementUnit = const Value.absent(),
    this.restSeconds = const Value.absent(),
    this.weekStart = const Value.absent(),
    this.exerciseRestSeconds = const Value.absent(),
    this.progressionMode = const Value.absent(),
    this.volumeTarget = const Value.absent(),
    this.volumeStep = const Value.absent(),
    this.volumeMaxReps = const Value.absent(),
    this.deloadEnabled = const Value.absent(),
    this.deloadAfter = const Value.absent(),
    this.deloadPercent = const Value.absent(),
    this.rpeTarget = const Value.absent(),
    this.rpeAdjust = const Value.absent(),
    this.rpeKgPerPoint = const Value.absent(),
    this.rpeRepsPerPoint = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Routine> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<DateTime>? createdAt,
    Expression<String>? anchorMonday,
    Expression<String>? kind,
    Expression<bool>? incrementsEnabled,
    Expression<double>? incrementAmount,
    Expression<String>? incrementUnit,
    Expression<int>? restSeconds,
    Expression<int>? weekStart,
    Expression<int>? exerciseRestSeconds,
    Expression<String>? progressionMode,
    Expression<String>? volumeTarget,
    Expression<int>? volumeStep,
    Expression<int>? volumeMaxReps,
    Expression<bool>? deloadEnabled,
    Expression<int>? deloadAfter,
    Expression<double>? deloadPercent,
    Expression<double>? rpeTarget,
    Expression<String>? rpeAdjust,
    Expression<double>? rpeKgPerPoint,
    Expression<int>? rpeRepsPerPoint,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
      if (anchorMonday != null) 'anchor_monday': anchorMonday,
      if (kind != null) 'kind': kind,
      if (incrementsEnabled != null) 'increments_enabled': incrementsEnabled,
      if (incrementAmount != null) 'increment_amount': incrementAmount,
      if (incrementUnit != null) 'increment_unit': incrementUnit,
      if (restSeconds != null) 'rest_seconds': restSeconds,
      if (weekStart != null) 'week_start': weekStart,
      if (exerciseRestSeconds != null)
        'exercise_rest_seconds': exerciseRestSeconds,
      if (progressionMode != null) 'progression_mode': progressionMode,
      if (volumeTarget != null) 'volume_target': volumeTarget,
      if (volumeStep != null) 'volume_step': volumeStep,
      if (volumeMaxReps != null) 'volume_max_reps': volumeMaxReps,
      if (deloadEnabled != null) 'deload_enabled': deloadEnabled,
      if (deloadAfter != null) 'deload_after': deloadAfter,
      if (deloadPercent != null) 'deload_percent': deloadPercent,
      if (rpeTarget != null) 'rpe_target': rpeTarget,
      if (rpeAdjust != null) 'rpe_adjust': rpeAdjust,
      if (rpeKgPerPoint != null) 'rpe_kg_per_point': rpeKgPerPoint,
      if (rpeRepsPerPoint != null) 'rpe_reps_per_point': rpeRepsPerPoint,
    });
  }

  RoutinesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<DateTime>? createdAt,
    Value<String?>? anchorMonday,
    Value<String>? kind,
    Value<bool>? incrementsEnabled,
    Value<double>? incrementAmount,
    Value<String>? incrementUnit,
    Value<int>? restSeconds,
    Value<int>? weekStart,
    Value<int>? exerciseRestSeconds,
    Value<String>? progressionMode,
    Value<String>? volumeTarget,
    Value<int>? volumeStep,
    Value<int?>? volumeMaxReps,
    Value<bool>? deloadEnabled,
    Value<int>? deloadAfter,
    Value<double>? deloadPercent,
    Value<double>? rpeTarget,
    Value<String>? rpeAdjust,
    Value<double>? rpeKgPerPoint,
    Value<int>? rpeRepsPerPoint,
  }) {
    return RoutinesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      anchorMonday: anchorMonday ?? this.anchorMonday,
      kind: kind ?? this.kind,
      incrementsEnabled: incrementsEnabled ?? this.incrementsEnabled,
      incrementAmount: incrementAmount ?? this.incrementAmount,
      incrementUnit: incrementUnit ?? this.incrementUnit,
      restSeconds: restSeconds ?? this.restSeconds,
      weekStart: weekStart ?? this.weekStart,
      exerciseRestSeconds: exerciseRestSeconds ?? this.exerciseRestSeconds,
      progressionMode: progressionMode ?? this.progressionMode,
      volumeTarget: volumeTarget ?? this.volumeTarget,
      volumeStep: volumeStep ?? this.volumeStep,
      volumeMaxReps: volumeMaxReps ?? this.volumeMaxReps,
      deloadEnabled: deloadEnabled ?? this.deloadEnabled,
      deloadAfter: deloadAfter ?? this.deloadAfter,
      deloadPercent: deloadPercent ?? this.deloadPercent,
      rpeTarget: rpeTarget ?? this.rpeTarget,
      rpeAdjust: rpeAdjust ?? this.rpeAdjust,
      rpeKgPerPoint: rpeKgPerPoint ?? this.rpeKgPerPoint,
      rpeRepsPerPoint: rpeRepsPerPoint ?? this.rpeRepsPerPoint,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (anchorMonday.present) {
      map['anchor_monday'] = Variable<String>(anchorMonday.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (incrementsEnabled.present) {
      map['increments_enabled'] = Variable<bool>(incrementsEnabled.value);
    }
    if (incrementAmount.present) {
      map['increment_amount'] = Variable<double>(incrementAmount.value);
    }
    if (incrementUnit.present) {
      map['increment_unit'] = Variable<String>(incrementUnit.value);
    }
    if (restSeconds.present) {
      map['rest_seconds'] = Variable<int>(restSeconds.value);
    }
    if (weekStart.present) {
      map['week_start'] = Variable<int>(weekStart.value);
    }
    if (exerciseRestSeconds.present) {
      map['exercise_rest_seconds'] = Variable<int>(exerciseRestSeconds.value);
    }
    if (progressionMode.present) {
      map['progression_mode'] = Variable<String>(progressionMode.value);
    }
    if (volumeTarget.present) {
      map['volume_target'] = Variable<String>(volumeTarget.value);
    }
    if (volumeStep.present) {
      map['volume_step'] = Variable<int>(volumeStep.value);
    }
    if (volumeMaxReps.present) {
      map['volume_max_reps'] = Variable<int>(volumeMaxReps.value);
    }
    if (deloadEnabled.present) {
      map['deload_enabled'] = Variable<bool>(deloadEnabled.value);
    }
    if (deloadAfter.present) {
      map['deload_after'] = Variable<int>(deloadAfter.value);
    }
    if (deloadPercent.present) {
      map['deload_percent'] = Variable<double>(deloadPercent.value);
    }
    if (rpeTarget.present) {
      map['rpe_target'] = Variable<double>(rpeTarget.value);
    }
    if (rpeAdjust.present) {
      map['rpe_adjust'] = Variable<String>(rpeAdjust.value);
    }
    if (rpeKgPerPoint.present) {
      map['rpe_kg_per_point'] = Variable<double>(rpeKgPerPoint.value);
    }
    if (rpeRepsPerPoint.present) {
      map['rpe_reps_per_point'] = Variable<int>(rpeRepsPerPoint.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutinesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('anchorMonday: $anchorMonday, ')
          ..write('kind: $kind, ')
          ..write('incrementsEnabled: $incrementsEnabled, ')
          ..write('incrementAmount: $incrementAmount, ')
          ..write('incrementUnit: $incrementUnit, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('weekStart: $weekStart, ')
          ..write('exerciseRestSeconds: $exerciseRestSeconds, ')
          ..write('progressionMode: $progressionMode, ')
          ..write('volumeTarget: $volumeTarget, ')
          ..write('volumeStep: $volumeStep, ')
          ..write('volumeMaxReps: $volumeMaxReps, ')
          ..write('deloadEnabled: $deloadEnabled, ')
          ..write('deloadAfter: $deloadAfter, ')
          ..write('deloadPercent: $deloadPercent, ')
          ..write('rpeTarget: $rpeTarget, ')
          ..write('rpeAdjust: $rpeAdjust, ')
          ..write('rpeKgPerPoint: $rpeKgPerPoint, ')
          ..write('rpeRepsPerPoint: $rpeRepsPerPoint')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currentRoutineIdMeta = const VerificationMeta(
    'currentRoutineId',
  );
  @override
  late final GeneratedColumn<int> currentRoutineId = GeneratedColumn<int>(
    'current_routine_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES routines (id)',
    ),
  );
  static const VerificationMeta _advancedModeMeta = const VerificationMeta(
    'advancedMode',
  );
  @override
  late final GeneratedColumn<bool> advancedMode = GeneratedColumn<bool>(
    'advanced_mode',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("advanced_mode" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _barKgMeta = const VerificationMeta('barKg');
  @override
  late final GeneratedColumn<double> barKg = GeneratedColumn<double>(
    'bar_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(20),
  );
  static const VerificationMeta _platesKgMeta = const VerificationMeta(
    'platesKg',
  );
  @override
  late final GeneratedColumn<String> platesKg = GeneratedColumn<String>(
    'plates_kg',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('25,20,15,10,5,2.5,1.25'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    currentRoutineId,
    advancedMode,
    barKg,
    platesKg,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('current_routine_id')) {
      context.handle(
        _currentRoutineIdMeta,
        currentRoutineId.isAcceptableOrUnknown(
          data['current_routine_id']!,
          _currentRoutineIdMeta,
        ),
      );
    }
    if (data.containsKey('advanced_mode')) {
      context.handle(
        _advancedModeMeta,
        advancedMode.isAcceptableOrUnknown(
          data['advanced_mode']!,
          _advancedModeMeta,
        ),
      );
    }
    if (data.containsKey('bar_kg')) {
      context.handle(
        _barKgMeta,
        barKg.isAcceptableOrUnknown(data['bar_kg']!, _barKgMeta),
      );
    }
    if (data.containsKey('plates_kg')) {
      context.handle(
        _platesKgMeta,
        platesKg.isAcceptableOrUnknown(data['plates_kg']!, _platesKgMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      currentRoutineId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_routine_id'],
      ),
      advancedMode: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}advanced_mode'],
      )!,
      barKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bar_kg'],
      )!,
      platesKg: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plates_kg'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final int id;
  final int? currentRoutineId;

  /// Shows advanced features such as RPE progression.
  final bool advancedMode;

  /// Bar of the user's gym, in kilograms. Read by the plate calculator.
  final double barKg;

  /// Plates of the user's gym in kilograms, comma separated, heaviest first.
  final String platesKg;
  const AppSetting({
    required this.id,
    this.currentRoutineId,
    required this.advancedMode,
    required this.barKg,
    required this.platesKg,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || currentRoutineId != null) {
      map['current_routine_id'] = Variable<int>(currentRoutineId);
    }
    map['advanced_mode'] = Variable<bool>(advancedMode);
    map['bar_kg'] = Variable<double>(barKg);
    map['plates_kg'] = Variable<String>(platesKg);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      currentRoutineId: currentRoutineId == null && nullToAbsent
          ? const Value.absent()
          : Value(currentRoutineId),
      advancedMode: Value(advancedMode),
      barKg: Value(barKg),
      platesKg: Value(platesKg),
    );
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      id: serializer.fromJson<int>(json['id']),
      currentRoutineId: serializer.fromJson<int?>(json['currentRoutineId']),
      advancedMode: serializer.fromJson<bool>(json['advancedMode']),
      barKg: serializer.fromJson<double>(json['barKg']),
      platesKg: serializer.fromJson<String>(json['platesKg']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'currentRoutineId': serializer.toJson<int?>(currentRoutineId),
      'advancedMode': serializer.toJson<bool>(advancedMode),
      'barKg': serializer.toJson<double>(barKg),
      'platesKg': serializer.toJson<String>(platesKg),
    };
  }

  AppSetting copyWith({
    int? id,
    Value<int?> currentRoutineId = const Value.absent(),
    bool? advancedMode,
    double? barKg,
    String? platesKg,
  }) => AppSetting(
    id: id ?? this.id,
    currentRoutineId: currentRoutineId.present
        ? currentRoutineId.value
        : this.currentRoutineId,
    advancedMode: advancedMode ?? this.advancedMode,
    barKg: barKg ?? this.barKg,
    platesKg: platesKg ?? this.platesKg,
  );
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      id: data.id.present ? data.id.value : this.id,
      currentRoutineId: data.currentRoutineId.present
          ? data.currentRoutineId.value
          : this.currentRoutineId,
      advancedMode: data.advancedMode.present
          ? data.advancedMode.value
          : this.advancedMode,
      barKg: data.barKg.present ? data.barKg.value : this.barKg,
      platesKg: data.platesKg.present ? data.platesKg.value : this.platesKg,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('id: $id, ')
          ..write('currentRoutineId: $currentRoutineId, ')
          ..write('advancedMode: $advancedMode, ')
          ..write('barKg: $barKg, ')
          ..write('platesKg: $platesKg')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, currentRoutineId, advancedMode, barKg, platesKg);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.id == this.id &&
          other.currentRoutineId == this.currentRoutineId &&
          other.advancedMode == this.advancedMode &&
          other.barKg == this.barKg &&
          other.platesKg == this.platesKg);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<int> id;
  final Value<int?> currentRoutineId;
  final Value<bool> advancedMode;
  final Value<double> barKg;
  final Value<String> platesKg;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.currentRoutineId = const Value.absent(),
    this.advancedMode = const Value.absent(),
    this.barKg = const Value.absent(),
    this.platesKg = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.currentRoutineId = const Value.absent(),
    this.advancedMode = const Value.absent(),
    this.barKg = const Value.absent(),
    this.platesKg = const Value.absent(),
  });
  static Insertable<AppSetting> custom({
    Expression<int>? id,
    Expression<int>? currentRoutineId,
    Expression<bool>? advancedMode,
    Expression<double>? barKg,
    Expression<String>? platesKg,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (currentRoutineId != null) 'current_routine_id': currentRoutineId,
      if (advancedMode != null) 'advanced_mode': advancedMode,
      if (barKg != null) 'bar_kg': barKg,
      if (platesKg != null) 'plates_kg': platesKg,
    });
  }

  AppSettingsCompanion copyWith({
    Value<int>? id,
    Value<int?>? currentRoutineId,
    Value<bool>? advancedMode,
    Value<double>? barKg,
    Value<String>? platesKg,
  }) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      currentRoutineId: currentRoutineId ?? this.currentRoutineId,
      advancedMode: advancedMode ?? this.advancedMode,
      barKg: barKg ?? this.barKg,
      platesKg: platesKg ?? this.platesKg,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (currentRoutineId.present) {
      map['current_routine_id'] = Variable<int>(currentRoutineId.value);
    }
    if (advancedMode.present) {
      map['advanced_mode'] = Variable<bool>(advancedMode.value);
    }
    if (barKg.present) {
      map['bar_kg'] = Variable<double>(barKg.value);
    }
    if (platesKg.present) {
      map['plates_kg'] = Variable<String>(platesKg.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('currentRoutineId: $currentRoutineId, ')
          ..write('advancedMode: $advancedMode, ')
          ..write('barKg: $barKg, ')
          ..write('platesKg: $platesKg')
          ..write(')'))
        .toString();
  }
}

class $BodyWeightsTable extends BodyWeights
    with TableInfo<$BodyWeightsTable, BodyWeight> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BodyWeightsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  @override
  List<GeneratedColumn> get $columns => [day, weightKg, source];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'body_weights';
  @override
  VerificationContext validateIntegrity(
    Insertable<BodyWeight> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day};
  @override
  BodyWeight map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BodyWeight(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $BodyWeightsTable createAlias(String alias) {
    return $BodyWeightsTable(attachedDatabase, alias);
  }
}

class BodyWeight extends DataClass implements Insertable<BodyWeight> {
  /// ISO date, `YYYY-MM-DD`.
  final String day;
  final double weightKg;

  /// `manual` (typed in the app) or `health` (read from Health Connect).
  /// A manual entry is never replaced by an imported one.
  final String source;
  const BodyWeight({
    required this.day,
    required this.weightKg,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['weight_kg'] = Variable<double>(weightKg);
    map['source'] = Variable<String>(source);
    return map;
  }

  BodyWeightsCompanion toCompanion(bool nullToAbsent) {
    return BodyWeightsCompanion(
      day: Value(day),
      weightKg: Value(weightKg),
      source: Value(source),
    );
  }

  factory BodyWeight.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BodyWeight(
      day: serializer.fromJson<String>(json['day']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'weightKg': serializer.toJson<double>(weightKg),
      'source': serializer.toJson<String>(source),
    };
  }

  BodyWeight copyWith({String? day, double? weightKg, String? source}) =>
      BodyWeight(
        day: day ?? this.day,
        weightKg: weightKg ?? this.weightKg,
        source: source ?? this.source,
      );
  BodyWeight copyWithCompanion(BodyWeightsCompanion data) {
    return BodyWeight(
      day: data.day.present ? data.day.value : this.day,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BodyWeight(')
          ..write('day: $day, ')
          ..write('weightKg: $weightKg, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, weightKg, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BodyWeight &&
          other.day == this.day &&
          other.weightKg == this.weightKg &&
          other.source == this.source);
}

class BodyWeightsCompanion extends UpdateCompanion<BodyWeight> {
  final Value<String> day;
  final Value<double> weightKg;
  final Value<String> source;
  final Value<int> rowid;
  const BodyWeightsCompanion({
    this.day = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BodyWeightsCompanion.insert({
    required String day,
    required double weightKg,
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       weightKg = Value(weightKg);
  static Insertable<BodyWeight> custom({
    Expression<String>? day,
    Expression<double>? weightKg,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (weightKg != null) 'weight_kg': weightKg,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BodyWeightsCompanion copyWith({
    Value<String>? day,
    Value<double>? weightKg,
    Value<String>? source,
    Value<int>? rowid,
  }) {
    return BodyWeightsCompanion(
      day: day ?? this.day,
      weightKg: weightKg ?? this.weightKg,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BodyWeightsCompanion(')
          ..write('day: $day, ')
          ..write('weightKg: $weightKg, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutsTable extends Workouts with TableInfo<$WorkoutsTable, Workout> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<int> routineId = GeneratedColumn<int>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES routines (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _setRestSecondsMeta = const VerificationMeta(
    'setRestSeconds',
  );
  @override
  late final GeneratedColumn<int> setRestSeconds = GeneratedColumn<int>(
    'set_rest_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exerciseRestSecondsMeta =
      const VerificationMeta('exerciseRestSeconds');
  @override
  late final GeneratedColumn<int> exerciseRestSeconds = GeneratedColumn<int>(
    'exercise_rest_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    routineId,
    name,
    position,
    setRestSeconds,
    exerciseRestSeconds,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workouts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Workout> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('set_rest_seconds')) {
      context.handle(
        _setRestSecondsMeta,
        setRestSeconds.isAcceptableOrUnknown(
          data['set_rest_seconds']!,
          _setRestSecondsMeta,
        ),
      );
    }
    if (data.containsKey('exercise_rest_seconds')) {
      context.handle(
        _exerciseRestSecondsMeta,
        exerciseRestSeconds.isAcceptableOrUnknown(
          data['exercise_rest_seconds']!,
          _exerciseRestSecondsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Workout map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Workout(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}routine_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      setRestSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}set_rest_seconds'],
      ),
      exerciseRestSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exercise_rest_seconds'],
      ),
    );
  }

  @override
  $WorkoutsTable createAlias(String alias) {
    return $WorkoutsTable(attachedDatabase, alias);
  }
}

class Workout extends DataClass implements Insertable<Workout> {
  final int id;
  final int routineId;
  final String name;
  final int position;

  /// Override the routine rests for this workout. Null uses the routine.
  final int? setRestSeconds;
  final int? exerciseRestSeconds;
  const Workout({
    required this.id,
    required this.routineId,
    required this.name,
    required this.position,
    this.setRestSeconds,
    this.exerciseRestSeconds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['routine_id'] = Variable<int>(routineId);
    map['name'] = Variable<String>(name);
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || setRestSeconds != null) {
      map['set_rest_seconds'] = Variable<int>(setRestSeconds);
    }
    if (!nullToAbsent || exerciseRestSeconds != null) {
      map['exercise_rest_seconds'] = Variable<int>(exerciseRestSeconds);
    }
    return map;
  }

  WorkoutsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutsCompanion(
      id: Value(id),
      routineId: Value(routineId),
      name: Value(name),
      position: Value(position),
      setRestSeconds: setRestSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(setRestSeconds),
      exerciseRestSeconds: exerciseRestSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(exerciseRestSeconds),
    );
  }

  factory Workout.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Workout(
      id: serializer.fromJson<int>(json['id']),
      routineId: serializer.fromJson<int>(json['routineId']),
      name: serializer.fromJson<String>(json['name']),
      position: serializer.fromJson<int>(json['position']),
      setRestSeconds: serializer.fromJson<int?>(json['setRestSeconds']),
      exerciseRestSeconds: serializer.fromJson<int?>(
        json['exerciseRestSeconds'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'routineId': serializer.toJson<int>(routineId),
      'name': serializer.toJson<String>(name),
      'position': serializer.toJson<int>(position),
      'setRestSeconds': serializer.toJson<int?>(setRestSeconds),
      'exerciseRestSeconds': serializer.toJson<int?>(exerciseRestSeconds),
    };
  }

  Workout copyWith({
    int? id,
    int? routineId,
    String? name,
    int? position,
    Value<int?> setRestSeconds = const Value.absent(),
    Value<int?> exerciseRestSeconds = const Value.absent(),
  }) => Workout(
    id: id ?? this.id,
    routineId: routineId ?? this.routineId,
    name: name ?? this.name,
    position: position ?? this.position,
    setRestSeconds: setRestSeconds.present
        ? setRestSeconds.value
        : this.setRestSeconds,
    exerciseRestSeconds: exerciseRestSeconds.present
        ? exerciseRestSeconds.value
        : this.exerciseRestSeconds,
  );
  Workout copyWithCompanion(WorkoutsCompanion data) {
    return Workout(
      id: data.id.present ? data.id.value : this.id,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      name: data.name.present ? data.name.value : this.name,
      position: data.position.present ? data.position.value : this.position,
      setRestSeconds: data.setRestSeconds.present
          ? data.setRestSeconds.value
          : this.setRestSeconds,
      exerciseRestSeconds: data.exerciseRestSeconds.present
          ? data.exerciseRestSeconds.value
          : this.exerciseRestSeconds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Workout(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('setRestSeconds: $setRestSeconds, ')
          ..write('exerciseRestSeconds: $exerciseRestSeconds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    routineId,
    name,
    position,
    setRestSeconds,
    exerciseRestSeconds,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Workout &&
          other.id == this.id &&
          other.routineId == this.routineId &&
          other.name == this.name &&
          other.position == this.position &&
          other.setRestSeconds == this.setRestSeconds &&
          other.exerciseRestSeconds == this.exerciseRestSeconds);
}

class WorkoutsCompanion extends UpdateCompanion<Workout> {
  final Value<int> id;
  final Value<int> routineId;
  final Value<String> name;
  final Value<int> position;
  final Value<int?> setRestSeconds;
  final Value<int?> exerciseRestSeconds;
  const WorkoutsCompanion({
    this.id = const Value.absent(),
    this.routineId = const Value.absent(),
    this.name = const Value.absent(),
    this.position = const Value.absent(),
    this.setRestSeconds = const Value.absent(),
    this.exerciseRestSeconds = const Value.absent(),
  });
  WorkoutsCompanion.insert({
    this.id = const Value.absent(),
    required int routineId,
    required String name,
    required int position,
    this.setRestSeconds = const Value.absent(),
    this.exerciseRestSeconds = const Value.absent(),
  }) : routineId = Value(routineId),
       name = Value(name),
       position = Value(position);
  static Insertable<Workout> custom({
    Expression<int>? id,
    Expression<int>? routineId,
    Expression<String>? name,
    Expression<int>? position,
    Expression<int>? setRestSeconds,
    Expression<int>? exerciseRestSeconds,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routineId != null) 'routine_id': routineId,
      if (name != null) 'name': name,
      if (position != null) 'position': position,
      if (setRestSeconds != null) 'set_rest_seconds': setRestSeconds,
      if (exerciseRestSeconds != null)
        'exercise_rest_seconds': exerciseRestSeconds,
    });
  }

  WorkoutsCompanion copyWith({
    Value<int>? id,
    Value<int>? routineId,
    Value<String>? name,
    Value<int>? position,
    Value<int?>? setRestSeconds,
    Value<int?>? exerciseRestSeconds,
  }) {
    return WorkoutsCompanion(
      id: id ?? this.id,
      routineId: routineId ?? this.routineId,
      name: name ?? this.name,
      position: position ?? this.position,
      setRestSeconds: setRestSeconds ?? this.setRestSeconds,
      exerciseRestSeconds: exerciseRestSeconds ?? this.exerciseRestSeconds,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<int>(routineId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (setRestSeconds.present) {
      map['set_rest_seconds'] = Variable<int>(setRestSeconds.value);
    }
    if (exerciseRestSeconds.present) {
      map['exercise_rest_seconds'] = Variable<int>(exerciseRestSeconds.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutsCompanion(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('setRestSeconds: $setRestSeconds, ')
          ..write('exerciseRestSeconds: $exerciseRestSeconds')
          ..write(')'))
        .toString();
  }
}

class $WorkoutExercisesTable extends WorkoutExercises
    with TableInfo<$WorkoutExercisesTable, WorkoutExercise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _workoutIdMeta = const VerificationMeta(
    'workoutId',
  );
  @override
  late final GeneratedColumn<int> workoutId = GeneratedColumn<int>(
    'workout_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workouts (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _groupRestSecondsMeta = const VerificationMeta(
    'groupRestSeconds',
  );
  @override
  late final GeneratedColumn<int> groupRestSeconds = GeneratedColumn<int>(
    'group_rest_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _setsMeta = const VerificationMeta('sets');
  @override
  late final GeneratedColumn<int> sets = GeneratedColumn<int>(
    'sets',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repsMaxMeta = const VerificationMeta(
    'repsMax',
  );
  @override
  late final GeneratedColumn<int> repsMax = GeneratedColumn<int>(
    'reps_max',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Exercise, String> exercise =
      GeneratedColumn<String>(
        'exercise',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Exercise>($WorkoutExercisesTable.$converterexercise);
  static const VerificationMeta _targetWeightKgMeta = const VerificationMeta(
    'targetWeightKg',
  );
  @override
  late final GeneratedColumn<double> targetWeightKg = GeneratedColumn<double>(
    'target_weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetMinutesMeta = const VerificationMeta(
    'targetMinutes',
  );
  @override
  late final GeneratedColumn<int> targetMinutes = GeneratedColumn<int>(
    'target_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetSpeedKmhMeta = const VerificationMeta(
    'targetSpeedKmh',
  );
  @override
  late final GeneratedColumn<double> targetSpeedKmh = GeneratedColumn<double>(
    'target_speed_kmh',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restSecondsMeta = const VerificationMeta(
    'restSeconds',
  );
  @override
  late final GeneratedColumn<int> restSeconds = GeneratedColumn<int>(
    'rest_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _incrementAmountMeta = const VerificationMeta(
    'incrementAmount',
  );
  @override
  late final GeneratedColumn<double> incrementAmount = GeneratedColumn<double>(
    'increment_amount',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _incrementUnitMeta = const VerificationMeta(
    'incrementUnit',
  );
  @override
  late final GeneratedColumn<String> incrementUnit = GeneratedColumn<String>(
    'increment_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _volumeStepMeta = const VerificationMeta(
    'volumeStep',
  );
  @override
  late final GeneratedColumn<int> volumeStep = GeneratedColumn<int>(
    'volume_step',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timedMeta = const VerificationMeta('timed');
  @override
  late final GeneratedColumn<bool> timed = GeneratedColumn<bool>(
    'timed',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("timed" IN (0, 1))',
    ),
  );
  static const VerificationMeta _equipmentIdMeta = const VerificationMeta(
    'equipmentId',
  );
  @override
  late final GeneratedColumn<int> equipmentId = GeneratedColumn<int>(
    'equipment_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    workoutId,
    position,
    groupId,
    groupRestSeconds,
    sets,
    reps,
    repsMax,
    exercise,
    targetWeightKg,
    targetMinutes,
    targetSpeedKmh,
    restSeconds,
    incrementAmount,
    incrementUnit,
    volumeStep,
    note,
    timed,
    equipmentId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutExercise> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('workout_id')) {
      context.handle(
        _workoutIdMeta,
        workoutId.isAcceptableOrUnknown(data['workout_id']!, _workoutIdMeta),
      );
    } else if (isInserting) {
      context.missing(_workoutIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    }
    if (data.containsKey('group_rest_seconds')) {
      context.handle(
        _groupRestSecondsMeta,
        groupRestSeconds.isAcceptableOrUnknown(
          data['group_rest_seconds']!,
          _groupRestSecondsMeta,
        ),
      );
    }
    if (data.containsKey('sets')) {
      context.handle(
        _setsMeta,
        sets.isAcceptableOrUnknown(data['sets']!, _setsMeta),
      );
    } else if (isInserting) {
      context.missing(_setsMeta);
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    } else if (isInserting) {
      context.missing(_repsMeta);
    }
    if (data.containsKey('reps_max')) {
      context.handle(
        _repsMaxMeta,
        repsMax.isAcceptableOrUnknown(data['reps_max']!, _repsMaxMeta),
      );
    }
    if (data.containsKey('target_weight_kg')) {
      context.handle(
        _targetWeightKgMeta,
        targetWeightKg.isAcceptableOrUnknown(
          data['target_weight_kg']!,
          _targetWeightKgMeta,
        ),
      );
    }
    if (data.containsKey('target_minutes')) {
      context.handle(
        _targetMinutesMeta,
        targetMinutes.isAcceptableOrUnknown(
          data['target_minutes']!,
          _targetMinutesMeta,
        ),
      );
    }
    if (data.containsKey('target_speed_kmh')) {
      context.handle(
        _targetSpeedKmhMeta,
        targetSpeedKmh.isAcceptableOrUnknown(
          data['target_speed_kmh']!,
          _targetSpeedKmhMeta,
        ),
      );
    }
    if (data.containsKey('rest_seconds')) {
      context.handle(
        _restSecondsMeta,
        restSeconds.isAcceptableOrUnknown(
          data['rest_seconds']!,
          _restSecondsMeta,
        ),
      );
    }
    if (data.containsKey('increment_amount')) {
      context.handle(
        _incrementAmountMeta,
        incrementAmount.isAcceptableOrUnknown(
          data['increment_amount']!,
          _incrementAmountMeta,
        ),
      );
    }
    if (data.containsKey('increment_unit')) {
      context.handle(
        _incrementUnitMeta,
        incrementUnit.isAcceptableOrUnknown(
          data['increment_unit']!,
          _incrementUnitMeta,
        ),
      );
    }
    if (data.containsKey('volume_step')) {
      context.handle(
        _volumeStepMeta,
        volumeStep.isAcceptableOrUnknown(data['volume_step']!, _volumeStepMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('timed')) {
      context.handle(
        _timedMeta,
        timed.isAcceptableOrUnknown(data['timed']!, _timedMeta),
      );
    }
    if (data.containsKey('equipment_id')) {
      context.handle(
        _equipmentIdMeta,
        equipmentId.isAcceptableOrUnknown(
          data['equipment_id']!,
          _equipmentIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {workoutId, exercise},
  ];
  @override
  WorkoutExercise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutExercise(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      workoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}workout_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_id'],
      ),
      groupRestSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_rest_seconds'],
      ),
      sets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sets'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      )!,
      repsMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps_max'],
      ),
      exercise: $WorkoutExercisesTable.$converterexercise.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}exercise'],
        )!,
      ),
      targetWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_weight_kg'],
      ),
      targetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_minutes'],
      ),
      targetSpeedKmh: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_speed_kmh'],
      ),
      restSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_seconds'],
      ),
      incrementAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}increment_amount'],
      ),
      incrementUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}increment_unit'],
      ),
      volumeStep: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}volume_step'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      timed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}timed'],
      ),
      equipmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}equipment_id'],
      ),
    );
  }

  @override
  $WorkoutExercisesTable createAlias(String alias) {
    return $WorkoutExercisesTable(attachedDatabase, alias);
  }

  static TypeConverter<Exercise, String> $converterexercise =
      const ExerciseConverter();
}

class WorkoutExercise extends DataClass implements Insertable<WorkoutExercise> {
  final int id;
  final int workoutId;
  final int position;

  /// Exercises of one workout with the same group are done in rounds, with
  /// no rest between them: two make a superset, three or more a circuit.
  /// Members are next to each other. Null is no group.
  final int? groupId;

  /// Rest after each round of the group. Same on every member. Null uses
  /// the rest between exercises.
  final int? groupRestSeconds;
  final int sets;
  final int reps;

  /// Top of a rep range. Null, or equal to [reps], is a fixed rep count.
  final int? repsMax;
  final Exercise exercise;
  final double? targetWeightKg;

  /// Jogging length in seconds.
  ///
  /// Databases created before schema 7 stored whole minutes. That upgrade
  /// multiplies the stored value by 60.
  final int? targetMinutes;
  final double? targetSpeedKmh;

  /// Overrides the routine rest. Null uses the routine default.
  final int? restSeconds;

  /// Overrides the routine increment. Null uses the routine default.
  final double? incrementAmount;
  final String? incrementUnit;

  /// Overrides the routine volume step. Null uses the routine default.
  final int? volumeStep;

  /// Fixed note shown every session, such as "Rack on hole 12".
  final String? note;

  /// Sets by time (reps are seconds) or by reps. Null follows the exercise
  /// (`Exercise.timed`, such as the plank).
  final bool? timed;

  /// The user's equipment item this exercise is done with by default.
  /// Progression reads the history of that item.
  final int? equipmentId;
  const WorkoutExercise({
    required this.id,
    required this.workoutId,
    required this.position,
    this.groupId,
    this.groupRestSeconds,
    required this.sets,
    required this.reps,
    this.repsMax,
    required this.exercise,
    this.targetWeightKg,
    this.targetMinutes,
    this.targetSpeedKmh,
    this.restSeconds,
    this.incrementAmount,
    this.incrementUnit,
    this.volumeStep,
    this.note,
    this.timed,
    this.equipmentId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['workout_id'] = Variable<int>(workoutId);
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || groupId != null) {
      map['group_id'] = Variable<int>(groupId);
    }
    if (!nullToAbsent || groupRestSeconds != null) {
      map['group_rest_seconds'] = Variable<int>(groupRestSeconds);
    }
    map['sets'] = Variable<int>(sets);
    map['reps'] = Variable<int>(reps);
    if (!nullToAbsent || repsMax != null) {
      map['reps_max'] = Variable<int>(repsMax);
    }
    {
      map['exercise'] = Variable<String>(
        $WorkoutExercisesTable.$converterexercise.toSql(exercise),
      );
    }
    if (!nullToAbsent || targetWeightKg != null) {
      map['target_weight_kg'] = Variable<double>(targetWeightKg);
    }
    if (!nullToAbsent || targetMinutes != null) {
      map['target_minutes'] = Variable<int>(targetMinutes);
    }
    if (!nullToAbsent || targetSpeedKmh != null) {
      map['target_speed_kmh'] = Variable<double>(targetSpeedKmh);
    }
    if (!nullToAbsent || restSeconds != null) {
      map['rest_seconds'] = Variable<int>(restSeconds);
    }
    if (!nullToAbsent || incrementAmount != null) {
      map['increment_amount'] = Variable<double>(incrementAmount);
    }
    if (!nullToAbsent || incrementUnit != null) {
      map['increment_unit'] = Variable<String>(incrementUnit);
    }
    if (!nullToAbsent || volumeStep != null) {
      map['volume_step'] = Variable<int>(volumeStep);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || timed != null) {
      map['timed'] = Variable<bool>(timed);
    }
    if (!nullToAbsent || equipmentId != null) {
      map['equipment_id'] = Variable<int>(equipmentId);
    }
    return map;
  }

  WorkoutExercisesCompanion toCompanion(bool nullToAbsent) {
    return WorkoutExercisesCompanion(
      id: Value(id),
      workoutId: Value(workoutId),
      position: Value(position),
      groupId: groupId == null && nullToAbsent
          ? const Value.absent()
          : Value(groupId),
      groupRestSeconds: groupRestSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(groupRestSeconds),
      sets: Value(sets),
      reps: Value(reps),
      repsMax: repsMax == null && nullToAbsent
          ? const Value.absent()
          : Value(repsMax),
      exercise: Value(exercise),
      targetWeightKg: targetWeightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(targetWeightKg),
      targetMinutes: targetMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(targetMinutes),
      targetSpeedKmh: targetSpeedKmh == null && nullToAbsent
          ? const Value.absent()
          : Value(targetSpeedKmh),
      restSeconds: restSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(restSeconds),
      incrementAmount: incrementAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(incrementAmount),
      incrementUnit: incrementUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(incrementUnit),
      volumeStep: volumeStep == null && nullToAbsent
          ? const Value.absent()
          : Value(volumeStep),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      timed: timed == null && nullToAbsent
          ? const Value.absent()
          : Value(timed),
      equipmentId: equipmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(equipmentId),
    );
  }

  factory WorkoutExercise.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutExercise(
      id: serializer.fromJson<int>(json['id']),
      workoutId: serializer.fromJson<int>(json['workoutId']),
      position: serializer.fromJson<int>(json['position']),
      groupId: serializer.fromJson<int?>(json['groupId']),
      groupRestSeconds: serializer.fromJson<int?>(json['groupRestSeconds']),
      sets: serializer.fromJson<int>(json['sets']),
      reps: serializer.fromJson<int>(json['reps']),
      repsMax: serializer.fromJson<int?>(json['repsMax']),
      exercise: serializer.fromJson<Exercise>(json['exercise']),
      targetWeightKg: serializer.fromJson<double?>(json['targetWeightKg']),
      targetMinutes: serializer.fromJson<int?>(json['targetMinutes']),
      targetSpeedKmh: serializer.fromJson<double?>(json['targetSpeedKmh']),
      restSeconds: serializer.fromJson<int?>(json['restSeconds']),
      incrementAmount: serializer.fromJson<double?>(json['incrementAmount']),
      incrementUnit: serializer.fromJson<String?>(json['incrementUnit']),
      volumeStep: serializer.fromJson<int?>(json['volumeStep']),
      note: serializer.fromJson<String?>(json['note']),
      timed: serializer.fromJson<bool?>(json['timed']),
      equipmentId: serializer.fromJson<int?>(json['equipmentId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'workoutId': serializer.toJson<int>(workoutId),
      'position': serializer.toJson<int>(position),
      'groupId': serializer.toJson<int?>(groupId),
      'groupRestSeconds': serializer.toJson<int?>(groupRestSeconds),
      'sets': serializer.toJson<int>(sets),
      'reps': serializer.toJson<int>(reps),
      'repsMax': serializer.toJson<int?>(repsMax),
      'exercise': serializer.toJson<Exercise>(exercise),
      'targetWeightKg': serializer.toJson<double?>(targetWeightKg),
      'targetMinutes': serializer.toJson<int?>(targetMinutes),
      'targetSpeedKmh': serializer.toJson<double?>(targetSpeedKmh),
      'restSeconds': serializer.toJson<int?>(restSeconds),
      'incrementAmount': serializer.toJson<double?>(incrementAmount),
      'incrementUnit': serializer.toJson<String?>(incrementUnit),
      'volumeStep': serializer.toJson<int?>(volumeStep),
      'note': serializer.toJson<String?>(note),
      'timed': serializer.toJson<bool?>(timed),
      'equipmentId': serializer.toJson<int?>(equipmentId),
    };
  }

  WorkoutExercise copyWith({
    int? id,
    int? workoutId,
    int? position,
    Value<int?> groupId = const Value.absent(),
    Value<int?> groupRestSeconds = const Value.absent(),
    int? sets,
    int? reps,
    Value<int?> repsMax = const Value.absent(),
    Exercise? exercise,
    Value<double?> targetWeightKg = const Value.absent(),
    Value<int?> targetMinutes = const Value.absent(),
    Value<double?> targetSpeedKmh = const Value.absent(),
    Value<int?> restSeconds = const Value.absent(),
    Value<double?> incrementAmount = const Value.absent(),
    Value<String?> incrementUnit = const Value.absent(),
    Value<int?> volumeStep = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<bool?> timed = const Value.absent(),
    Value<int?> equipmentId = const Value.absent(),
  }) => WorkoutExercise(
    id: id ?? this.id,
    workoutId: workoutId ?? this.workoutId,
    position: position ?? this.position,
    groupId: groupId.present ? groupId.value : this.groupId,
    groupRestSeconds: groupRestSeconds.present
        ? groupRestSeconds.value
        : this.groupRestSeconds,
    sets: sets ?? this.sets,
    reps: reps ?? this.reps,
    repsMax: repsMax.present ? repsMax.value : this.repsMax,
    exercise: exercise ?? this.exercise,
    targetWeightKg: targetWeightKg.present
        ? targetWeightKg.value
        : this.targetWeightKg,
    targetMinutes: targetMinutes.present
        ? targetMinutes.value
        : this.targetMinutes,
    targetSpeedKmh: targetSpeedKmh.present
        ? targetSpeedKmh.value
        : this.targetSpeedKmh,
    restSeconds: restSeconds.present ? restSeconds.value : this.restSeconds,
    incrementAmount: incrementAmount.present
        ? incrementAmount.value
        : this.incrementAmount,
    incrementUnit: incrementUnit.present
        ? incrementUnit.value
        : this.incrementUnit,
    volumeStep: volumeStep.present ? volumeStep.value : this.volumeStep,
    note: note.present ? note.value : this.note,
    timed: timed.present ? timed.value : this.timed,
    equipmentId: equipmentId.present ? equipmentId.value : this.equipmentId,
  );
  WorkoutExercise copyWithCompanion(WorkoutExercisesCompanion data) {
    return WorkoutExercise(
      id: data.id.present ? data.id.value : this.id,
      workoutId: data.workoutId.present ? data.workoutId.value : this.workoutId,
      position: data.position.present ? data.position.value : this.position,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      groupRestSeconds: data.groupRestSeconds.present
          ? data.groupRestSeconds.value
          : this.groupRestSeconds,
      sets: data.sets.present ? data.sets.value : this.sets,
      reps: data.reps.present ? data.reps.value : this.reps,
      repsMax: data.repsMax.present ? data.repsMax.value : this.repsMax,
      exercise: data.exercise.present ? data.exercise.value : this.exercise,
      targetWeightKg: data.targetWeightKg.present
          ? data.targetWeightKg.value
          : this.targetWeightKg,
      targetMinutes: data.targetMinutes.present
          ? data.targetMinutes.value
          : this.targetMinutes,
      targetSpeedKmh: data.targetSpeedKmh.present
          ? data.targetSpeedKmh.value
          : this.targetSpeedKmh,
      restSeconds: data.restSeconds.present
          ? data.restSeconds.value
          : this.restSeconds,
      incrementAmount: data.incrementAmount.present
          ? data.incrementAmount.value
          : this.incrementAmount,
      incrementUnit: data.incrementUnit.present
          ? data.incrementUnit.value
          : this.incrementUnit,
      volumeStep: data.volumeStep.present
          ? data.volumeStep.value
          : this.volumeStep,
      note: data.note.present ? data.note.value : this.note,
      timed: data.timed.present ? data.timed.value : this.timed,
      equipmentId: data.equipmentId.present
          ? data.equipmentId.value
          : this.equipmentId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutExercise(')
          ..write('id: $id, ')
          ..write('workoutId: $workoutId, ')
          ..write('position: $position, ')
          ..write('groupId: $groupId, ')
          ..write('groupRestSeconds: $groupRestSeconds, ')
          ..write('sets: $sets, ')
          ..write('reps: $reps, ')
          ..write('repsMax: $repsMax, ')
          ..write('exercise: $exercise, ')
          ..write('targetWeightKg: $targetWeightKg, ')
          ..write('targetMinutes: $targetMinutes, ')
          ..write('targetSpeedKmh: $targetSpeedKmh, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('incrementAmount: $incrementAmount, ')
          ..write('incrementUnit: $incrementUnit, ')
          ..write('volumeStep: $volumeStep, ')
          ..write('note: $note, ')
          ..write('timed: $timed, ')
          ..write('equipmentId: $equipmentId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    workoutId,
    position,
    groupId,
    groupRestSeconds,
    sets,
    reps,
    repsMax,
    exercise,
    targetWeightKg,
    targetMinutes,
    targetSpeedKmh,
    restSeconds,
    incrementAmount,
    incrementUnit,
    volumeStep,
    note,
    timed,
    equipmentId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutExercise &&
          other.id == this.id &&
          other.workoutId == this.workoutId &&
          other.position == this.position &&
          other.groupId == this.groupId &&
          other.groupRestSeconds == this.groupRestSeconds &&
          other.sets == this.sets &&
          other.reps == this.reps &&
          other.repsMax == this.repsMax &&
          other.exercise == this.exercise &&
          other.targetWeightKg == this.targetWeightKg &&
          other.targetMinutes == this.targetMinutes &&
          other.targetSpeedKmh == this.targetSpeedKmh &&
          other.restSeconds == this.restSeconds &&
          other.incrementAmount == this.incrementAmount &&
          other.incrementUnit == this.incrementUnit &&
          other.volumeStep == this.volumeStep &&
          other.note == this.note &&
          other.timed == this.timed &&
          other.equipmentId == this.equipmentId);
}

class WorkoutExercisesCompanion extends UpdateCompanion<WorkoutExercise> {
  final Value<int> id;
  final Value<int> workoutId;
  final Value<int> position;
  final Value<int?> groupId;
  final Value<int?> groupRestSeconds;
  final Value<int> sets;
  final Value<int> reps;
  final Value<int?> repsMax;
  final Value<Exercise> exercise;
  final Value<double?> targetWeightKg;
  final Value<int?> targetMinutes;
  final Value<double?> targetSpeedKmh;
  final Value<int?> restSeconds;
  final Value<double?> incrementAmount;
  final Value<String?> incrementUnit;
  final Value<int?> volumeStep;
  final Value<String?> note;
  final Value<bool?> timed;
  final Value<int?> equipmentId;
  const WorkoutExercisesCompanion({
    this.id = const Value.absent(),
    this.workoutId = const Value.absent(),
    this.position = const Value.absent(),
    this.groupId = const Value.absent(),
    this.groupRestSeconds = const Value.absent(),
    this.sets = const Value.absent(),
    this.reps = const Value.absent(),
    this.repsMax = const Value.absent(),
    this.exercise = const Value.absent(),
    this.targetWeightKg = const Value.absent(),
    this.targetMinutes = const Value.absent(),
    this.targetSpeedKmh = const Value.absent(),
    this.restSeconds = const Value.absent(),
    this.incrementAmount = const Value.absent(),
    this.incrementUnit = const Value.absent(),
    this.volumeStep = const Value.absent(),
    this.note = const Value.absent(),
    this.timed = const Value.absent(),
    this.equipmentId = const Value.absent(),
  });
  WorkoutExercisesCompanion.insert({
    this.id = const Value.absent(),
    required int workoutId,
    required int position,
    this.groupId = const Value.absent(),
    this.groupRestSeconds = const Value.absent(),
    required int sets,
    required int reps,
    this.repsMax = const Value.absent(),
    required Exercise exercise,
    this.targetWeightKg = const Value.absent(),
    this.targetMinutes = const Value.absent(),
    this.targetSpeedKmh = const Value.absent(),
    this.restSeconds = const Value.absent(),
    this.incrementAmount = const Value.absent(),
    this.incrementUnit = const Value.absent(),
    this.volumeStep = const Value.absent(),
    this.note = const Value.absent(),
    this.timed = const Value.absent(),
    this.equipmentId = const Value.absent(),
  }) : workoutId = Value(workoutId),
       position = Value(position),
       sets = Value(sets),
       reps = Value(reps),
       exercise = Value(exercise);
  static Insertable<WorkoutExercise> custom({
    Expression<int>? id,
    Expression<int>? workoutId,
    Expression<int>? position,
    Expression<int>? groupId,
    Expression<int>? groupRestSeconds,
    Expression<int>? sets,
    Expression<int>? reps,
    Expression<int>? repsMax,
    Expression<String>? exercise,
    Expression<double>? targetWeightKg,
    Expression<int>? targetMinutes,
    Expression<double>? targetSpeedKmh,
    Expression<int>? restSeconds,
    Expression<double>? incrementAmount,
    Expression<String>? incrementUnit,
    Expression<int>? volumeStep,
    Expression<String>? note,
    Expression<bool>? timed,
    Expression<int>? equipmentId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (workoutId != null) 'workout_id': workoutId,
      if (position != null) 'position': position,
      if (groupId != null) 'group_id': groupId,
      if (groupRestSeconds != null) 'group_rest_seconds': groupRestSeconds,
      if (sets != null) 'sets': sets,
      if (reps != null) 'reps': reps,
      if (repsMax != null) 'reps_max': repsMax,
      if (exercise != null) 'exercise': exercise,
      if (targetWeightKg != null) 'target_weight_kg': targetWeightKg,
      if (targetMinutes != null) 'target_minutes': targetMinutes,
      if (targetSpeedKmh != null) 'target_speed_kmh': targetSpeedKmh,
      if (restSeconds != null) 'rest_seconds': restSeconds,
      if (incrementAmount != null) 'increment_amount': incrementAmount,
      if (incrementUnit != null) 'increment_unit': incrementUnit,
      if (volumeStep != null) 'volume_step': volumeStep,
      if (note != null) 'note': note,
      if (timed != null) 'timed': timed,
      if (equipmentId != null) 'equipment_id': equipmentId,
    });
  }

  WorkoutExercisesCompanion copyWith({
    Value<int>? id,
    Value<int>? workoutId,
    Value<int>? position,
    Value<int?>? groupId,
    Value<int?>? groupRestSeconds,
    Value<int>? sets,
    Value<int>? reps,
    Value<int?>? repsMax,
    Value<Exercise>? exercise,
    Value<double?>? targetWeightKg,
    Value<int?>? targetMinutes,
    Value<double?>? targetSpeedKmh,
    Value<int?>? restSeconds,
    Value<double?>? incrementAmount,
    Value<String?>? incrementUnit,
    Value<int?>? volumeStep,
    Value<String?>? note,
    Value<bool?>? timed,
    Value<int?>? equipmentId,
  }) {
    return WorkoutExercisesCompanion(
      id: id ?? this.id,
      workoutId: workoutId ?? this.workoutId,
      position: position ?? this.position,
      groupId: groupId ?? this.groupId,
      groupRestSeconds: groupRestSeconds ?? this.groupRestSeconds,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      repsMax: repsMax ?? this.repsMax,
      exercise: exercise ?? this.exercise,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      targetMinutes: targetMinutes ?? this.targetMinutes,
      targetSpeedKmh: targetSpeedKmh ?? this.targetSpeedKmh,
      restSeconds: restSeconds ?? this.restSeconds,
      incrementAmount: incrementAmount ?? this.incrementAmount,
      incrementUnit: incrementUnit ?? this.incrementUnit,
      volumeStep: volumeStep ?? this.volumeStep,
      note: note ?? this.note,
      timed: timed ?? this.timed,
      equipmentId: equipmentId ?? this.equipmentId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (workoutId.present) {
      map['workout_id'] = Variable<int>(workoutId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (groupRestSeconds.present) {
      map['group_rest_seconds'] = Variable<int>(groupRestSeconds.value);
    }
    if (sets.present) {
      map['sets'] = Variable<int>(sets.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (repsMax.present) {
      map['reps_max'] = Variable<int>(repsMax.value);
    }
    if (exercise.present) {
      map['exercise'] = Variable<String>(
        $WorkoutExercisesTable.$converterexercise.toSql(exercise.value),
      );
    }
    if (targetWeightKg.present) {
      map['target_weight_kg'] = Variable<double>(targetWeightKg.value);
    }
    if (targetMinutes.present) {
      map['target_minutes'] = Variable<int>(targetMinutes.value);
    }
    if (targetSpeedKmh.present) {
      map['target_speed_kmh'] = Variable<double>(targetSpeedKmh.value);
    }
    if (restSeconds.present) {
      map['rest_seconds'] = Variable<int>(restSeconds.value);
    }
    if (incrementAmount.present) {
      map['increment_amount'] = Variable<double>(incrementAmount.value);
    }
    if (incrementUnit.present) {
      map['increment_unit'] = Variable<String>(incrementUnit.value);
    }
    if (volumeStep.present) {
      map['volume_step'] = Variable<int>(volumeStep.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (timed.present) {
      map['timed'] = Variable<bool>(timed.value);
    }
    if (equipmentId.present) {
      map['equipment_id'] = Variable<int>(equipmentId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutExercisesCompanion(')
          ..write('id: $id, ')
          ..write('workoutId: $workoutId, ')
          ..write('position: $position, ')
          ..write('groupId: $groupId, ')
          ..write('groupRestSeconds: $groupRestSeconds, ')
          ..write('sets: $sets, ')
          ..write('reps: $reps, ')
          ..write('repsMax: $repsMax, ')
          ..write('exercise: $exercise, ')
          ..write('targetWeightKg: $targetWeightKg, ')
          ..write('targetMinutes: $targetMinutes, ')
          ..write('targetSpeedKmh: $targetSpeedKmh, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('incrementAmount: $incrementAmount, ')
          ..write('incrementUnit: $incrementUnit, ')
          ..write('volumeStep: $volumeStep, ')
          ..write('note: $note, ')
          ..write('timed: $timed, ')
          ..write('equipmentId: $equipmentId')
          ..write(')'))
        .toString();
  }
}

class $RoutineWeekdaysTable extends RoutineWeekdays
    with TableInfo<$RoutineWeekdaysTable, RoutineWeekday> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutineWeekdaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<int> routineId = GeneratedColumn<int>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES routines (id)',
    ),
  );
  static const VerificationMeta _weekdayMeta = const VerificationMeta(
    'weekday',
  );
  @override
  late final GeneratedColumn<int> weekday = GeneratedColumn<int>(
    'weekday',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isRestMeta = const VerificationMeta('isRest');
  @override
  late final GeneratedColumn<bool> isRest = GeneratedColumn<bool>(
    'is_rest',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_rest" IN (0, 1))',
    ),
  );
  static const VerificationMeta _workoutIdMeta = const VerificationMeta(
    'workoutId',
  );
  @override
  late final GeneratedColumn<int> workoutId = GeneratedColumn<int>(
    'workout_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workouts (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [routineId, weekday, isRest, workoutId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routine_weekdays';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoutineWeekday> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('weekday')) {
      context.handle(
        _weekdayMeta,
        weekday.isAcceptableOrUnknown(data['weekday']!, _weekdayMeta),
      );
    } else if (isInserting) {
      context.missing(_weekdayMeta);
    }
    if (data.containsKey('is_rest')) {
      context.handle(
        _isRestMeta,
        isRest.isAcceptableOrUnknown(data['is_rest']!, _isRestMeta),
      );
    } else if (isInserting) {
      context.missing(_isRestMeta);
    }
    if (data.containsKey('workout_id')) {
      context.handle(
        _workoutIdMeta,
        workoutId.isAcceptableOrUnknown(data['workout_id']!, _workoutIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {routineId, weekday};
  @override
  RoutineWeekday map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineWeekday(
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}routine_id'],
      )!,
      weekday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekday'],
      )!,
      isRest: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_rest'],
      )!,
      workoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}workout_id'],
      ),
    );
  }

  @override
  $RoutineWeekdaysTable createAlias(String alias) {
    return $RoutineWeekdaysTable(attachedDatabase, alias);
  }
}

class RoutineWeekday extends DataClass implements Insertable<RoutineWeekday> {
  final int routineId;
  final int weekday;
  final bool isRest;
  final int? workoutId;
  const RoutineWeekday({
    required this.routineId,
    required this.weekday,
    required this.isRest,
    this.workoutId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['routine_id'] = Variable<int>(routineId);
    map['weekday'] = Variable<int>(weekday);
    map['is_rest'] = Variable<bool>(isRest);
    if (!nullToAbsent || workoutId != null) {
      map['workout_id'] = Variable<int>(workoutId);
    }
    return map;
  }

  RoutineWeekdaysCompanion toCompanion(bool nullToAbsent) {
    return RoutineWeekdaysCompanion(
      routineId: Value(routineId),
      weekday: Value(weekday),
      isRest: Value(isRest),
      workoutId: workoutId == null && nullToAbsent
          ? const Value.absent()
          : Value(workoutId),
    );
  }

  factory RoutineWeekday.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutineWeekday(
      routineId: serializer.fromJson<int>(json['routineId']),
      weekday: serializer.fromJson<int>(json['weekday']),
      isRest: serializer.fromJson<bool>(json['isRest']),
      workoutId: serializer.fromJson<int?>(json['workoutId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'routineId': serializer.toJson<int>(routineId),
      'weekday': serializer.toJson<int>(weekday),
      'isRest': serializer.toJson<bool>(isRest),
      'workoutId': serializer.toJson<int?>(workoutId),
    };
  }

  RoutineWeekday copyWith({
    int? routineId,
    int? weekday,
    bool? isRest,
    Value<int?> workoutId = const Value.absent(),
  }) => RoutineWeekday(
    routineId: routineId ?? this.routineId,
    weekday: weekday ?? this.weekday,
    isRest: isRest ?? this.isRest,
    workoutId: workoutId.present ? workoutId.value : this.workoutId,
  );
  RoutineWeekday copyWithCompanion(RoutineWeekdaysCompanion data) {
    return RoutineWeekday(
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      weekday: data.weekday.present ? data.weekday.value : this.weekday,
      isRest: data.isRest.present ? data.isRest.value : this.isRest,
      workoutId: data.workoutId.present ? data.workoutId.value : this.workoutId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutineWeekday(')
          ..write('routineId: $routineId, ')
          ..write('weekday: $weekday, ')
          ..write('isRest: $isRest, ')
          ..write('workoutId: $workoutId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(routineId, weekday, isRest, workoutId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutineWeekday &&
          other.routineId == this.routineId &&
          other.weekday == this.weekday &&
          other.isRest == this.isRest &&
          other.workoutId == this.workoutId);
}

class RoutineWeekdaysCompanion extends UpdateCompanion<RoutineWeekday> {
  final Value<int> routineId;
  final Value<int> weekday;
  final Value<bool> isRest;
  final Value<int?> workoutId;
  final Value<int> rowid;
  const RoutineWeekdaysCompanion({
    this.routineId = const Value.absent(),
    this.weekday = const Value.absent(),
    this.isRest = const Value.absent(),
    this.workoutId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutineWeekdaysCompanion.insert({
    required int routineId,
    required int weekday,
    required bool isRest,
    this.workoutId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : routineId = Value(routineId),
       weekday = Value(weekday),
       isRest = Value(isRest);
  static Insertable<RoutineWeekday> custom({
    Expression<int>? routineId,
    Expression<int>? weekday,
    Expression<bool>? isRest,
    Expression<int>? workoutId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (routineId != null) 'routine_id': routineId,
      if (weekday != null) 'weekday': weekday,
      if (isRest != null) 'is_rest': isRest,
      if (workoutId != null) 'workout_id': workoutId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutineWeekdaysCompanion copyWith({
    Value<int>? routineId,
    Value<int>? weekday,
    Value<bool>? isRest,
    Value<int?>? workoutId,
    Value<int>? rowid,
  }) {
    return RoutineWeekdaysCompanion(
      routineId: routineId ?? this.routineId,
      weekday: weekday ?? this.weekday,
      isRest: isRest ?? this.isRest,
      workoutId: workoutId ?? this.workoutId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (routineId.present) {
      map['routine_id'] = Variable<int>(routineId.value);
    }
    if (weekday.present) {
      map['weekday'] = Variable<int>(weekday.value);
    }
    if (isRest.present) {
      map['is_rest'] = Variable<bool>(isRest.value);
    }
    if (workoutId.present) {
      map['workout_id'] = Variable<int>(workoutId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutineWeekdaysCompanion(')
          ..write('routineId: $routineId, ')
          ..write('weekday: $weekday, ')
          ..write('isRest: $isRest, ')
          ..write('workoutId: $workoutId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrainingSlotsTable extends TrainingSlots
    with TableInfo<$TrainingSlotsTable, TrainingSlot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrainingSlotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<int> routineId = GeneratedColumn<int>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES routines (id)',
    ),
  );
  static const VerificationMeta _sequenceIndexMeta = const VerificationMeta(
    'sequenceIndex',
  );
  @override
  late final GeneratedColumn<int> sequenceIndex = GeneratedColumn<int>(
    'sequence_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workoutIdMeta = const VerificationMeta(
    'workoutId',
  );
  @override
  late final GeneratedColumn<int> workoutId = GeneratedColumn<int>(
    'workout_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workouts (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    routineId,
    sequenceIndex,
    workoutId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'training_slots';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrainingSlot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('sequence_index')) {
      context.handle(
        _sequenceIndexMeta,
        sequenceIndex.isAcceptableOrUnknown(
          data['sequence_index']!,
          _sequenceIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sequenceIndexMeta);
    }
    if (data.containsKey('workout_id')) {
      context.handle(
        _workoutIdMeta,
        workoutId.isAcceptableOrUnknown(data['workout_id']!, _workoutIdMeta),
      );
    } else if (isInserting) {
      context.missing(_workoutIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {routineId, sequenceIndex},
  ];
  @override
  TrainingSlot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrainingSlot(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}routine_id'],
      )!,
      sequenceIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence_index'],
      )!,
      workoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}workout_id'],
      )!,
    );
  }

  @override
  $TrainingSlotsTable createAlias(String alias) {
    return $TrainingSlotsTable(attachedDatabase, alias);
  }
}

class TrainingSlot extends DataClass implements Insertable<TrainingSlot> {
  final int id;
  final int routineId;
  final int sequenceIndex;
  final int workoutId;
  const TrainingSlot({
    required this.id,
    required this.routineId,
    required this.sequenceIndex,
    required this.workoutId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['routine_id'] = Variable<int>(routineId);
    map['sequence_index'] = Variable<int>(sequenceIndex);
    map['workout_id'] = Variable<int>(workoutId);
    return map;
  }

  TrainingSlotsCompanion toCompanion(bool nullToAbsent) {
    return TrainingSlotsCompanion(
      id: Value(id),
      routineId: Value(routineId),
      sequenceIndex: Value(sequenceIndex),
      workoutId: Value(workoutId),
    );
  }

  factory TrainingSlot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrainingSlot(
      id: serializer.fromJson<int>(json['id']),
      routineId: serializer.fromJson<int>(json['routineId']),
      sequenceIndex: serializer.fromJson<int>(json['sequenceIndex']),
      workoutId: serializer.fromJson<int>(json['workoutId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'routineId': serializer.toJson<int>(routineId),
      'sequenceIndex': serializer.toJson<int>(sequenceIndex),
      'workoutId': serializer.toJson<int>(workoutId),
    };
  }

  TrainingSlot copyWith({
    int? id,
    int? routineId,
    int? sequenceIndex,
    int? workoutId,
  }) => TrainingSlot(
    id: id ?? this.id,
    routineId: routineId ?? this.routineId,
    sequenceIndex: sequenceIndex ?? this.sequenceIndex,
    workoutId: workoutId ?? this.workoutId,
  );
  TrainingSlot copyWithCompanion(TrainingSlotsCompanion data) {
    return TrainingSlot(
      id: data.id.present ? data.id.value : this.id,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      sequenceIndex: data.sequenceIndex.present
          ? data.sequenceIndex.value
          : this.sequenceIndex,
      workoutId: data.workoutId.present ? data.workoutId.value : this.workoutId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrainingSlot(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('sequenceIndex: $sequenceIndex, ')
          ..write('workoutId: $workoutId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, routineId, sequenceIndex, workoutId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrainingSlot &&
          other.id == this.id &&
          other.routineId == this.routineId &&
          other.sequenceIndex == this.sequenceIndex &&
          other.workoutId == this.workoutId);
}

class TrainingSlotsCompanion extends UpdateCompanion<TrainingSlot> {
  final Value<int> id;
  final Value<int> routineId;
  final Value<int> sequenceIndex;
  final Value<int> workoutId;
  const TrainingSlotsCompanion({
    this.id = const Value.absent(),
    this.routineId = const Value.absent(),
    this.sequenceIndex = const Value.absent(),
    this.workoutId = const Value.absent(),
  });
  TrainingSlotsCompanion.insert({
    this.id = const Value.absent(),
    required int routineId,
    required int sequenceIndex,
    required int workoutId,
  }) : routineId = Value(routineId),
       sequenceIndex = Value(sequenceIndex),
       workoutId = Value(workoutId);
  static Insertable<TrainingSlot> custom({
    Expression<int>? id,
    Expression<int>? routineId,
    Expression<int>? sequenceIndex,
    Expression<int>? workoutId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routineId != null) 'routine_id': routineId,
      if (sequenceIndex != null) 'sequence_index': sequenceIndex,
      if (workoutId != null) 'workout_id': workoutId,
    });
  }

  TrainingSlotsCompanion copyWith({
    Value<int>? id,
    Value<int>? routineId,
    Value<int>? sequenceIndex,
    Value<int>? workoutId,
  }) {
    return TrainingSlotsCompanion(
      id: id ?? this.id,
      routineId: routineId ?? this.routineId,
      sequenceIndex: sequenceIndex ?? this.sequenceIndex,
      workoutId: workoutId ?? this.workoutId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<int>(routineId.value);
    }
    if (sequenceIndex.present) {
      map['sequence_index'] = Variable<int>(sequenceIndex.value);
    }
    if (workoutId.present) {
      map['workout_id'] = Variable<int>(workoutId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrainingSlotsCompanion(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('sequenceIndex: $sequenceIndex, ')
          ..write('workoutId: $workoutId')
          ..write(')'))
        .toString();
  }
}

class $ExerciseStartsTable extends ExerciseStarts
    with TableInfo<$ExerciseStartsTable, ExerciseStart> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExerciseStartsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<int> routineId = GeneratedColumn<int>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES routines (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Exercise, String> exercise =
      GeneratedColumn<String>(
        'exercise',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Exercise>($ExerciseStartsTable.$converterexercise);
  static const VerificationMeta _startWeightKgMeta = const VerificationMeta(
    'startWeightKg',
  );
  @override
  late final GeneratedColumn<double> startWeightKg = GeneratedColumn<double>(
    'start_weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [routineId, exercise, startWeightKg];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercise_starts';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExerciseStart> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('start_weight_kg')) {
      context.handle(
        _startWeightKgMeta,
        startWeightKg.isAcceptableOrUnknown(
          data['start_weight_kg']!,
          _startWeightKgMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startWeightKgMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {routineId, exercise};
  @override
  ExerciseStart map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExerciseStart(
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}routine_id'],
      )!,
      exercise: $ExerciseStartsTable.$converterexercise.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}exercise'],
        )!,
      ),
      startWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start_weight_kg'],
      )!,
    );
  }

  @override
  $ExerciseStartsTable createAlias(String alias) {
    return $ExerciseStartsTable(attachedDatabase, alias);
  }

  static TypeConverter<Exercise, String> $converterexercise =
      const ExerciseConverter();
}

class ExerciseStart extends DataClass implements Insertable<ExerciseStart> {
  final int routineId;
  final Exercise exercise;
  final double startWeightKg;
  const ExerciseStart({
    required this.routineId,
    required this.exercise,
    required this.startWeightKg,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['routine_id'] = Variable<int>(routineId);
    {
      map['exercise'] = Variable<String>(
        $ExerciseStartsTable.$converterexercise.toSql(exercise),
      );
    }
    map['start_weight_kg'] = Variable<double>(startWeightKg);
    return map;
  }

  ExerciseStartsCompanion toCompanion(bool nullToAbsent) {
    return ExerciseStartsCompanion(
      routineId: Value(routineId),
      exercise: Value(exercise),
      startWeightKg: Value(startWeightKg),
    );
  }

  factory ExerciseStart.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExerciseStart(
      routineId: serializer.fromJson<int>(json['routineId']),
      exercise: serializer.fromJson<Exercise>(json['exercise']),
      startWeightKg: serializer.fromJson<double>(json['startWeightKg']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'routineId': serializer.toJson<int>(routineId),
      'exercise': serializer.toJson<Exercise>(exercise),
      'startWeightKg': serializer.toJson<double>(startWeightKg),
    };
  }

  ExerciseStart copyWith({
    int? routineId,
    Exercise? exercise,
    double? startWeightKg,
  }) => ExerciseStart(
    routineId: routineId ?? this.routineId,
    exercise: exercise ?? this.exercise,
    startWeightKg: startWeightKg ?? this.startWeightKg,
  );
  ExerciseStart copyWithCompanion(ExerciseStartsCompanion data) {
    return ExerciseStart(
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      exercise: data.exercise.present ? data.exercise.value : this.exercise,
      startWeightKg: data.startWeightKg.present
          ? data.startWeightKg.value
          : this.startWeightKg,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseStart(')
          ..write('routineId: $routineId, ')
          ..write('exercise: $exercise, ')
          ..write('startWeightKg: $startWeightKg')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(routineId, exercise, startWeightKg);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExerciseStart &&
          other.routineId == this.routineId &&
          other.exercise == this.exercise &&
          other.startWeightKg == this.startWeightKg);
}

class ExerciseStartsCompanion extends UpdateCompanion<ExerciseStart> {
  final Value<int> routineId;
  final Value<Exercise> exercise;
  final Value<double> startWeightKg;
  final Value<int> rowid;
  const ExerciseStartsCompanion({
    this.routineId = const Value.absent(),
    this.exercise = const Value.absent(),
    this.startWeightKg = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExerciseStartsCompanion.insert({
    required int routineId,
    required Exercise exercise,
    required double startWeightKg,
    this.rowid = const Value.absent(),
  }) : routineId = Value(routineId),
       exercise = Value(exercise),
       startWeightKg = Value(startWeightKg);
  static Insertable<ExerciseStart> custom({
    Expression<int>? routineId,
    Expression<String>? exercise,
    Expression<double>? startWeightKg,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (routineId != null) 'routine_id': routineId,
      if (exercise != null) 'exercise': exercise,
      if (startWeightKg != null) 'start_weight_kg': startWeightKg,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExerciseStartsCompanion copyWith({
    Value<int>? routineId,
    Value<Exercise>? exercise,
    Value<double>? startWeightKg,
    Value<int>? rowid,
  }) {
    return ExerciseStartsCompanion(
      routineId: routineId ?? this.routineId,
      exercise: exercise ?? this.exercise,
      startWeightKg: startWeightKg ?? this.startWeightKg,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (routineId.present) {
      map['routine_id'] = Variable<int>(routineId.value);
    }
    if (exercise.present) {
      map['exercise'] = Variable<String>(
        $ExerciseStartsTable.$converterexercise.toSql(exercise.value),
      );
    }
    if (startWeightKg.present) {
      map['start_weight_kg'] = Variable<double>(startWeightKg.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseStartsCompanion(')
          ..write('routineId: $routineId, ')
          ..write('exercise: $exercise, ')
          ..write('startWeightKg: $startWeightKg, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionsTable extends Sessions with TableInfo<$SessionsTable, Session> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<int> routineId = GeneratedColumn<int>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES routines (id)',
    ),
  );
  static const VerificationMeta _loggedOnMeta = const VerificationMeta(
    'loggedOn',
  );
  @override
  late final GeneratedColumn<String> loggedOn = GeneratedColumn<String>(
    'logged_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trainingSlotIdMeta = const VerificationMeta(
    'trainingSlotId',
  );
  @override
  late final GeneratedColumn<int> trainingSlotId = GeneratedColumn<int>(
    'training_slot_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES training_slots (id)',
    ),
  );
  static const VerificationMeta _workoutIdMeta = const VerificationMeta(
    'workoutId',
  );
  @override
  late final GeneratedColumn<int> workoutId = GeneratedColumn<int>(
    'workout_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workouts (id)',
    ),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _finishedAtMeta = const VerificationMeta(
    'finishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> finishedAt = GeneratedColumn<DateTime>(
    'finished_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gymCrowdMeta = const VerificationMeta(
    'gymCrowd',
  );
  @override
  late final GeneratedColumn<int> gymCrowd = GeneratedColumn<int>(
    'gym_crowd',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    routineId,
    loggedOn,
    trainingSlotId,
    workoutId,
    startedAt,
    finishedAt,
    gymCrowd,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Session> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('logged_on')) {
      context.handle(
        _loggedOnMeta,
        loggedOn.isAcceptableOrUnknown(data['logged_on']!, _loggedOnMeta),
      );
    } else if (isInserting) {
      context.missing(_loggedOnMeta);
    }
    if (data.containsKey('training_slot_id')) {
      context.handle(
        _trainingSlotIdMeta,
        trainingSlotId.isAcceptableOrUnknown(
          data['training_slot_id']!,
          _trainingSlotIdMeta,
        ),
      );
    }
    if (data.containsKey('workout_id')) {
      context.handle(
        _workoutIdMeta,
        workoutId.isAcceptableOrUnknown(data['workout_id']!, _workoutIdMeta),
      );
    } else if (isInserting) {
      context.missing(_workoutIdMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    }
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    }
    if (data.containsKey('gym_crowd')) {
      context.handle(
        _gymCrowdMeta,
        gymCrowd.isAcceptableOrUnknown(data['gym_crowd']!, _gymCrowdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {routineId, loggedOn},
  ];
  @override
  Session map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Session(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}routine_id'],
      )!,
      loggedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logged_on'],
      )!,
      trainingSlotId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}training_slot_id'],
      ),
      workoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}workout_id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      ),
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}finished_at'],
      ),
      gymCrowd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gym_crowd'],
      ),
    );
  }

  @override
  $SessionsTable createAlias(String alias) {
    return $SessionsTable(attachedDatabase, alias);
  }
}

class Session extends DataClass implements Insertable<Session> {
  final int id;
  final int routineId;
  final String loggedOn;
  final int? trainingSlotId;
  final int workoutId;

  /// When Train was started, and when the workout was finished. Older
  /// sessions and past days logged by hand have neither.
  final DateTime? startedAt;
  final DateTime? finishedAt;

  /// How full the gym was, from 1 (empty) to 5 (packed), asked when the
  /// workout ends. Null when the lifter skipped the question.
  final int? gymCrowd;
  const Session({
    required this.id,
    required this.routineId,
    required this.loggedOn,
    this.trainingSlotId,
    required this.workoutId,
    this.startedAt,
    this.finishedAt,
    this.gymCrowd,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['routine_id'] = Variable<int>(routineId);
    map['logged_on'] = Variable<String>(loggedOn);
    if (!nullToAbsent || trainingSlotId != null) {
      map['training_slot_id'] = Variable<int>(trainingSlotId);
    }
    map['workout_id'] = Variable<int>(workoutId);
    if (!nullToAbsent || startedAt != null) {
      map['started_at'] = Variable<DateTime>(startedAt);
    }
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<DateTime>(finishedAt);
    }
    if (!nullToAbsent || gymCrowd != null) {
      map['gym_crowd'] = Variable<int>(gymCrowd);
    }
    return map;
  }

  SessionsCompanion toCompanion(bool nullToAbsent) {
    return SessionsCompanion(
      id: Value(id),
      routineId: Value(routineId),
      loggedOn: Value(loggedOn),
      trainingSlotId: trainingSlotId == null && nullToAbsent
          ? const Value.absent()
          : Value(trainingSlotId),
      workoutId: Value(workoutId),
      startedAt: startedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAt),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
      gymCrowd: gymCrowd == null && nullToAbsent
          ? const Value.absent()
          : Value(gymCrowd),
    );
  }

  factory Session.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Session(
      id: serializer.fromJson<int>(json['id']),
      routineId: serializer.fromJson<int>(json['routineId']),
      loggedOn: serializer.fromJson<String>(json['loggedOn']),
      trainingSlotId: serializer.fromJson<int?>(json['trainingSlotId']),
      workoutId: serializer.fromJson<int>(json['workoutId']),
      startedAt: serializer.fromJson<DateTime?>(json['startedAt']),
      finishedAt: serializer.fromJson<DateTime?>(json['finishedAt']),
      gymCrowd: serializer.fromJson<int?>(json['gymCrowd']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'routineId': serializer.toJson<int>(routineId),
      'loggedOn': serializer.toJson<String>(loggedOn),
      'trainingSlotId': serializer.toJson<int?>(trainingSlotId),
      'workoutId': serializer.toJson<int>(workoutId),
      'startedAt': serializer.toJson<DateTime?>(startedAt),
      'finishedAt': serializer.toJson<DateTime?>(finishedAt),
      'gymCrowd': serializer.toJson<int?>(gymCrowd),
    };
  }

  Session copyWith({
    int? id,
    int? routineId,
    String? loggedOn,
    Value<int?> trainingSlotId = const Value.absent(),
    int? workoutId,
    Value<DateTime?> startedAt = const Value.absent(),
    Value<DateTime?> finishedAt = const Value.absent(),
    Value<int?> gymCrowd = const Value.absent(),
  }) => Session(
    id: id ?? this.id,
    routineId: routineId ?? this.routineId,
    loggedOn: loggedOn ?? this.loggedOn,
    trainingSlotId: trainingSlotId.present
        ? trainingSlotId.value
        : this.trainingSlotId,
    workoutId: workoutId ?? this.workoutId,
    startedAt: startedAt.present ? startedAt.value : this.startedAt,
    finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
    gymCrowd: gymCrowd.present ? gymCrowd.value : this.gymCrowd,
  );
  Session copyWithCompanion(SessionsCompanion data) {
    return Session(
      id: data.id.present ? data.id.value : this.id,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      loggedOn: data.loggedOn.present ? data.loggedOn.value : this.loggedOn,
      trainingSlotId: data.trainingSlotId.present
          ? data.trainingSlotId.value
          : this.trainingSlotId,
      workoutId: data.workoutId.present ? data.workoutId.value : this.workoutId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
      gymCrowd: data.gymCrowd.present ? data.gymCrowd.value : this.gymCrowd,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Session(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('loggedOn: $loggedOn, ')
          ..write('trainingSlotId: $trainingSlotId, ')
          ..write('workoutId: $workoutId, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('gymCrowd: $gymCrowd')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    routineId,
    loggedOn,
    trainingSlotId,
    workoutId,
    startedAt,
    finishedAt,
    gymCrowd,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Session &&
          other.id == this.id &&
          other.routineId == this.routineId &&
          other.loggedOn == this.loggedOn &&
          other.trainingSlotId == this.trainingSlotId &&
          other.workoutId == this.workoutId &&
          other.startedAt == this.startedAt &&
          other.finishedAt == this.finishedAt &&
          other.gymCrowd == this.gymCrowd);
}

class SessionsCompanion extends UpdateCompanion<Session> {
  final Value<int> id;
  final Value<int> routineId;
  final Value<String> loggedOn;
  final Value<int?> trainingSlotId;
  final Value<int> workoutId;
  final Value<DateTime?> startedAt;
  final Value<DateTime?> finishedAt;
  final Value<int?> gymCrowd;
  const SessionsCompanion({
    this.id = const Value.absent(),
    this.routineId = const Value.absent(),
    this.loggedOn = const Value.absent(),
    this.trainingSlotId = const Value.absent(),
    this.workoutId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.gymCrowd = const Value.absent(),
  });
  SessionsCompanion.insert({
    this.id = const Value.absent(),
    required int routineId,
    required String loggedOn,
    this.trainingSlotId = const Value.absent(),
    required int workoutId,
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.gymCrowd = const Value.absent(),
  }) : routineId = Value(routineId),
       loggedOn = Value(loggedOn),
       workoutId = Value(workoutId);
  static Insertable<Session> custom({
    Expression<int>? id,
    Expression<int>? routineId,
    Expression<String>? loggedOn,
    Expression<int>? trainingSlotId,
    Expression<int>? workoutId,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? finishedAt,
    Expression<int>? gymCrowd,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routineId != null) 'routine_id': routineId,
      if (loggedOn != null) 'logged_on': loggedOn,
      if (trainingSlotId != null) 'training_slot_id': trainingSlotId,
      if (workoutId != null) 'workout_id': workoutId,
      if (startedAt != null) 'started_at': startedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (gymCrowd != null) 'gym_crowd': gymCrowd,
    });
  }

  SessionsCompanion copyWith({
    Value<int>? id,
    Value<int>? routineId,
    Value<String>? loggedOn,
    Value<int?>? trainingSlotId,
    Value<int>? workoutId,
    Value<DateTime?>? startedAt,
    Value<DateTime?>? finishedAt,
    Value<int?>? gymCrowd,
  }) {
    return SessionsCompanion(
      id: id ?? this.id,
      routineId: routineId ?? this.routineId,
      loggedOn: loggedOn ?? this.loggedOn,
      trainingSlotId: trainingSlotId ?? this.trainingSlotId,
      workoutId: workoutId ?? this.workoutId,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      gymCrowd: gymCrowd ?? this.gymCrowd,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<int>(routineId.value);
    }
    if (loggedOn.present) {
      map['logged_on'] = Variable<String>(loggedOn.value);
    }
    if (trainingSlotId.present) {
      map['training_slot_id'] = Variable<int>(trainingSlotId.value);
    }
    if (workoutId.present) {
      map['workout_id'] = Variable<int>(workoutId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<DateTime>(finishedAt.value);
    }
    if (gymCrowd.present) {
      map['gym_crowd'] = Variable<int>(gymCrowd.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsCompanion(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('loggedOn: $loggedOn, ')
          ..write('trainingSlotId: $trainingSlotId, ')
          ..write('workoutId: $workoutId, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('gymCrowd: $gymCrowd')
          ..write(')'))
        .toString();
  }
}

class $ExerciseLogsTable extends ExerciseLogs
    with TableInfo<$ExerciseLogsTable, ExerciseLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExerciseLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Exercise, String> exercise =
      GeneratedColumn<String>(
        'exercise',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Exercise>($ExerciseLogsTable.$converterexercise);
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetRepsMeta = const VerificationMeta(
    'targetReps',
  );
  @override
  late final GeneratedColumn<int> targetReps = GeneratedColumn<int>(
    'target_reps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    exercise,
    weightKg,
    targetReps,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercise_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExerciseLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    if (data.containsKey('target_reps')) {
      context.handle(
        _targetRepsMeta,
        targetReps.isAcceptableOrUnknown(data['target_reps']!, _targetRepsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExerciseLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExerciseLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      exercise: $ExerciseLogsTable.$converterexercise.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}exercise'],
        )!,
      ),
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      )!,
      targetReps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_reps'],
      ),
    );
  }

  @override
  $ExerciseLogsTable createAlias(String alias) {
    return $ExerciseLogsTable(attachedDatabase, alias);
  }

  static TypeConverter<Exercise, String> $converterexercise =
      const ExerciseConverter();
}

class ExerciseLog extends DataClass implements Insertable<ExerciseLog> {
  final int id;
  final int sessionId;
  final Exercise exercise;
  final double weightKg;

  /// Reps this log belongs to, so 4-rep and 8-rep bench stay separate.
  final int? targetReps;
  const ExerciseLog({
    required this.id,
    required this.sessionId,
    required this.exercise,
    required this.weightKg,
    this.targetReps,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<int>(sessionId);
    {
      map['exercise'] = Variable<String>(
        $ExerciseLogsTable.$converterexercise.toSql(exercise),
      );
    }
    map['weight_kg'] = Variable<double>(weightKg);
    if (!nullToAbsent || targetReps != null) {
      map['target_reps'] = Variable<int>(targetReps);
    }
    return map;
  }

  ExerciseLogsCompanion toCompanion(bool nullToAbsent) {
    return ExerciseLogsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      exercise: Value(exercise),
      weightKg: Value(weightKg),
      targetReps: targetReps == null && nullToAbsent
          ? const Value.absent()
          : Value(targetReps),
    );
  }

  factory ExerciseLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExerciseLog(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<int>(json['sessionId']),
      exercise: serializer.fromJson<Exercise>(json['exercise']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
      targetReps: serializer.fromJson<int?>(json['targetReps']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<int>(sessionId),
      'exercise': serializer.toJson<Exercise>(exercise),
      'weightKg': serializer.toJson<double>(weightKg),
      'targetReps': serializer.toJson<int?>(targetReps),
    };
  }

  ExerciseLog copyWith({
    int? id,
    int? sessionId,
    Exercise? exercise,
    double? weightKg,
    Value<int?> targetReps = const Value.absent(),
  }) => ExerciseLog(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    exercise: exercise ?? this.exercise,
    weightKg: weightKg ?? this.weightKg,
    targetReps: targetReps.present ? targetReps.value : this.targetReps,
  );
  ExerciseLog copyWithCompanion(ExerciseLogsCompanion data) {
    return ExerciseLog(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      exercise: data.exercise.present ? data.exercise.value : this.exercise,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      targetReps: data.targetReps.present
          ? data.targetReps.value
          : this.targetReps,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseLog(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('exercise: $exercise, ')
          ..write('weightKg: $weightKg, ')
          ..write('targetReps: $targetReps')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, sessionId, exercise, weightKg, targetReps);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExerciseLog &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.exercise == this.exercise &&
          other.weightKg == this.weightKg &&
          other.targetReps == this.targetReps);
}

class ExerciseLogsCompanion extends UpdateCompanion<ExerciseLog> {
  final Value<int> id;
  final Value<int> sessionId;
  final Value<Exercise> exercise;
  final Value<double> weightKg;
  final Value<int?> targetReps;
  const ExerciseLogsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.exercise = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.targetReps = const Value.absent(),
  });
  ExerciseLogsCompanion.insert({
    this.id = const Value.absent(),
    required int sessionId,
    required Exercise exercise,
    required double weightKg,
    this.targetReps = const Value.absent(),
  }) : sessionId = Value(sessionId),
       exercise = Value(exercise),
       weightKg = Value(weightKg);
  static Insertable<ExerciseLog> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<String>? exercise,
    Expression<double>? weightKg,
    Expression<int>? targetReps,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (exercise != null) 'exercise': exercise,
      if (weightKg != null) 'weight_kg': weightKg,
      if (targetReps != null) 'target_reps': targetReps,
    });
  }

  ExerciseLogsCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionId,
    Value<Exercise>? exercise,
    Value<double>? weightKg,
    Value<int?>? targetReps,
  }) {
    return ExerciseLogsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      exercise: exercise ?? this.exercise,
      weightKg: weightKg ?? this.weightKg,
      targetReps: targetReps ?? this.targetReps,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (exercise.present) {
      map['exercise'] = Variable<String>(
        $ExerciseLogsTable.$converterexercise.toSql(exercise.value),
      );
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (targetReps.present) {
      map['target_reps'] = Variable<int>(targetReps.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseLogsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('exercise: $exercise, ')
          ..write('weightKg: $weightKg, ')
          ..write('targetReps: $targetReps')
          ..write(')'))
        .toString();
  }
}

class $SetLogsTable extends SetLogs with TableInfo<$SetLogsTable, SetLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SetLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _exerciseLogIdMeta = const VerificationMeta(
    'exerciseLogId',
  );
  @override
  late final GeneratedColumn<int> exerciseLogId = GeneratedColumn<int>(
    'exercise_log_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exercise_logs (id)',
    ),
  );
  static const VerificationMeta _setIndexMeta = const VerificationMeta(
    'setIndex',
  );
  @override
  late final GeneratedColumn<int> setIndex = GeneratedColumn<int>(
    'set_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _speedKmhMeta = const VerificationMeta(
    'speedKmh',
  );
  @override
  late final GeneratedColumn<double> speedKmh = GeneratedColumn<double>(
    'speed_kmh',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationUnitMeta = const VerificationMeta(
    'durationUnit',
  );
  @override
  late final GeneratedColumn<String> durationUnit = GeneratedColumn<String>(
    'duration_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isWarmupMeta = const VerificationMeta(
    'isWarmup',
  );
  @override
  late final GeneratedColumn<bool> isWarmup = GeneratedColumn<bool>(
    'is_warmup',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_warmup" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isDropMeta = const VerificationMeta('isDrop');
  @override
  late final GeneratedColumn<bool> isDrop = GeneratedColumn<bool>(
    'is_drop',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_drop" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isTimedMeta = const VerificationMeta(
    'isTimed',
  );
  @override
  late final GeneratedColumn<bool> isTimed = GeneratedColumn<bool>(
    'is_timed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_timed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _equipmentIdMeta = const VerificationMeta(
    'equipmentId',
  );
  @override
  late final GeneratedColumn<int> equipmentId = GeneratedColumn<int>(
    'equipment_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rpeMeta = const VerificationMeta('rpe');
  @override
  late final GeneratedColumn<double> rpe = GeneratedColumn<double>(
    'rpe',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repsMinMeta = const VerificationMeta(
    'repsMin',
  );
  @override
  late final GeneratedColumn<int> repsMin = GeneratedColumn<int>(
    'reps_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repsMaxMeta = const VerificationMeta(
    'repsMax',
  );
  @override
  late final GeneratedColumn<int> repsMax = GeneratedColumn<int>(
    'reps_max',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    exerciseLogId,
    setIndex,
    reps,
    weightKg,
    speedKmh,
    durationSeconds,
    durationUnit,
    isWarmup,
    isDrop,
    isTimed,
    equipmentId,
    rpe,
    completedAt,
    repsMin,
    repsMax,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'set_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SetLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('exercise_log_id')) {
      context.handle(
        _exerciseLogIdMeta,
        exerciseLogId.isAcceptableOrUnknown(
          data['exercise_log_id']!,
          _exerciseLogIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_exerciseLogIdMeta);
    }
    if (data.containsKey('set_index')) {
      context.handle(
        _setIndexMeta,
        setIndex.isAcceptableOrUnknown(data['set_index']!, _setIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_setIndexMeta);
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    } else if (isInserting) {
      context.missing(_repsMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    }
    if (data.containsKey('speed_kmh')) {
      context.handle(
        _speedKmhMeta,
        speedKmh.isAcceptableOrUnknown(data['speed_kmh']!, _speedKmhMeta),
      );
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('duration_unit')) {
      context.handle(
        _durationUnitMeta,
        durationUnit.isAcceptableOrUnknown(
          data['duration_unit']!,
          _durationUnitMeta,
        ),
      );
    }
    if (data.containsKey('is_warmup')) {
      context.handle(
        _isWarmupMeta,
        isWarmup.isAcceptableOrUnknown(data['is_warmup']!, _isWarmupMeta),
      );
    }
    if (data.containsKey('is_drop')) {
      context.handle(
        _isDropMeta,
        isDrop.isAcceptableOrUnknown(data['is_drop']!, _isDropMeta),
      );
    }
    if (data.containsKey('is_timed')) {
      context.handle(
        _isTimedMeta,
        isTimed.isAcceptableOrUnknown(data['is_timed']!, _isTimedMeta),
      );
    }
    if (data.containsKey('equipment_id')) {
      context.handle(
        _equipmentIdMeta,
        equipmentId.isAcceptableOrUnknown(
          data['equipment_id']!,
          _equipmentIdMeta,
        ),
      );
    }
    if (data.containsKey('rpe')) {
      context.handle(
        _rpeMeta,
        rpe.isAcceptableOrUnknown(data['rpe']!, _rpeMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('reps_min')) {
      context.handle(
        _repsMinMeta,
        repsMin.isAcceptableOrUnknown(data['reps_min']!, _repsMinMeta),
      );
    }
    if (data.containsKey('reps_max')) {
      context.handle(
        _repsMaxMeta,
        repsMax.isAcceptableOrUnknown(data['reps_max']!, _repsMaxMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SetLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SetLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      exerciseLogId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exercise_log_id'],
      )!,
      setIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}set_index'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      ),
      speedKmh: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}speed_kmh'],
      ),
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      ),
      durationUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}duration_unit'],
      ),
      isWarmup: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_warmup'],
      )!,
      isDrop: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_drop'],
      )!,
      isTimed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_timed'],
      )!,
      equipmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}equipment_id'],
      ),
      rpe: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rpe'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      repsMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps_min'],
      ),
      repsMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps_max'],
      ),
    );
  }

  @override
  $SetLogsTable createAlias(String alias) {
    return $SetLogsTable(attachedDatabase, alias);
  }
}

class SetLog extends DataClass implements Insertable<SetLog> {
  final int id;
  final int exerciseLogId;
  final int setIndex;
  final int reps;

  /// Strength sets keep their own weight. Cardio leaves this empty.
  final double? weightKg;

  /// Jogging and sprinting. Strength leaves these empty.
  final double? speedKmh;
  final int? durationSeconds;
  final String? durationUnit;

  /// Warm-up sets do not count for progression or volume.
  final bool isWarmup;

  /// Drop sets count for volume, not for progression or records.
  final bool isDrop;

  /// Done by time: [reps] are the seconds held.
  final bool isTimed;

  /// The user's equipment item the set was done with. Null for none.
  final int? equipmentId;

  /// How hard the set felt, 1 to 10. Advanced mode only.
  final double? rpe;

  /// When the set was ticked off. Empty for sets logged afterwards.
  final DateTime? completedAt;

  /// Rep range the set aimed at (4–6), so the log keeps it even if the
  /// plan changes later. Empty for a fixed rep count and for warm-ups.
  final int? repsMin;
  final int? repsMax;
  const SetLog({
    required this.id,
    required this.exerciseLogId,
    required this.setIndex,
    required this.reps,
    this.weightKg,
    this.speedKmh,
    this.durationSeconds,
    this.durationUnit,
    required this.isWarmup,
    required this.isDrop,
    required this.isTimed,
    this.equipmentId,
    this.rpe,
    this.completedAt,
    this.repsMin,
    this.repsMax,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['exercise_log_id'] = Variable<int>(exerciseLogId);
    map['set_index'] = Variable<int>(setIndex);
    map['reps'] = Variable<int>(reps);
    if (!nullToAbsent || weightKg != null) {
      map['weight_kg'] = Variable<double>(weightKg);
    }
    if (!nullToAbsent || speedKmh != null) {
      map['speed_kmh'] = Variable<double>(speedKmh);
    }
    if (!nullToAbsent || durationSeconds != null) {
      map['duration_seconds'] = Variable<int>(durationSeconds);
    }
    if (!nullToAbsent || durationUnit != null) {
      map['duration_unit'] = Variable<String>(durationUnit);
    }
    map['is_warmup'] = Variable<bool>(isWarmup);
    map['is_drop'] = Variable<bool>(isDrop);
    map['is_timed'] = Variable<bool>(isTimed);
    if (!nullToAbsent || equipmentId != null) {
      map['equipment_id'] = Variable<int>(equipmentId);
    }
    if (!nullToAbsent || rpe != null) {
      map['rpe'] = Variable<double>(rpe);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || repsMin != null) {
      map['reps_min'] = Variable<int>(repsMin);
    }
    if (!nullToAbsent || repsMax != null) {
      map['reps_max'] = Variable<int>(repsMax);
    }
    return map;
  }

  SetLogsCompanion toCompanion(bool nullToAbsent) {
    return SetLogsCompanion(
      id: Value(id),
      exerciseLogId: Value(exerciseLogId),
      setIndex: Value(setIndex),
      reps: Value(reps),
      weightKg: weightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(weightKg),
      speedKmh: speedKmh == null && nullToAbsent
          ? const Value.absent()
          : Value(speedKmh),
      durationSeconds: durationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSeconds),
      durationUnit: durationUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(durationUnit),
      isWarmup: Value(isWarmup),
      isDrop: Value(isDrop),
      isTimed: Value(isTimed),
      equipmentId: equipmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(equipmentId),
      rpe: rpe == null && nullToAbsent ? const Value.absent() : Value(rpe),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      repsMin: repsMin == null && nullToAbsent
          ? const Value.absent()
          : Value(repsMin),
      repsMax: repsMax == null && nullToAbsent
          ? const Value.absent()
          : Value(repsMax),
    );
  }

  factory SetLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SetLog(
      id: serializer.fromJson<int>(json['id']),
      exerciseLogId: serializer.fromJson<int>(json['exerciseLogId']),
      setIndex: serializer.fromJson<int>(json['setIndex']),
      reps: serializer.fromJson<int>(json['reps']),
      weightKg: serializer.fromJson<double?>(json['weightKg']),
      speedKmh: serializer.fromJson<double?>(json['speedKmh']),
      durationSeconds: serializer.fromJson<int?>(json['durationSeconds']),
      durationUnit: serializer.fromJson<String?>(json['durationUnit']),
      isWarmup: serializer.fromJson<bool>(json['isWarmup']),
      isDrop: serializer.fromJson<bool>(json['isDrop']),
      isTimed: serializer.fromJson<bool>(json['isTimed']),
      equipmentId: serializer.fromJson<int?>(json['equipmentId']),
      rpe: serializer.fromJson<double?>(json['rpe']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      repsMin: serializer.fromJson<int?>(json['repsMin']),
      repsMax: serializer.fromJson<int?>(json['repsMax']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'exerciseLogId': serializer.toJson<int>(exerciseLogId),
      'setIndex': serializer.toJson<int>(setIndex),
      'reps': serializer.toJson<int>(reps),
      'weightKg': serializer.toJson<double?>(weightKg),
      'speedKmh': serializer.toJson<double?>(speedKmh),
      'durationSeconds': serializer.toJson<int?>(durationSeconds),
      'durationUnit': serializer.toJson<String?>(durationUnit),
      'isWarmup': serializer.toJson<bool>(isWarmup),
      'isDrop': serializer.toJson<bool>(isDrop),
      'isTimed': serializer.toJson<bool>(isTimed),
      'equipmentId': serializer.toJson<int?>(equipmentId),
      'rpe': serializer.toJson<double?>(rpe),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'repsMin': serializer.toJson<int?>(repsMin),
      'repsMax': serializer.toJson<int?>(repsMax),
    };
  }

  SetLog copyWith({
    int? id,
    int? exerciseLogId,
    int? setIndex,
    int? reps,
    Value<double?> weightKg = const Value.absent(),
    Value<double?> speedKmh = const Value.absent(),
    Value<int?> durationSeconds = const Value.absent(),
    Value<String?> durationUnit = const Value.absent(),
    bool? isWarmup,
    bool? isDrop,
    bool? isTimed,
    Value<int?> equipmentId = const Value.absent(),
    Value<double?> rpe = const Value.absent(),
    Value<DateTime?> completedAt = const Value.absent(),
    Value<int?> repsMin = const Value.absent(),
    Value<int?> repsMax = const Value.absent(),
  }) => SetLog(
    id: id ?? this.id,
    exerciseLogId: exerciseLogId ?? this.exerciseLogId,
    setIndex: setIndex ?? this.setIndex,
    reps: reps ?? this.reps,
    weightKg: weightKg.present ? weightKg.value : this.weightKg,
    speedKmh: speedKmh.present ? speedKmh.value : this.speedKmh,
    durationSeconds: durationSeconds.present
        ? durationSeconds.value
        : this.durationSeconds,
    durationUnit: durationUnit.present ? durationUnit.value : this.durationUnit,
    isWarmup: isWarmup ?? this.isWarmup,
    isDrop: isDrop ?? this.isDrop,
    isTimed: isTimed ?? this.isTimed,
    equipmentId: equipmentId.present ? equipmentId.value : this.equipmentId,
    rpe: rpe.present ? rpe.value : this.rpe,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    repsMin: repsMin.present ? repsMin.value : this.repsMin,
    repsMax: repsMax.present ? repsMax.value : this.repsMax,
  );
  SetLog copyWithCompanion(SetLogsCompanion data) {
    return SetLog(
      id: data.id.present ? data.id.value : this.id,
      exerciseLogId: data.exerciseLogId.present
          ? data.exerciseLogId.value
          : this.exerciseLogId,
      setIndex: data.setIndex.present ? data.setIndex.value : this.setIndex,
      reps: data.reps.present ? data.reps.value : this.reps,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      speedKmh: data.speedKmh.present ? data.speedKmh.value : this.speedKmh,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      durationUnit: data.durationUnit.present
          ? data.durationUnit.value
          : this.durationUnit,
      isWarmup: data.isWarmup.present ? data.isWarmup.value : this.isWarmup,
      isDrop: data.isDrop.present ? data.isDrop.value : this.isDrop,
      isTimed: data.isTimed.present ? data.isTimed.value : this.isTimed,
      equipmentId: data.equipmentId.present
          ? data.equipmentId.value
          : this.equipmentId,
      rpe: data.rpe.present ? data.rpe.value : this.rpe,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      repsMin: data.repsMin.present ? data.repsMin.value : this.repsMin,
      repsMax: data.repsMax.present ? data.repsMax.value : this.repsMax,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SetLog(')
          ..write('id: $id, ')
          ..write('exerciseLogId: $exerciseLogId, ')
          ..write('setIndex: $setIndex, ')
          ..write('reps: $reps, ')
          ..write('weightKg: $weightKg, ')
          ..write('speedKmh: $speedKmh, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('durationUnit: $durationUnit, ')
          ..write('isWarmup: $isWarmup, ')
          ..write('isDrop: $isDrop, ')
          ..write('isTimed: $isTimed, ')
          ..write('equipmentId: $equipmentId, ')
          ..write('rpe: $rpe, ')
          ..write('completedAt: $completedAt, ')
          ..write('repsMin: $repsMin, ')
          ..write('repsMax: $repsMax')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    exerciseLogId,
    setIndex,
    reps,
    weightKg,
    speedKmh,
    durationSeconds,
    durationUnit,
    isWarmup,
    isDrop,
    isTimed,
    equipmentId,
    rpe,
    completedAt,
    repsMin,
    repsMax,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SetLog &&
          other.id == this.id &&
          other.exerciseLogId == this.exerciseLogId &&
          other.setIndex == this.setIndex &&
          other.reps == this.reps &&
          other.weightKg == this.weightKg &&
          other.speedKmh == this.speedKmh &&
          other.durationSeconds == this.durationSeconds &&
          other.durationUnit == this.durationUnit &&
          other.isWarmup == this.isWarmup &&
          other.isDrop == this.isDrop &&
          other.isTimed == this.isTimed &&
          other.equipmentId == this.equipmentId &&
          other.rpe == this.rpe &&
          other.completedAt == this.completedAt &&
          other.repsMin == this.repsMin &&
          other.repsMax == this.repsMax);
}

class SetLogsCompanion extends UpdateCompanion<SetLog> {
  final Value<int> id;
  final Value<int> exerciseLogId;
  final Value<int> setIndex;
  final Value<int> reps;
  final Value<double?> weightKg;
  final Value<double?> speedKmh;
  final Value<int?> durationSeconds;
  final Value<String?> durationUnit;
  final Value<bool> isWarmup;
  final Value<bool> isDrop;
  final Value<bool> isTimed;
  final Value<int?> equipmentId;
  final Value<double?> rpe;
  final Value<DateTime?> completedAt;
  final Value<int?> repsMin;
  final Value<int?> repsMax;
  const SetLogsCompanion({
    this.id = const Value.absent(),
    this.exerciseLogId = const Value.absent(),
    this.setIndex = const Value.absent(),
    this.reps = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.speedKmh = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.durationUnit = const Value.absent(),
    this.isWarmup = const Value.absent(),
    this.isDrop = const Value.absent(),
    this.isTimed = const Value.absent(),
    this.equipmentId = const Value.absent(),
    this.rpe = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.repsMin = const Value.absent(),
    this.repsMax = const Value.absent(),
  });
  SetLogsCompanion.insert({
    this.id = const Value.absent(),
    required int exerciseLogId,
    required int setIndex,
    required int reps,
    this.weightKg = const Value.absent(),
    this.speedKmh = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.durationUnit = const Value.absent(),
    this.isWarmup = const Value.absent(),
    this.isDrop = const Value.absent(),
    this.isTimed = const Value.absent(),
    this.equipmentId = const Value.absent(),
    this.rpe = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.repsMin = const Value.absent(),
    this.repsMax = const Value.absent(),
  }) : exerciseLogId = Value(exerciseLogId),
       setIndex = Value(setIndex),
       reps = Value(reps);
  static Insertable<SetLog> custom({
    Expression<int>? id,
    Expression<int>? exerciseLogId,
    Expression<int>? setIndex,
    Expression<int>? reps,
    Expression<double>? weightKg,
    Expression<double>? speedKmh,
    Expression<int>? durationSeconds,
    Expression<String>? durationUnit,
    Expression<bool>? isWarmup,
    Expression<bool>? isDrop,
    Expression<bool>? isTimed,
    Expression<int>? equipmentId,
    Expression<double>? rpe,
    Expression<DateTime>? completedAt,
    Expression<int>? repsMin,
    Expression<int>? repsMax,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (exerciseLogId != null) 'exercise_log_id': exerciseLogId,
      if (setIndex != null) 'set_index': setIndex,
      if (reps != null) 'reps': reps,
      if (weightKg != null) 'weight_kg': weightKg,
      if (speedKmh != null) 'speed_kmh': speedKmh,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (durationUnit != null) 'duration_unit': durationUnit,
      if (isWarmup != null) 'is_warmup': isWarmup,
      if (isDrop != null) 'is_drop': isDrop,
      if (isTimed != null) 'is_timed': isTimed,
      if (equipmentId != null) 'equipment_id': equipmentId,
      if (rpe != null) 'rpe': rpe,
      if (completedAt != null) 'completed_at': completedAt,
      if (repsMin != null) 'reps_min': repsMin,
      if (repsMax != null) 'reps_max': repsMax,
    });
  }

  SetLogsCompanion copyWith({
    Value<int>? id,
    Value<int>? exerciseLogId,
    Value<int>? setIndex,
    Value<int>? reps,
    Value<double?>? weightKg,
    Value<double?>? speedKmh,
    Value<int?>? durationSeconds,
    Value<String?>? durationUnit,
    Value<bool>? isWarmup,
    Value<bool>? isDrop,
    Value<bool>? isTimed,
    Value<int?>? equipmentId,
    Value<double?>? rpe,
    Value<DateTime?>? completedAt,
    Value<int?>? repsMin,
    Value<int?>? repsMax,
  }) {
    return SetLogsCompanion(
      id: id ?? this.id,
      exerciseLogId: exerciseLogId ?? this.exerciseLogId,
      setIndex: setIndex ?? this.setIndex,
      reps: reps ?? this.reps,
      weightKg: weightKg ?? this.weightKg,
      speedKmh: speedKmh ?? this.speedKmh,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      durationUnit: durationUnit ?? this.durationUnit,
      isWarmup: isWarmup ?? this.isWarmup,
      isDrop: isDrop ?? this.isDrop,
      isTimed: isTimed ?? this.isTimed,
      equipmentId: equipmentId ?? this.equipmentId,
      rpe: rpe ?? this.rpe,
      completedAt: completedAt ?? this.completedAt,
      repsMin: repsMin ?? this.repsMin,
      repsMax: repsMax ?? this.repsMax,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (exerciseLogId.present) {
      map['exercise_log_id'] = Variable<int>(exerciseLogId.value);
    }
    if (setIndex.present) {
      map['set_index'] = Variable<int>(setIndex.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (speedKmh.present) {
      map['speed_kmh'] = Variable<double>(speedKmh.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (durationUnit.present) {
      map['duration_unit'] = Variable<String>(durationUnit.value);
    }
    if (isWarmup.present) {
      map['is_warmup'] = Variable<bool>(isWarmup.value);
    }
    if (isDrop.present) {
      map['is_drop'] = Variable<bool>(isDrop.value);
    }
    if (isTimed.present) {
      map['is_timed'] = Variable<bool>(isTimed.value);
    }
    if (equipmentId.present) {
      map['equipment_id'] = Variable<int>(equipmentId.value);
    }
    if (rpe.present) {
      map['rpe'] = Variable<double>(rpe.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (repsMin.present) {
      map['reps_min'] = Variable<int>(repsMin.value);
    }
    if (repsMax.present) {
      map['reps_max'] = Variable<int>(repsMax.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SetLogsCompanion(')
          ..write('id: $id, ')
          ..write('exerciseLogId: $exerciseLogId, ')
          ..write('setIndex: $setIndex, ')
          ..write('reps: $reps, ')
          ..write('weightKg: $weightKg, ')
          ..write('speedKmh: $speedKmh, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('durationUnit: $durationUnit, ')
          ..write('isWarmup: $isWarmup, ')
          ..write('isDrop: $isDrop, ')
          ..write('isTimed: $isTimed, ')
          ..write('equipmentId: $equipmentId, ')
          ..write('rpe: $rpe, ')
          ..write('completedAt: $completedAt, ')
          ..write('repsMin: $repsMin, ')
          ..write('repsMax: $repsMax')
          ..write(')'))
        .toString();
  }
}

class $SprintIntervalTargetsTable extends SprintIntervalTargets
    with TableInfo<$SprintIntervalTargetsTable, SprintIntervalTarget> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SprintIntervalTargetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _workoutExerciseIdMeta = const VerificationMeta(
    'workoutExerciseId',
  );
  @override
  late final GeneratedColumn<int> workoutExerciseId = GeneratedColumn<int>(
    'workout_exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_exercises (id)',
    ),
  );
  static const VerificationMeta _intervalIndexMeta = const VerificationMeta(
    'intervalIndex',
  );
  @override
  late final GeneratedColumn<int> intervalIndex = GeneratedColumn<int>(
    'interval_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _speedKmhMeta = const VerificationMeta(
    'speedKmh',
  );
  @override
  late final GeneratedColumn<double> speedKmh = GeneratedColumn<double>(
    'speed_kmh',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationUnitMeta = const VerificationMeta(
    'durationUnit',
  );
  @override
  late final GeneratedColumn<String> durationUnit = GeneratedColumn<String>(
    'duration_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    workoutExerciseId,
    intervalIndex,
    speedKmh,
    durationSeconds,
    durationUnit,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sprint_interval_targets';
  @override
  VerificationContext validateIntegrity(
    Insertable<SprintIntervalTarget> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('workout_exercise_id')) {
      context.handle(
        _workoutExerciseIdMeta,
        workoutExerciseId.isAcceptableOrUnknown(
          data['workout_exercise_id']!,
          _workoutExerciseIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workoutExerciseIdMeta);
    }
    if (data.containsKey('interval_index')) {
      context.handle(
        _intervalIndexMeta,
        intervalIndex.isAcceptableOrUnknown(
          data['interval_index']!,
          _intervalIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_intervalIndexMeta);
    }
    if (data.containsKey('speed_kmh')) {
      context.handle(
        _speedKmhMeta,
        speedKmh.isAcceptableOrUnknown(data['speed_kmh']!, _speedKmhMeta),
      );
    } else if (isInserting) {
      context.missing(_speedKmhMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationSecondsMeta);
    }
    if (data.containsKey('duration_unit')) {
      context.handle(
        _durationUnitMeta,
        durationUnit.isAcceptableOrUnknown(
          data['duration_unit']!,
          _durationUnitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationUnitMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {workoutExerciseId, intervalIndex},
  ];
  @override
  SprintIntervalTarget map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SprintIntervalTarget(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      workoutExerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}workout_exercise_id'],
      )!,
      intervalIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_index'],
      )!,
      speedKmh: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}speed_kmh'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      )!,
      durationUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}duration_unit'],
      )!,
    );
  }

  @override
  $SprintIntervalTargetsTable createAlias(String alias) {
    return $SprintIntervalTargetsTable(attachedDatabase, alias);
  }
}

class SprintIntervalTarget extends DataClass
    implements Insertable<SprintIntervalTarget> {
  final int id;
  final int workoutExerciseId;
  final int intervalIndex;
  final double speedKmh;
  final int durationSeconds;
  final String durationUnit;
  const SprintIntervalTarget({
    required this.id,
    required this.workoutExerciseId,
    required this.intervalIndex,
    required this.speedKmh,
    required this.durationSeconds,
    required this.durationUnit,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['workout_exercise_id'] = Variable<int>(workoutExerciseId);
    map['interval_index'] = Variable<int>(intervalIndex);
    map['speed_kmh'] = Variable<double>(speedKmh);
    map['duration_seconds'] = Variable<int>(durationSeconds);
    map['duration_unit'] = Variable<String>(durationUnit);
    return map;
  }

  SprintIntervalTargetsCompanion toCompanion(bool nullToAbsent) {
    return SprintIntervalTargetsCompanion(
      id: Value(id),
      workoutExerciseId: Value(workoutExerciseId),
      intervalIndex: Value(intervalIndex),
      speedKmh: Value(speedKmh),
      durationSeconds: Value(durationSeconds),
      durationUnit: Value(durationUnit),
    );
  }

  factory SprintIntervalTarget.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SprintIntervalTarget(
      id: serializer.fromJson<int>(json['id']),
      workoutExerciseId: serializer.fromJson<int>(json['workoutExerciseId']),
      intervalIndex: serializer.fromJson<int>(json['intervalIndex']),
      speedKmh: serializer.fromJson<double>(json['speedKmh']),
      durationSeconds: serializer.fromJson<int>(json['durationSeconds']),
      durationUnit: serializer.fromJson<String>(json['durationUnit']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'workoutExerciseId': serializer.toJson<int>(workoutExerciseId),
      'intervalIndex': serializer.toJson<int>(intervalIndex),
      'speedKmh': serializer.toJson<double>(speedKmh),
      'durationSeconds': serializer.toJson<int>(durationSeconds),
      'durationUnit': serializer.toJson<String>(durationUnit),
    };
  }

  SprintIntervalTarget copyWith({
    int? id,
    int? workoutExerciseId,
    int? intervalIndex,
    double? speedKmh,
    int? durationSeconds,
    String? durationUnit,
  }) => SprintIntervalTarget(
    id: id ?? this.id,
    workoutExerciseId: workoutExerciseId ?? this.workoutExerciseId,
    intervalIndex: intervalIndex ?? this.intervalIndex,
    speedKmh: speedKmh ?? this.speedKmh,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    durationUnit: durationUnit ?? this.durationUnit,
  );
  SprintIntervalTarget copyWithCompanion(SprintIntervalTargetsCompanion data) {
    return SprintIntervalTarget(
      id: data.id.present ? data.id.value : this.id,
      workoutExerciseId: data.workoutExerciseId.present
          ? data.workoutExerciseId.value
          : this.workoutExerciseId,
      intervalIndex: data.intervalIndex.present
          ? data.intervalIndex.value
          : this.intervalIndex,
      speedKmh: data.speedKmh.present ? data.speedKmh.value : this.speedKmh,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      durationUnit: data.durationUnit.present
          ? data.durationUnit.value
          : this.durationUnit,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SprintIntervalTarget(')
          ..write('id: $id, ')
          ..write('workoutExerciseId: $workoutExerciseId, ')
          ..write('intervalIndex: $intervalIndex, ')
          ..write('speedKmh: $speedKmh, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('durationUnit: $durationUnit')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    workoutExerciseId,
    intervalIndex,
    speedKmh,
    durationSeconds,
    durationUnit,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SprintIntervalTarget &&
          other.id == this.id &&
          other.workoutExerciseId == this.workoutExerciseId &&
          other.intervalIndex == this.intervalIndex &&
          other.speedKmh == this.speedKmh &&
          other.durationSeconds == this.durationSeconds &&
          other.durationUnit == this.durationUnit);
}

class SprintIntervalTargetsCompanion
    extends UpdateCompanion<SprintIntervalTarget> {
  final Value<int> id;
  final Value<int> workoutExerciseId;
  final Value<int> intervalIndex;
  final Value<double> speedKmh;
  final Value<int> durationSeconds;
  final Value<String> durationUnit;
  const SprintIntervalTargetsCompanion({
    this.id = const Value.absent(),
    this.workoutExerciseId = const Value.absent(),
    this.intervalIndex = const Value.absent(),
    this.speedKmh = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.durationUnit = const Value.absent(),
  });
  SprintIntervalTargetsCompanion.insert({
    this.id = const Value.absent(),
    required int workoutExerciseId,
    required int intervalIndex,
    required double speedKmh,
    required int durationSeconds,
    required String durationUnit,
  }) : workoutExerciseId = Value(workoutExerciseId),
       intervalIndex = Value(intervalIndex),
       speedKmh = Value(speedKmh),
       durationSeconds = Value(durationSeconds),
       durationUnit = Value(durationUnit);
  static Insertable<SprintIntervalTarget> custom({
    Expression<int>? id,
    Expression<int>? workoutExerciseId,
    Expression<int>? intervalIndex,
    Expression<double>? speedKmh,
    Expression<int>? durationSeconds,
    Expression<String>? durationUnit,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (workoutExerciseId != null) 'workout_exercise_id': workoutExerciseId,
      if (intervalIndex != null) 'interval_index': intervalIndex,
      if (speedKmh != null) 'speed_kmh': speedKmh,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (durationUnit != null) 'duration_unit': durationUnit,
    });
  }

  SprintIntervalTargetsCompanion copyWith({
    Value<int>? id,
    Value<int>? workoutExerciseId,
    Value<int>? intervalIndex,
    Value<double>? speedKmh,
    Value<int>? durationSeconds,
    Value<String>? durationUnit,
  }) {
    return SprintIntervalTargetsCompanion(
      id: id ?? this.id,
      workoutExerciseId: workoutExerciseId ?? this.workoutExerciseId,
      intervalIndex: intervalIndex ?? this.intervalIndex,
      speedKmh: speedKmh ?? this.speedKmh,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      durationUnit: durationUnit ?? this.durationUnit,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (workoutExerciseId.present) {
      map['workout_exercise_id'] = Variable<int>(workoutExerciseId.value);
    }
    if (intervalIndex.present) {
      map['interval_index'] = Variable<int>(intervalIndex.value);
    }
    if (speedKmh.present) {
      map['speed_kmh'] = Variable<double>(speedKmh.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (durationUnit.present) {
      map['duration_unit'] = Variable<String>(durationUnit.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SprintIntervalTargetsCompanion(')
          ..write('id: $id, ')
          ..write('workoutExerciseId: $workoutExerciseId, ')
          ..write('intervalIndex: $intervalIndex, ')
          ..write('speedKmh: $speedKmh, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('durationUnit: $durationUnit')
          ..write(')'))
        .toString();
  }
}

class $WorkoutSetTargetsTable extends WorkoutSetTargets
    with TableInfo<$WorkoutSetTargetsTable, WorkoutSetTarget> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSetTargetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _workoutExerciseIdMeta = const VerificationMeta(
    'workoutExerciseId',
  );
  @override
  late final GeneratedColumn<int> workoutExerciseId = GeneratedColumn<int>(
    'workout_exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_exercises (id)',
    ),
  );
  static const VerificationMeta _setIndexMeta = const VerificationMeta(
    'setIndex',
  );
  @override
  late final GeneratedColumn<int> setIndex = GeneratedColumn<int>(
    'set_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isWarmupMeta = const VerificationMeta(
    'isWarmup',
  );
  @override
  late final GeneratedColumn<bool> isWarmup = GeneratedColumn<bool>(
    'is_warmup',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_warmup" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isDropMeta = const VerificationMeta('isDrop');
  @override
  late final GeneratedColumn<bool> isDrop = GeneratedColumn<bool>(
    'is_drop',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_drop" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _dropPercentMeta = const VerificationMeta(
    'dropPercent',
  );
  @override
  late final GeneratedColumn<double> dropPercent = GeneratedColumn<double>(
    'drop_percent',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repsMaxMeta = const VerificationMeta(
    'repsMax',
  );
  @override
  late final GeneratedColumn<int> repsMax = GeneratedColumn<int>(
    'reps_max',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    workoutExerciseId,
    setIndex,
    isWarmup,
    isDrop,
    dropPercent,
    weightKg,
    reps,
    repsMax,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_set_targets';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutSetTarget> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('workout_exercise_id')) {
      context.handle(
        _workoutExerciseIdMeta,
        workoutExerciseId.isAcceptableOrUnknown(
          data['workout_exercise_id']!,
          _workoutExerciseIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workoutExerciseIdMeta);
    }
    if (data.containsKey('set_index')) {
      context.handle(
        _setIndexMeta,
        setIndex.isAcceptableOrUnknown(data['set_index']!, _setIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_setIndexMeta);
    }
    if (data.containsKey('is_warmup')) {
      context.handle(
        _isWarmupMeta,
        isWarmup.isAcceptableOrUnknown(data['is_warmup']!, _isWarmupMeta),
      );
    }
    if (data.containsKey('is_drop')) {
      context.handle(
        _isDropMeta,
        isDrop.isAcceptableOrUnknown(data['is_drop']!, _isDropMeta),
      );
    }
    if (data.containsKey('drop_percent')) {
      context.handle(
        _dropPercentMeta,
        dropPercent.isAcceptableOrUnknown(
          data['drop_percent']!,
          _dropPercentMeta,
        ),
      );
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    } else if (isInserting) {
      context.missing(_repsMeta);
    }
    if (data.containsKey('reps_max')) {
      context.handle(
        _repsMaxMeta,
        repsMax.isAcceptableOrUnknown(data['reps_max']!, _repsMaxMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {workoutExerciseId, setIndex},
  ];
  @override
  WorkoutSetTarget map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSetTarget(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      workoutExerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}workout_exercise_id'],
      )!,
      setIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}set_index'],
      )!,
      isWarmup: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_warmup'],
      )!,
      isDrop: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_drop'],
      )!,
      dropPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}drop_percent'],
      ),
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      ),
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      )!,
      repsMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps_max'],
      ),
    );
  }

  @override
  $WorkoutSetTargetsTable createAlias(String alias) {
    return $WorkoutSetTargetsTable(attachedDatabase, alias);
  }
}

class WorkoutSetTarget extends DataClass
    implements Insertable<WorkoutSetTarget> {
  final int id;
  final int workoutExerciseId;
  final int setIndex;
  final bool isWarmup;

  /// A drop set: straight after the set before it, with no rest.
  final bool isDrop;

  /// A drop's weight as a share (%) of the set it drops from. Null uses
  /// [weightKg].
  final double? dropPercent;
  final double? weightKg;
  final int reps;
  final int? repsMax;
  const WorkoutSetTarget({
    required this.id,
    required this.workoutExerciseId,
    required this.setIndex,
    required this.isWarmup,
    required this.isDrop,
    this.dropPercent,
    this.weightKg,
    required this.reps,
    this.repsMax,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['workout_exercise_id'] = Variable<int>(workoutExerciseId);
    map['set_index'] = Variable<int>(setIndex);
    map['is_warmup'] = Variable<bool>(isWarmup);
    map['is_drop'] = Variable<bool>(isDrop);
    if (!nullToAbsent || dropPercent != null) {
      map['drop_percent'] = Variable<double>(dropPercent);
    }
    if (!nullToAbsent || weightKg != null) {
      map['weight_kg'] = Variable<double>(weightKg);
    }
    map['reps'] = Variable<int>(reps);
    if (!nullToAbsent || repsMax != null) {
      map['reps_max'] = Variable<int>(repsMax);
    }
    return map;
  }

  WorkoutSetTargetsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSetTargetsCompanion(
      id: Value(id),
      workoutExerciseId: Value(workoutExerciseId),
      setIndex: Value(setIndex),
      isWarmup: Value(isWarmup),
      isDrop: Value(isDrop),
      dropPercent: dropPercent == null && nullToAbsent
          ? const Value.absent()
          : Value(dropPercent),
      weightKg: weightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(weightKg),
      reps: Value(reps),
      repsMax: repsMax == null && nullToAbsent
          ? const Value.absent()
          : Value(repsMax),
    );
  }

  factory WorkoutSetTarget.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSetTarget(
      id: serializer.fromJson<int>(json['id']),
      workoutExerciseId: serializer.fromJson<int>(json['workoutExerciseId']),
      setIndex: serializer.fromJson<int>(json['setIndex']),
      isWarmup: serializer.fromJson<bool>(json['isWarmup']),
      isDrop: serializer.fromJson<bool>(json['isDrop']),
      dropPercent: serializer.fromJson<double?>(json['dropPercent']),
      weightKg: serializer.fromJson<double?>(json['weightKg']),
      reps: serializer.fromJson<int>(json['reps']),
      repsMax: serializer.fromJson<int?>(json['repsMax']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'workoutExerciseId': serializer.toJson<int>(workoutExerciseId),
      'setIndex': serializer.toJson<int>(setIndex),
      'isWarmup': serializer.toJson<bool>(isWarmup),
      'isDrop': serializer.toJson<bool>(isDrop),
      'dropPercent': serializer.toJson<double?>(dropPercent),
      'weightKg': serializer.toJson<double?>(weightKg),
      'reps': serializer.toJson<int>(reps),
      'repsMax': serializer.toJson<int?>(repsMax),
    };
  }

  WorkoutSetTarget copyWith({
    int? id,
    int? workoutExerciseId,
    int? setIndex,
    bool? isWarmup,
    bool? isDrop,
    Value<double?> dropPercent = const Value.absent(),
    Value<double?> weightKg = const Value.absent(),
    int? reps,
    Value<int?> repsMax = const Value.absent(),
  }) => WorkoutSetTarget(
    id: id ?? this.id,
    workoutExerciseId: workoutExerciseId ?? this.workoutExerciseId,
    setIndex: setIndex ?? this.setIndex,
    isWarmup: isWarmup ?? this.isWarmup,
    isDrop: isDrop ?? this.isDrop,
    dropPercent: dropPercent.present ? dropPercent.value : this.dropPercent,
    weightKg: weightKg.present ? weightKg.value : this.weightKg,
    reps: reps ?? this.reps,
    repsMax: repsMax.present ? repsMax.value : this.repsMax,
  );
  WorkoutSetTarget copyWithCompanion(WorkoutSetTargetsCompanion data) {
    return WorkoutSetTarget(
      id: data.id.present ? data.id.value : this.id,
      workoutExerciseId: data.workoutExerciseId.present
          ? data.workoutExerciseId.value
          : this.workoutExerciseId,
      setIndex: data.setIndex.present ? data.setIndex.value : this.setIndex,
      isWarmup: data.isWarmup.present ? data.isWarmup.value : this.isWarmup,
      isDrop: data.isDrop.present ? data.isDrop.value : this.isDrop,
      dropPercent: data.dropPercent.present
          ? data.dropPercent.value
          : this.dropPercent,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      reps: data.reps.present ? data.reps.value : this.reps,
      repsMax: data.repsMax.present ? data.repsMax.value : this.repsMax,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSetTarget(')
          ..write('id: $id, ')
          ..write('workoutExerciseId: $workoutExerciseId, ')
          ..write('setIndex: $setIndex, ')
          ..write('isWarmup: $isWarmup, ')
          ..write('isDrop: $isDrop, ')
          ..write('dropPercent: $dropPercent, ')
          ..write('weightKg: $weightKg, ')
          ..write('reps: $reps, ')
          ..write('repsMax: $repsMax')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    workoutExerciseId,
    setIndex,
    isWarmup,
    isDrop,
    dropPercent,
    weightKg,
    reps,
    repsMax,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSetTarget &&
          other.id == this.id &&
          other.workoutExerciseId == this.workoutExerciseId &&
          other.setIndex == this.setIndex &&
          other.isWarmup == this.isWarmup &&
          other.isDrop == this.isDrop &&
          other.dropPercent == this.dropPercent &&
          other.weightKg == this.weightKg &&
          other.reps == this.reps &&
          other.repsMax == this.repsMax);
}

class WorkoutSetTargetsCompanion extends UpdateCompanion<WorkoutSetTarget> {
  final Value<int> id;
  final Value<int> workoutExerciseId;
  final Value<int> setIndex;
  final Value<bool> isWarmup;
  final Value<bool> isDrop;
  final Value<double?> dropPercent;
  final Value<double?> weightKg;
  final Value<int> reps;
  final Value<int?> repsMax;
  const WorkoutSetTargetsCompanion({
    this.id = const Value.absent(),
    this.workoutExerciseId = const Value.absent(),
    this.setIndex = const Value.absent(),
    this.isWarmup = const Value.absent(),
    this.isDrop = const Value.absent(),
    this.dropPercent = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.reps = const Value.absent(),
    this.repsMax = const Value.absent(),
  });
  WorkoutSetTargetsCompanion.insert({
    this.id = const Value.absent(),
    required int workoutExerciseId,
    required int setIndex,
    this.isWarmup = const Value.absent(),
    this.isDrop = const Value.absent(),
    this.dropPercent = const Value.absent(),
    this.weightKg = const Value.absent(),
    required int reps,
    this.repsMax = const Value.absent(),
  }) : workoutExerciseId = Value(workoutExerciseId),
       setIndex = Value(setIndex),
       reps = Value(reps);
  static Insertable<WorkoutSetTarget> custom({
    Expression<int>? id,
    Expression<int>? workoutExerciseId,
    Expression<int>? setIndex,
    Expression<bool>? isWarmup,
    Expression<bool>? isDrop,
    Expression<double>? dropPercent,
    Expression<double>? weightKg,
    Expression<int>? reps,
    Expression<int>? repsMax,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (workoutExerciseId != null) 'workout_exercise_id': workoutExerciseId,
      if (setIndex != null) 'set_index': setIndex,
      if (isWarmup != null) 'is_warmup': isWarmup,
      if (isDrop != null) 'is_drop': isDrop,
      if (dropPercent != null) 'drop_percent': dropPercent,
      if (weightKg != null) 'weight_kg': weightKg,
      if (reps != null) 'reps': reps,
      if (repsMax != null) 'reps_max': repsMax,
    });
  }

  WorkoutSetTargetsCompanion copyWith({
    Value<int>? id,
    Value<int>? workoutExerciseId,
    Value<int>? setIndex,
    Value<bool>? isWarmup,
    Value<bool>? isDrop,
    Value<double?>? dropPercent,
    Value<double?>? weightKg,
    Value<int>? reps,
    Value<int?>? repsMax,
  }) {
    return WorkoutSetTargetsCompanion(
      id: id ?? this.id,
      workoutExerciseId: workoutExerciseId ?? this.workoutExerciseId,
      setIndex: setIndex ?? this.setIndex,
      isWarmup: isWarmup ?? this.isWarmup,
      isDrop: isDrop ?? this.isDrop,
      dropPercent: dropPercent ?? this.dropPercent,
      weightKg: weightKg ?? this.weightKg,
      reps: reps ?? this.reps,
      repsMax: repsMax ?? this.repsMax,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (workoutExerciseId.present) {
      map['workout_exercise_id'] = Variable<int>(workoutExerciseId.value);
    }
    if (setIndex.present) {
      map['set_index'] = Variable<int>(setIndex.value);
    }
    if (isWarmup.present) {
      map['is_warmup'] = Variable<bool>(isWarmup.value);
    }
    if (isDrop.present) {
      map['is_drop'] = Variable<bool>(isDrop.value);
    }
    if (dropPercent.present) {
      map['drop_percent'] = Variable<double>(dropPercent.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (repsMax.present) {
      map['reps_max'] = Variable<int>(repsMax.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSetTargetsCompanion(')
          ..write('id: $id, ')
          ..write('workoutExerciseId: $workoutExerciseId, ')
          ..write('setIndex: $setIndex, ')
          ..write('isWarmup: $isWarmup, ')
          ..write('isDrop: $isDrop, ')
          ..write('dropPercent: $dropPercent, ')
          ..write('weightKg: $weightKg, ')
          ..write('reps: $reps, ')
          ..write('repsMax: $repsMax')
          ..write(')'))
        .toString();
  }
}

class $DayPicksTable extends DayPicks with TableInfo<$DayPicksTable, DayPick> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DayPicksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<int> routineId = GeneratedColumn<int>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES routines (id)',
    ),
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workoutIdMeta = const VerificationMeta(
    'workoutId',
  );
  @override
  late final GeneratedColumn<int> workoutId = GeneratedColumn<int>(
    'workout_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workouts (id)',
    ),
  );
  static const VerificationMeta _isRestMeta = const VerificationMeta('isRest');
  @override
  late final GeneratedColumn<bool> isRest = GeneratedColumn<bool>(
    'is_rest',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_rest" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _movedFromMeta = const VerificationMeta(
    'movedFrom',
  );
  @override
  late final GeneratedColumn<String> movedFrom = GeneratedColumn<String>(
    'moved_from',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    routineId,
    day,
    workoutId,
    isRest,
    movedFrom,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_picks';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayPick> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('workout_id')) {
      context.handle(
        _workoutIdMeta,
        workoutId.isAcceptableOrUnknown(data['workout_id']!, _workoutIdMeta),
      );
    }
    if (data.containsKey('is_rest')) {
      context.handle(
        _isRestMeta,
        isRest.isAcceptableOrUnknown(data['is_rest']!, _isRestMeta),
      );
    }
    if (data.containsKey('moved_from')) {
      context.handle(
        _movedFromMeta,
        movedFrom.isAcceptableOrUnknown(data['moved_from']!, _movedFromMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {routineId, day};
  @override
  DayPick map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayPick(
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}routine_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      workoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}workout_id'],
      ),
      isRest: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_rest'],
      )!,
      movedFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}moved_from'],
      ),
    );
  }

  @override
  $DayPicksTable createAlias(String alias) {
    return $DayPicksTable(attachedDatabase, alias);
  }
}

class DayPick extends DataClass implements Insertable<DayPick> {
  final int routineId;
  final String day;

  /// The workout done that day instead of the planned one. Null when
  /// [isRest] turns the day into rest.
  final int? workoutId;
  final bool isRest;

  /// The date (YYYY-MM-DD) whose workout was moved here, for "From
  /// Thursday" labels. Null for a plain swap. The origin day keeps a rest
  /// row.
  final String? movedFrom;
  const DayPick({
    required this.routineId,
    required this.day,
    this.workoutId,
    required this.isRest,
    this.movedFrom,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['routine_id'] = Variable<int>(routineId);
    map['day'] = Variable<String>(day);
    if (!nullToAbsent || workoutId != null) {
      map['workout_id'] = Variable<int>(workoutId);
    }
    map['is_rest'] = Variable<bool>(isRest);
    if (!nullToAbsent || movedFrom != null) {
      map['moved_from'] = Variable<String>(movedFrom);
    }
    return map;
  }

  DayPicksCompanion toCompanion(bool nullToAbsent) {
    return DayPicksCompanion(
      routineId: Value(routineId),
      day: Value(day),
      workoutId: workoutId == null && nullToAbsent
          ? const Value.absent()
          : Value(workoutId),
      isRest: Value(isRest),
      movedFrom: movedFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(movedFrom),
    );
  }

  factory DayPick.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayPick(
      routineId: serializer.fromJson<int>(json['routineId']),
      day: serializer.fromJson<String>(json['day']),
      workoutId: serializer.fromJson<int?>(json['workoutId']),
      isRest: serializer.fromJson<bool>(json['isRest']),
      movedFrom: serializer.fromJson<String?>(json['movedFrom']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'routineId': serializer.toJson<int>(routineId),
      'day': serializer.toJson<String>(day),
      'workoutId': serializer.toJson<int?>(workoutId),
      'isRest': serializer.toJson<bool>(isRest),
      'movedFrom': serializer.toJson<String?>(movedFrom),
    };
  }

  DayPick copyWith({
    int? routineId,
    String? day,
    Value<int?> workoutId = const Value.absent(),
    bool? isRest,
    Value<String?> movedFrom = const Value.absent(),
  }) => DayPick(
    routineId: routineId ?? this.routineId,
    day: day ?? this.day,
    workoutId: workoutId.present ? workoutId.value : this.workoutId,
    isRest: isRest ?? this.isRest,
    movedFrom: movedFrom.present ? movedFrom.value : this.movedFrom,
  );
  DayPick copyWithCompanion(DayPicksCompanion data) {
    return DayPick(
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      day: data.day.present ? data.day.value : this.day,
      workoutId: data.workoutId.present ? data.workoutId.value : this.workoutId,
      isRest: data.isRest.present ? data.isRest.value : this.isRest,
      movedFrom: data.movedFrom.present ? data.movedFrom.value : this.movedFrom,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayPick(')
          ..write('routineId: $routineId, ')
          ..write('day: $day, ')
          ..write('workoutId: $workoutId, ')
          ..write('isRest: $isRest, ')
          ..write('movedFrom: $movedFrom')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(routineId, day, workoutId, isRest, movedFrom);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayPick &&
          other.routineId == this.routineId &&
          other.day == this.day &&
          other.workoutId == this.workoutId &&
          other.isRest == this.isRest &&
          other.movedFrom == this.movedFrom);
}

class DayPicksCompanion extends UpdateCompanion<DayPick> {
  final Value<int> routineId;
  final Value<String> day;
  final Value<int?> workoutId;
  final Value<bool> isRest;
  final Value<String?> movedFrom;
  final Value<int> rowid;
  const DayPicksCompanion({
    this.routineId = const Value.absent(),
    this.day = const Value.absent(),
    this.workoutId = const Value.absent(),
    this.isRest = const Value.absent(),
    this.movedFrom = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DayPicksCompanion.insert({
    required int routineId,
    required String day,
    this.workoutId = const Value.absent(),
    this.isRest = const Value.absent(),
    this.movedFrom = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : routineId = Value(routineId),
       day = Value(day);
  static Insertable<DayPick> custom({
    Expression<int>? routineId,
    Expression<String>? day,
    Expression<int>? workoutId,
    Expression<bool>? isRest,
    Expression<String>? movedFrom,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (routineId != null) 'routine_id': routineId,
      if (day != null) 'day': day,
      if (workoutId != null) 'workout_id': workoutId,
      if (isRest != null) 'is_rest': isRest,
      if (movedFrom != null) 'moved_from': movedFrom,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DayPicksCompanion copyWith({
    Value<int>? routineId,
    Value<String>? day,
    Value<int?>? workoutId,
    Value<bool>? isRest,
    Value<String?>? movedFrom,
    Value<int>? rowid,
  }) {
    return DayPicksCompanion(
      routineId: routineId ?? this.routineId,
      day: day ?? this.day,
      workoutId: workoutId ?? this.workoutId,
      isRest: isRest ?? this.isRest,
      movedFrom: movedFrom ?? this.movedFrom,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (routineId.present) {
      map['routine_id'] = Variable<int>(routineId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (workoutId.present) {
      map['workout_id'] = Variable<int>(workoutId.value);
    }
    if (isRest.present) {
      map['is_rest'] = Variable<bool>(isRest.value);
    }
    if (movedFrom.present) {
      map['moved_from'] = Variable<String>(movedFrom.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayPicksCompanion(')
          ..write('routineId: $routineId, ')
          ..write('day: $day, ')
          ..write('workoutId: $workoutId, ')
          ..write('isRest: $isRest, ')
          ..write('movedFrom: $movedFrom, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomExercisesTable extends CustomExercises
    with TableInfo<$CustomExercisesTable, CustomExercise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _storageKeyMeta = const VerificationMeta(
    'storageKey',
  );
  @override
  late final GeneratedColumn<String> storageKey = GeneratedColumn<String>(
    'storage_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _muscleGroupMeta = const VerificationMeta(
    'muscleGroup',
  );
  @override
  late final GeneratedColumn<String> muscleGroup = GeneratedColumn<String>(
    'muscle_group',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _equipmentMeta = const VerificationMeta(
    'equipment',
  );
  @override
  late final GeneratedColumn<String> equipment = GeneratedColumn<String>(
    'equipment',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('strength'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    storageKey,
    name,
    muscleGroup,
    equipment,
    kind,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomExercise> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('storage_key')) {
      context.handle(
        _storageKeyMeta,
        storageKey.isAcceptableOrUnknown(data['storage_key']!, _storageKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_storageKeyMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('muscle_group')) {
      context.handle(
        _muscleGroupMeta,
        muscleGroup.isAcceptableOrUnknown(
          data['muscle_group']!,
          _muscleGroupMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_muscleGroupMeta);
    }
    if (data.containsKey('equipment')) {
      context.handle(
        _equipmentMeta,
        equipment.isAcceptableOrUnknown(data['equipment']!, _equipmentMeta),
      );
    } else if (isInserting) {
      context.missing(_equipmentMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {storageKey};
  @override
  CustomExercise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomExercise(
      storageKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}storage_key'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      muscleGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}muscle_group'],
      )!,
      equipment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}equipment'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
    );
  }

  @override
  $CustomExercisesTable createAlias(String alias) {
    return $CustomExercisesTable(attachedDatabase, alias);
  }
}

class CustomExercise extends DataClass implements Insertable<CustomExercise> {
  final String storageKey;
  final String name;
  final String muscleGroup;
  final String equipment;
  final String kind;
  const CustomExercise({
    required this.storageKey,
    required this.name,
    required this.muscleGroup,
    required this.equipment,
    required this.kind,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['storage_key'] = Variable<String>(storageKey);
    map['name'] = Variable<String>(name);
    map['muscle_group'] = Variable<String>(muscleGroup);
    map['equipment'] = Variable<String>(equipment);
    map['kind'] = Variable<String>(kind);
    return map;
  }

  CustomExercisesCompanion toCompanion(bool nullToAbsent) {
    return CustomExercisesCompanion(
      storageKey: Value(storageKey),
      name: Value(name),
      muscleGroup: Value(muscleGroup),
      equipment: Value(equipment),
      kind: Value(kind),
    );
  }

  factory CustomExercise.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomExercise(
      storageKey: serializer.fromJson<String>(json['storageKey']),
      name: serializer.fromJson<String>(json['name']),
      muscleGroup: serializer.fromJson<String>(json['muscleGroup']),
      equipment: serializer.fromJson<String>(json['equipment']),
      kind: serializer.fromJson<String>(json['kind']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'storageKey': serializer.toJson<String>(storageKey),
      'name': serializer.toJson<String>(name),
      'muscleGroup': serializer.toJson<String>(muscleGroup),
      'equipment': serializer.toJson<String>(equipment),
      'kind': serializer.toJson<String>(kind),
    };
  }

  CustomExercise copyWith({
    String? storageKey,
    String? name,
    String? muscleGroup,
    String? equipment,
    String? kind,
  }) => CustomExercise(
    storageKey: storageKey ?? this.storageKey,
    name: name ?? this.name,
    muscleGroup: muscleGroup ?? this.muscleGroup,
    equipment: equipment ?? this.equipment,
    kind: kind ?? this.kind,
  );
  CustomExercise copyWithCompanion(CustomExercisesCompanion data) {
    return CustomExercise(
      storageKey: data.storageKey.present
          ? data.storageKey.value
          : this.storageKey,
      name: data.name.present ? data.name.value : this.name,
      muscleGroup: data.muscleGroup.present
          ? data.muscleGroup.value
          : this.muscleGroup,
      equipment: data.equipment.present ? data.equipment.value : this.equipment,
      kind: data.kind.present ? data.kind.value : this.kind,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomExercise(')
          ..write('storageKey: $storageKey, ')
          ..write('name: $name, ')
          ..write('muscleGroup: $muscleGroup, ')
          ..write('equipment: $equipment, ')
          ..write('kind: $kind')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(storageKey, name, muscleGroup, equipment, kind);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomExercise &&
          other.storageKey == this.storageKey &&
          other.name == this.name &&
          other.muscleGroup == this.muscleGroup &&
          other.equipment == this.equipment &&
          other.kind == this.kind);
}

class CustomExercisesCompanion extends UpdateCompanion<CustomExercise> {
  final Value<String> storageKey;
  final Value<String> name;
  final Value<String> muscleGroup;
  final Value<String> equipment;
  final Value<String> kind;
  final Value<int> rowid;
  const CustomExercisesCompanion({
    this.storageKey = const Value.absent(),
    this.name = const Value.absent(),
    this.muscleGroup = const Value.absent(),
    this.equipment = const Value.absent(),
    this.kind = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomExercisesCompanion.insert({
    required String storageKey,
    required String name,
    required String muscleGroup,
    required String equipment,
    this.kind = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : storageKey = Value(storageKey),
       name = Value(name),
       muscleGroup = Value(muscleGroup),
       equipment = Value(equipment);
  static Insertable<CustomExercise> custom({
    Expression<String>? storageKey,
    Expression<String>? name,
    Expression<String>? muscleGroup,
    Expression<String>? equipment,
    Expression<String>? kind,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (storageKey != null) 'storage_key': storageKey,
      if (name != null) 'name': name,
      if (muscleGroup != null) 'muscle_group': muscleGroup,
      if (equipment != null) 'equipment': equipment,
      if (kind != null) 'kind': kind,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomExercisesCompanion copyWith({
    Value<String>? storageKey,
    Value<String>? name,
    Value<String>? muscleGroup,
    Value<String>? equipment,
    Value<String>? kind,
    Value<int>? rowid,
  }) {
    return CustomExercisesCompanion(
      storageKey: storageKey ?? this.storageKey,
      name: name ?? this.name,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      equipment: equipment ?? this.equipment,
      kind: kind ?? this.kind,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (storageKey.present) {
      map['storage_key'] = Variable<String>(storageKey.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (muscleGroup.present) {
      map['muscle_group'] = Variable<String>(muscleGroup.value);
    }
    if (equipment.present) {
      map['equipment'] = Variable<String>(equipment.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomExercisesCompanion(')
          ..write('storageKey: $storageKey, ')
          ..write('name: $name, ')
          ..write('muscleGroup: $muscleGroup, ')
          ..write('equipment: $equipment, ')
          ..write('kind: $kind, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScheduleAdjustmentsTable extends ScheduleAdjustments
    with TableInfo<$ScheduleAdjustmentsTable, ScheduleAdjustment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScheduleAdjustmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<int> routineId = GeneratedColumn<int>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES routines (id)',
    ),
  );
  static const VerificationMeta _fromDayMeta = const VerificationMeta(
    'fromDay',
  );
  @override
  late final GeneratedColumn<String> fromDay = GeneratedColumn<String>(
    'from_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shiftDaysMeta = const VerificationMeta(
    'shiftDays',
  );
  @override
  late final GeneratedColumn<int> shiftDays = GeneratedColumn<int>(
    'shift_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    routineId,
    fromDay,
    shiftDays,
    kind,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'schedule_adjustments';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScheduleAdjustment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('from_day')) {
      context.handle(
        _fromDayMeta,
        fromDay.isAcceptableOrUnknown(data['from_day']!, _fromDayMeta),
      );
    } else if (isInserting) {
      context.missing(_fromDayMeta);
    }
    if (data.containsKey('shift_days')) {
      context.handle(
        _shiftDaysMeta,
        shiftDays.isAcceptableOrUnknown(data['shift_days']!, _shiftDaysMeta),
      );
    } else if (isInserting) {
      context.missing(_shiftDaysMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ScheduleAdjustment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScheduleAdjustment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}routine_id'],
      )!,
      fromDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_day'],
      )!,
      shiftDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shift_days'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
    );
  }

  @override
  $ScheduleAdjustmentsTable createAlias(String alias) {
    return $ScheduleAdjustmentsTable(attachedDatabase, alias);
  }
}

class ScheduleAdjustment extends DataClass
    implements Insertable<ScheduleAdjustment> {
  final int id;
  final int routineId;

  /// First real day the answer applies to, as YYYY-MM-DD.
  final String fromDay;

  /// Days the calendar moves forward. A skip stores zero.
  final int shiftDays;

  /// `shift` or `skip`.
  final String kind;
  const ScheduleAdjustment({
    required this.id,
    required this.routineId,
    required this.fromDay,
    required this.shiftDays,
    required this.kind,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['routine_id'] = Variable<int>(routineId);
    map['from_day'] = Variable<String>(fromDay);
    map['shift_days'] = Variable<int>(shiftDays);
    map['kind'] = Variable<String>(kind);
    return map;
  }

  ScheduleAdjustmentsCompanion toCompanion(bool nullToAbsent) {
    return ScheduleAdjustmentsCompanion(
      id: Value(id),
      routineId: Value(routineId),
      fromDay: Value(fromDay),
      shiftDays: Value(shiftDays),
      kind: Value(kind),
    );
  }

  factory ScheduleAdjustment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScheduleAdjustment(
      id: serializer.fromJson<int>(json['id']),
      routineId: serializer.fromJson<int>(json['routineId']),
      fromDay: serializer.fromJson<String>(json['fromDay']),
      shiftDays: serializer.fromJson<int>(json['shiftDays']),
      kind: serializer.fromJson<String>(json['kind']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'routineId': serializer.toJson<int>(routineId),
      'fromDay': serializer.toJson<String>(fromDay),
      'shiftDays': serializer.toJson<int>(shiftDays),
      'kind': serializer.toJson<String>(kind),
    };
  }

  ScheduleAdjustment copyWith({
    int? id,
    int? routineId,
    String? fromDay,
    int? shiftDays,
    String? kind,
  }) => ScheduleAdjustment(
    id: id ?? this.id,
    routineId: routineId ?? this.routineId,
    fromDay: fromDay ?? this.fromDay,
    shiftDays: shiftDays ?? this.shiftDays,
    kind: kind ?? this.kind,
  );
  ScheduleAdjustment copyWithCompanion(ScheduleAdjustmentsCompanion data) {
    return ScheduleAdjustment(
      id: data.id.present ? data.id.value : this.id,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      fromDay: data.fromDay.present ? data.fromDay.value : this.fromDay,
      shiftDays: data.shiftDays.present ? data.shiftDays.value : this.shiftDays,
      kind: data.kind.present ? data.kind.value : this.kind,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleAdjustment(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('fromDay: $fromDay, ')
          ..write('shiftDays: $shiftDays, ')
          ..write('kind: $kind')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, routineId, fromDay, shiftDays, kind);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScheduleAdjustment &&
          other.id == this.id &&
          other.routineId == this.routineId &&
          other.fromDay == this.fromDay &&
          other.shiftDays == this.shiftDays &&
          other.kind == this.kind);
}

class ScheduleAdjustmentsCompanion extends UpdateCompanion<ScheduleAdjustment> {
  final Value<int> id;
  final Value<int> routineId;
  final Value<String> fromDay;
  final Value<int> shiftDays;
  final Value<String> kind;
  const ScheduleAdjustmentsCompanion({
    this.id = const Value.absent(),
    this.routineId = const Value.absent(),
    this.fromDay = const Value.absent(),
    this.shiftDays = const Value.absent(),
    this.kind = const Value.absent(),
  });
  ScheduleAdjustmentsCompanion.insert({
    this.id = const Value.absent(),
    required int routineId,
    required String fromDay,
    required int shiftDays,
    required String kind,
  }) : routineId = Value(routineId),
       fromDay = Value(fromDay),
       shiftDays = Value(shiftDays),
       kind = Value(kind);
  static Insertable<ScheduleAdjustment> custom({
    Expression<int>? id,
    Expression<int>? routineId,
    Expression<String>? fromDay,
    Expression<int>? shiftDays,
    Expression<String>? kind,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routineId != null) 'routine_id': routineId,
      if (fromDay != null) 'from_day': fromDay,
      if (shiftDays != null) 'shift_days': shiftDays,
      if (kind != null) 'kind': kind,
    });
  }

  ScheduleAdjustmentsCompanion copyWith({
    Value<int>? id,
    Value<int>? routineId,
    Value<String>? fromDay,
    Value<int>? shiftDays,
    Value<String>? kind,
  }) {
    return ScheduleAdjustmentsCompanion(
      id: id ?? this.id,
      routineId: routineId ?? this.routineId,
      fromDay: fromDay ?? this.fromDay,
      shiftDays: shiftDays ?? this.shiftDays,
      kind: kind ?? this.kind,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<int>(routineId.value);
    }
    if (fromDay.present) {
      map['from_day'] = Variable<String>(fromDay.value);
    }
    if (shiftDays.present) {
      map['shift_days'] = Variable<int>(shiftDays.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleAdjustmentsCompanion(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('fromDay: $fromDay, ')
          ..write('shiftDays: $shiftDays, ')
          ..write('kind: $kind')
          ..write(')'))
        .toString();
  }
}

class $NextAdjustmentsTable extends NextAdjustments
    with TableInfo<$NextAdjustmentsTable, NextAdjustment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NextAdjustmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<int> routineId = GeneratedColumn<int>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES routines (id)',
    ),
  );
  static const VerificationMeta _workoutIdMeta = const VerificationMeta(
    'workoutId',
  );
  @override
  late final GeneratedColumn<int> workoutId = GeneratedColumn<int>(
    'workout_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workouts (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Exercise, String> exercise =
      GeneratedColumn<String>(
        'exercise',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Exercise>($NextAdjustmentsTable.$converterexercise);
  static const VerificationMeta _afterDayMeta = const VerificationMeta(
    'afterDay',
  );
  @override
  late final GeneratedColumn<String> afterDay = GeneratedColumn<String>(
    'after_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _instancesMeta = const VerificationMeta(
    'instances',
  );
  @override
  late final GeneratedColumn<int> instances = GeneratedColumn<int>(
    'instances',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deltaKgMeta = const VerificationMeta(
    'deltaKg',
  );
  @override
  late final GeneratedColumn<double> deltaKg = GeneratedColumn<double>(
    'delta_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deltaSetsMeta = const VerificationMeta(
    'deltaSets',
  );
  @override
  late final GeneratedColumn<int> deltaSets = GeneratedColumn<int>(
    'delta_sets',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deltaRepsMeta = const VerificationMeta(
    'deltaReps',
  );
  @override
  late final GeneratedColumn<int> deltaReps = GeneratedColumn<int>(
    'delta_reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    routineId,
    workoutId,
    exercise,
    afterDay,
    instances,
    deltaKg,
    deltaSets,
    deltaReps,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'next_adjustments';
  @override
  VerificationContext validateIntegrity(
    Insertable<NextAdjustment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('workout_id')) {
      context.handle(
        _workoutIdMeta,
        workoutId.isAcceptableOrUnknown(data['workout_id']!, _workoutIdMeta),
      );
    } else if (isInserting) {
      context.missing(_workoutIdMeta);
    }
    if (data.containsKey('after_day')) {
      context.handle(
        _afterDayMeta,
        afterDay.isAcceptableOrUnknown(data['after_day']!, _afterDayMeta),
      );
    } else if (isInserting) {
      context.missing(_afterDayMeta);
    }
    if (data.containsKey('instances')) {
      context.handle(
        _instancesMeta,
        instances.isAcceptableOrUnknown(data['instances']!, _instancesMeta),
      );
    } else if (isInserting) {
      context.missing(_instancesMeta);
    }
    if (data.containsKey('delta_kg')) {
      context.handle(
        _deltaKgMeta,
        deltaKg.isAcceptableOrUnknown(data['delta_kg']!, _deltaKgMeta),
      );
    }
    if (data.containsKey('delta_sets')) {
      context.handle(
        _deltaSetsMeta,
        deltaSets.isAcceptableOrUnknown(data['delta_sets']!, _deltaSetsMeta),
      );
    }
    if (data.containsKey('delta_reps')) {
      context.handle(
        _deltaRepsMeta,
        deltaReps.isAcceptableOrUnknown(data['delta_reps']!, _deltaRepsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NextAdjustment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NextAdjustment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}routine_id'],
      )!,
      workoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}workout_id'],
      )!,
      exercise: $NextAdjustmentsTable.$converterexercise.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}exercise'],
        )!,
      ),
      afterDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}after_day'],
      )!,
      instances: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}instances'],
      )!,
      deltaKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}delta_kg'],
      )!,
      deltaSets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}delta_sets'],
      )!,
      deltaReps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}delta_reps'],
      )!,
    );
  }

  @override
  $NextAdjustmentsTable createAlias(String alias) {
    return $NextAdjustmentsTable(attachedDatabase, alias);
  }

  static TypeConverter<Exercise, String> $converterexercise =
      const ExerciseConverter();
}

class NextAdjustment extends DataClass implements Insertable<NextAdjustment> {
  final int id;
  final int routineId;
  final int workoutId;
  final Exercise exercise;

  /// Day of the session it was set after, as YYYY-MM-DD. It applies to the
  /// sessions of [workoutId] logged after that day.
  final String afterDay;

  /// How many later sessions of the workout it covers.
  final int instances;
  final double deltaKg;
  final int deltaSets;
  final int deltaReps;
  const NextAdjustment({
    required this.id,
    required this.routineId,
    required this.workoutId,
    required this.exercise,
    required this.afterDay,
    required this.instances,
    required this.deltaKg,
    required this.deltaSets,
    required this.deltaReps,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['routine_id'] = Variable<int>(routineId);
    map['workout_id'] = Variable<int>(workoutId);
    {
      map['exercise'] = Variable<String>(
        $NextAdjustmentsTable.$converterexercise.toSql(exercise),
      );
    }
    map['after_day'] = Variable<String>(afterDay);
    map['instances'] = Variable<int>(instances);
    map['delta_kg'] = Variable<double>(deltaKg);
    map['delta_sets'] = Variable<int>(deltaSets);
    map['delta_reps'] = Variable<int>(deltaReps);
    return map;
  }

  NextAdjustmentsCompanion toCompanion(bool nullToAbsent) {
    return NextAdjustmentsCompanion(
      id: Value(id),
      routineId: Value(routineId),
      workoutId: Value(workoutId),
      exercise: Value(exercise),
      afterDay: Value(afterDay),
      instances: Value(instances),
      deltaKg: Value(deltaKg),
      deltaSets: Value(deltaSets),
      deltaReps: Value(deltaReps),
    );
  }

  factory NextAdjustment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NextAdjustment(
      id: serializer.fromJson<int>(json['id']),
      routineId: serializer.fromJson<int>(json['routineId']),
      workoutId: serializer.fromJson<int>(json['workoutId']),
      exercise: serializer.fromJson<Exercise>(json['exercise']),
      afterDay: serializer.fromJson<String>(json['afterDay']),
      instances: serializer.fromJson<int>(json['instances']),
      deltaKg: serializer.fromJson<double>(json['deltaKg']),
      deltaSets: serializer.fromJson<int>(json['deltaSets']),
      deltaReps: serializer.fromJson<int>(json['deltaReps']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'routineId': serializer.toJson<int>(routineId),
      'workoutId': serializer.toJson<int>(workoutId),
      'exercise': serializer.toJson<Exercise>(exercise),
      'afterDay': serializer.toJson<String>(afterDay),
      'instances': serializer.toJson<int>(instances),
      'deltaKg': serializer.toJson<double>(deltaKg),
      'deltaSets': serializer.toJson<int>(deltaSets),
      'deltaReps': serializer.toJson<int>(deltaReps),
    };
  }

  NextAdjustment copyWith({
    int? id,
    int? routineId,
    int? workoutId,
    Exercise? exercise,
    String? afterDay,
    int? instances,
    double? deltaKg,
    int? deltaSets,
    int? deltaReps,
  }) => NextAdjustment(
    id: id ?? this.id,
    routineId: routineId ?? this.routineId,
    workoutId: workoutId ?? this.workoutId,
    exercise: exercise ?? this.exercise,
    afterDay: afterDay ?? this.afterDay,
    instances: instances ?? this.instances,
    deltaKg: deltaKg ?? this.deltaKg,
    deltaSets: deltaSets ?? this.deltaSets,
    deltaReps: deltaReps ?? this.deltaReps,
  );
  NextAdjustment copyWithCompanion(NextAdjustmentsCompanion data) {
    return NextAdjustment(
      id: data.id.present ? data.id.value : this.id,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      workoutId: data.workoutId.present ? data.workoutId.value : this.workoutId,
      exercise: data.exercise.present ? data.exercise.value : this.exercise,
      afterDay: data.afterDay.present ? data.afterDay.value : this.afterDay,
      instances: data.instances.present ? data.instances.value : this.instances,
      deltaKg: data.deltaKg.present ? data.deltaKg.value : this.deltaKg,
      deltaSets: data.deltaSets.present ? data.deltaSets.value : this.deltaSets,
      deltaReps: data.deltaReps.present ? data.deltaReps.value : this.deltaReps,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NextAdjustment(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('workoutId: $workoutId, ')
          ..write('exercise: $exercise, ')
          ..write('afterDay: $afterDay, ')
          ..write('instances: $instances, ')
          ..write('deltaKg: $deltaKg, ')
          ..write('deltaSets: $deltaSets, ')
          ..write('deltaReps: $deltaReps')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    routineId,
    workoutId,
    exercise,
    afterDay,
    instances,
    deltaKg,
    deltaSets,
    deltaReps,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NextAdjustment &&
          other.id == this.id &&
          other.routineId == this.routineId &&
          other.workoutId == this.workoutId &&
          other.exercise == this.exercise &&
          other.afterDay == this.afterDay &&
          other.instances == this.instances &&
          other.deltaKg == this.deltaKg &&
          other.deltaSets == this.deltaSets &&
          other.deltaReps == this.deltaReps);
}

class NextAdjustmentsCompanion extends UpdateCompanion<NextAdjustment> {
  final Value<int> id;
  final Value<int> routineId;
  final Value<int> workoutId;
  final Value<Exercise> exercise;
  final Value<String> afterDay;
  final Value<int> instances;
  final Value<double> deltaKg;
  final Value<int> deltaSets;
  final Value<int> deltaReps;
  const NextAdjustmentsCompanion({
    this.id = const Value.absent(),
    this.routineId = const Value.absent(),
    this.workoutId = const Value.absent(),
    this.exercise = const Value.absent(),
    this.afterDay = const Value.absent(),
    this.instances = const Value.absent(),
    this.deltaKg = const Value.absent(),
    this.deltaSets = const Value.absent(),
    this.deltaReps = const Value.absent(),
  });
  NextAdjustmentsCompanion.insert({
    this.id = const Value.absent(),
    required int routineId,
    required int workoutId,
    required Exercise exercise,
    required String afterDay,
    required int instances,
    this.deltaKg = const Value.absent(),
    this.deltaSets = const Value.absent(),
    this.deltaReps = const Value.absent(),
  }) : routineId = Value(routineId),
       workoutId = Value(workoutId),
       exercise = Value(exercise),
       afterDay = Value(afterDay),
       instances = Value(instances);
  static Insertable<NextAdjustment> custom({
    Expression<int>? id,
    Expression<int>? routineId,
    Expression<int>? workoutId,
    Expression<String>? exercise,
    Expression<String>? afterDay,
    Expression<int>? instances,
    Expression<double>? deltaKg,
    Expression<int>? deltaSets,
    Expression<int>? deltaReps,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routineId != null) 'routine_id': routineId,
      if (workoutId != null) 'workout_id': workoutId,
      if (exercise != null) 'exercise': exercise,
      if (afterDay != null) 'after_day': afterDay,
      if (instances != null) 'instances': instances,
      if (deltaKg != null) 'delta_kg': deltaKg,
      if (deltaSets != null) 'delta_sets': deltaSets,
      if (deltaReps != null) 'delta_reps': deltaReps,
    });
  }

  NextAdjustmentsCompanion copyWith({
    Value<int>? id,
    Value<int>? routineId,
    Value<int>? workoutId,
    Value<Exercise>? exercise,
    Value<String>? afterDay,
    Value<int>? instances,
    Value<double>? deltaKg,
    Value<int>? deltaSets,
    Value<int>? deltaReps,
  }) {
    return NextAdjustmentsCompanion(
      id: id ?? this.id,
      routineId: routineId ?? this.routineId,
      workoutId: workoutId ?? this.workoutId,
      exercise: exercise ?? this.exercise,
      afterDay: afterDay ?? this.afterDay,
      instances: instances ?? this.instances,
      deltaKg: deltaKg ?? this.deltaKg,
      deltaSets: deltaSets ?? this.deltaSets,
      deltaReps: deltaReps ?? this.deltaReps,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<int>(routineId.value);
    }
    if (workoutId.present) {
      map['workout_id'] = Variable<int>(workoutId.value);
    }
    if (exercise.present) {
      map['exercise'] = Variable<String>(
        $NextAdjustmentsTable.$converterexercise.toSql(exercise.value),
      );
    }
    if (afterDay.present) {
      map['after_day'] = Variable<String>(afterDay.value);
    }
    if (instances.present) {
      map['instances'] = Variable<int>(instances.value);
    }
    if (deltaKg.present) {
      map['delta_kg'] = Variable<double>(deltaKg.value);
    }
    if (deltaSets.present) {
      map['delta_sets'] = Variable<int>(deltaSets.value);
    }
    if (deltaReps.present) {
      map['delta_reps'] = Variable<int>(deltaReps.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NextAdjustmentsCompanion(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('workoutId: $workoutId, ')
          ..write('exercise: $exercise, ')
          ..write('afterDay: $afterDay, ')
          ..write('instances: $instances, ')
          ..write('deltaKg: $deltaKg, ')
          ..write('deltaSets: $deltaSets, ')
          ..write('deltaReps: $deltaReps')
          ..write(')'))
        .toString();
  }
}

class $SessionNotesTable extends SessionNotes
    with TableInfo<$SessionNotesTable, SessionNote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<int> routineId = GeneratedColumn<int>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES routines (id)',
    ),
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exerciseMeta = const VerificationMeta(
    'exercise',
  );
  @override
  late final GeneratedColumn<String> exercise = GeneratedColumn<String>(
    'exercise',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [routineId, day, exercise, body];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionNote> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('exercise')) {
      context.handle(
        _exerciseMeta,
        exercise.isAcceptableOrUnknown(data['exercise']!, _exerciseMeta),
      );
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {routineId, day, exercise};
  @override
  SessionNote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionNote(
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}routine_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      exercise: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
    );
  }

  @override
  $SessionNotesTable createAlias(String alias) {
    return $SessionNotesTable(attachedDatabase, alias);
  }
}

class SessionNote extends DataClass implements Insertable<SessionNote> {
  final int routineId;

  /// YYYY-MM-DD.
  final String day;

  /// Storage key of the exercise, or empty for the whole session.
  final String exercise;
  final String body;
  const SessionNote({
    required this.routineId,
    required this.day,
    required this.exercise,
    required this.body,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['routine_id'] = Variable<int>(routineId);
    map['day'] = Variable<String>(day);
    map['exercise'] = Variable<String>(exercise);
    map['body'] = Variable<String>(body);
    return map;
  }

  SessionNotesCompanion toCompanion(bool nullToAbsent) {
    return SessionNotesCompanion(
      routineId: Value(routineId),
      day: Value(day),
      exercise: Value(exercise),
      body: Value(body),
    );
  }

  factory SessionNote.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionNote(
      routineId: serializer.fromJson<int>(json['routineId']),
      day: serializer.fromJson<String>(json['day']),
      exercise: serializer.fromJson<String>(json['exercise']),
      body: serializer.fromJson<String>(json['body']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'routineId': serializer.toJson<int>(routineId),
      'day': serializer.toJson<String>(day),
      'exercise': serializer.toJson<String>(exercise),
      'body': serializer.toJson<String>(body),
    };
  }

  SessionNote copyWith({
    int? routineId,
    String? day,
    String? exercise,
    String? body,
  }) => SessionNote(
    routineId: routineId ?? this.routineId,
    day: day ?? this.day,
    exercise: exercise ?? this.exercise,
    body: body ?? this.body,
  );
  SessionNote copyWithCompanion(SessionNotesCompanion data) {
    return SessionNote(
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      day: data.day.present ? data.day.value : this.day,
      exercise: data.exercise.present ? data.exercise.value : this.exercise,
      body: data.body.present ? data.body.value : this.body,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionNote(')
          ..write('routineId: $routineId, ')
          ..write('day: $day, ')
          ..write('exercise: $exercise, ')
          ..write('body: $body')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(routineId, day, exercise, body);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionNote &&
          other.routineId == this.routineId &&
          other.day == this.day &&
          other.exercise == this.exercise &&
          other.body == this.body);
}

class SessionNotesCompanion extends UpdateCompanion<SessionNote> {
  final Value<int> routineId;
  final Value<String> day;
  final Value<String> exercise;
  final Value<String> body;
  final Value<int> rowid;
  const SessionNotesCompanion({
    this.routineId = const Value.absent(),
    this.day = const Value.absent(),
    this.exercise = const Value.absent(),
    this.body = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionNotesCompanion.insert({
    required int routineId,
    required String day,
    this.exercise = const Value.absent(),
    required String body,
    this.rowid = const Value.absent(),
  }) : routineId = Value(routineId),
       day = Value(day),
       body = Value(body);
  static Insertable<SessionNote> custom({
    Expression<int>? routineId,
    Expression<String>? day,
    Expression<String>? exercise,
    Expression<String>? body,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (routineId != null) 'routine_id': routineId,
      if (day != null) 'day': day,
      if (exercise != null) 'exercise': exercise,
      if (body != null) 'body': body,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionNotesCompanion copyWith({
    Value<int>? routineId,
    Value<String>? day,
    Value<String>? exercise,
    Value<String>? body,
    Value<int>? rowid,
  }) {
    return SessionNotesCompanion(
      routineId: routineId ?? this.routineId,
      day: day ?? this.day,
      exercise: exercise ?? this.exercise,
      body: body ?? this.body,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (routineId.present) {
      map['routine_id'] = Variable<int>(routineId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (exercise.present) {
      map['exercise'] = Variable<String>(exercise.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionNotesCompanion(')
          ..write('routineId: $routineId, ')
          ..write('day: $day, ')
          ..write('exercise: $exercise, ')
          ..write('body: $body, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DayPlanExercisesTable extends DayPlanExercises
    with TableInfo<$DayPlanExercisesTable, DayPlanRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DayPlanExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<int> routineId = GeneratedColumn<int>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workoutIdMeta = const VerificationMeta(
    'workoutId',
  );
  @override
  late final GeneratedColumn<int> workoutId = GeneratedColumn<int>(
    'workout_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Exercise, String> exercise =
      GeneratedColumn<String>(
        'exercise',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Exercise>($DayPlanExercisesTable.$converterexercise);
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _setsMeta = const VerificationMeta('sets');
  @override
  late final GeneratedColumn<String> sets = GeneratedColumn<String>(
    'sets',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    routineId,
    day,
    workoutId,
    position,
    exercise,
    origin,
    groupId,
    sets,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_plan_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayPlanRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('workout_id')) {
      context.handle(
        _workoutIdMeta,
        workoutId.isAcceptableOrUnknown(data['workout_id']!, _workoutIdMeta),
      );
    } else if (isInserting) {
      context.missing(_workoutIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    }
    if (data.containsKey('sets')) {
      context.handle(
        _setsMeta,
        sets.isAcceptableOrUnknown(data['sets']!, _setsMeta),
      );
    } else if (isInserting) {
      context.missing(_setsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {routineId, day, position};
  @override
  DayPlanRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayPlanRow(
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}routine_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      workoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}workout_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      exercise: $DayPlanExercisesTable.$converterexercise.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}exercise'],
        )!,
      ),
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_id'],
      ),
      sets: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sets'],
      )!,
    );
  }

  @override
  $DayPlanExercisesTable createAlias(String alias) {
    return $DayPlanExercisesTable(attachedDatabase, alias);
  }

  static TypeConverter<Exercise, String> $converterexercise =
      const ExerciseConverter();
}

class DayPlanRow extends DataClass implements Insertable<DayPlanRow> {
  final int routineId;

  /// YYYY-MM-DD.
  final String day;
  final int workoutId;
  final int position;
  final Exercise exercise;

  /// Storage key of the workout's exercise this one stands for. Null for
  /// an exercise added that day.
  final String? origin;

  /// Superset or circuit, as on `workout_exercises`.
  final int? groupId;

  /// The sets, warm-ups first, as a JSON list. See `DayPlanSet`.
  final String sets;
  const DayPlanRow({
    required this.routineId,
    required this.day,
    required this.workoutId,
    required this.position,
    required this.exercise,
    this.origin,
    this.groupId,
    required this.sets,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['routine_id'] = Variable<int>(routineId);
    map['day'] = Variable<String>(day);
    map['workout_id'] = Variable<int>(workoutId);
    map['position'] = Variable<int>(position);
    {
      map['exercise'] = Variable<String>(
        $DayPlanExercisesTable.$converterexercise.toSql(exercise),
      );
    }
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    if (!nullToAbsent || groupId != null) {
      map['group_id'] = Variable<int>(groupId);
    }
    map['sets'] = Variable<String>(sets);
    return map;
  }

  DayPlanExercisesCompanion toCompanion(bool nullToAbsent) {
    return DayPlanExercisesCompanion(
      routineId: Value(routineId),
      day: Value(day),
      workoutId: Value(workoutId),
      position: Value(position),
      exercise: Value(exercise),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      groupId: groupId == null && nullToAbsent
          ? const Value.absent()
          : Value(groupId),
      sets: Value(sets),
    );
  }

  factory DayPlanRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayPlanRow(
      routineId: serializer.fromJson<int>(json['routineId']),
      day: serializer.fromJson<String>(json['day']),
      workoutId: serializer.fromJson<int>(json['workoutId']),
      position: serializer.fromJson<int>(json['position']),
      exercise: serializer.fromJson<Exercise>(json['exercise']),
      origin: serializer.fromJson<String?>(json['origin']),
      groupId: serializer.fromJson<int?>(json['groupId']),
      sets: serializer.fromJson<String>(json['sets']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'routineId': serializer.toJson<int>(routineId),
      'day': serializer.toJson<String>(day),
      'workoutId': serializer.toJson<int>(workoutId),
      'position': serializer.toJson<int>(position),
      'exercise': serializer.toJson<Exercise>(exercise),
      'origin': serializer.toJson<String?>(origin),
      'groupId': serializer.toJson<int?>(groupId),
      'sets': serializer.toJson<String>(sets),
    };
  }

  DayPlanRow copyWith({
    int? routineId,
    String? day,
    int? workoutId,
    int? position,
    Exercise? exercise,
    Value<String?> origin = const Value.absent(),
    Value<int?> groupId = const Value.absent(),
    String? sets,
  }) => DayPlanRow(
    routineId: routineId ?? this.routineId,
    day: day ?? this.day,
    workoutId: workoutId ?? this.workoutId,
    position: position ?? this.position,
    exercise: exercise ?? this.exercise,
    origin: origin.present ? origin.value : this.origin,
    groupId: groupId.present ? groupId.value : this.groupId,
    sets: sets ?? this.sets,
  );
  DayPlanRow copyWithCompanion(DayPlanExercisesCompanion data) {
    return DayPlanRow(
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      day: data.day.present ? data.day.value : this.day,
      workoutId: data.workoutId.present ? data.workoutId.value : this.workoutId,
      position: data.position.present ? data.position.value : this.position,
      exercise: data.exercise.present ? data.exercise.value : this.exercise,
      origin: data.origin.present ? data.origin.value : this.origin,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      sets: data.sets.present ? data.sets.value : this.sets,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayPlanRow(')
          ..write('routineId: $routineId, ')
          ..write('day: $day, ')
          ..write('workoutId: $workoutId, ')
          ..write('position: $position, ')
          ..write('exercise: $exercise, ')
          ..write('origin: $origin, ')
          ..write('groupId: $groupId, ')
          ..write('sets: $sets')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    routineId,
    day,
    workoutId,
    position,
    exercise,
    origin,
    groupId,
    sets,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayPlanRow &&
          other.routineId == this.routineId &&
          other.day == this.day &&
          other.workoutId == this.workoutId &&
          other.position == this.position &&
          other.exercise == this.exercise &&
          other.origin == this.origin &&
          other.groupId == this.groupId &&
          other.sets == this.sets);
}

class DayPlanExercisesCompanion extends UpdateCompanion<DayPlanRow> {
  final Value<int> routineId;
  final Value<String> day;
  final Value<int> workoutId;
  final Value<int> position;
  final Value<Exercise> exercise;
  final Value<String?> origin;
  final Value<int?> groupId;
  final Value<String> sets;
  final Value<int> rowid;
  const DayPlanExercisesCompanion({
    this.routineId = const Value.absent(),
    this.day = const Value.absent(),
    this.workoutId = const Value.absent(),
    this.position = const Value.absent(),
    this.exercise = const Value.absent(),
    this.origin = const Value.absent(),
    this.groupId = const Value.absent(),
    this.sets = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DayPlanExercisesCompanion.insert({
    required int routineId,
    required String day,
    required int workoutId,
    required int position,
    required Exercise exercise,
    this.origin = const Value.absent(),
    this.groupId = const Value.absent(),
    required String sets,
    this.rowid = const Value.absent(),
  }) : routineId = Value(routineId),
       day = Value(day),
       workoutId = Value(workoutId),
       position = Value(position),
       exercise = Value(exercise),
       sets = Value(sets);
  static Insertable<DayPlanRow> custom({
    Expression<int>? routineId,
    Expression<String>? day,
    Expression<int>? workoutId,
    Expression<int>? position,
    Expression<String>? exercise,
    Expression<String>? origin,
    Expression<int>? groupId,
    Expression<String>? sets,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (routineId != null) 'routine_id': routineId,
      if (day != null) 'day': day,
      if (workoutId != null) 'workout_id': workoutId,
      if (position != null) 'position': position,
      if (exercise != null) 'exercise': exercise,
      if (origin != null) 'origin': origin,
      if (groupId != null) 'group_id': groupId,
      if (sets != null) 'sets': sets,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DayPlanExercisesCompanion copyWith({
    Value<int>? routineId,
    Value<String>? day,
    Value<int>? workoutId,
    Value<int>? position,
    Value<Exercise>? exercise,
    Value<String?>? origin,
    Value<int?>? groupId,
    Value<String>? sets,
    Value<int>? rowid,
  }) {
    return DayPlanExercisesCompanion(
      routineId: routineId ?? this.routineId,
      day: day ?? this.day,
      workoutId: workoutId ?? this.workoutId,
      position: position ?? this.position,
      exercise: exercise ?? this.exercise,
      origin: origin ?? this.origin,
      groupId: groupId ?? this.groupId,
      sets: sets ?? this.sets,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (routineId.present) {
      map['routine_id'] = Variable<int>(routineId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (workoutId.present) {
      map['workout_id'] = Variable<int>(workoutId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (exercise.present) {
      map['exercise'] = Variable<String>(
        $DayPlanExercisesTable.$converterexercise.toSql(exercise.value),
      );
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (sets.present) {
      map['sets'] = Variable<String>(sets.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayPlanExercisesCompanion(')
          ..write('routineId: $routineId, ')
          ..write('day: $day, ')
          ..write('workoutId: $workoutId, ')
          ..write('position: $position, ')
          ..write('exercise: $exercise, ')
          ..write('origin: $origin, ')
          ..write('groupId: $groupId, ')
          ..write('sets: $sets, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DayHistoryTable extends DayHistory
    with TableInfo<$DayHistoryTable, DayHistoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DayHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<int> routineId = GeneratedColumn<int>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _snapshotMeta = const VerificationMeta(
    'snapshot',
  );
  @override
  late final GeneratedColumn<String> snapshot = GeneratedColumn<String>(
    'snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    routineId,
    day,
    label,
    detail,
    at,
    snapshot,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayHistoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('snapshot')) {
      context.handle(
        _snapshotMeta,
        snapshot.isAcceptableOrUnknown(data['snapshot']!, _snapshotMeta),
      );
    } else if (isInserting) {
      context.missing(_snapshotMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DayHistoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayHistoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}routine_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      snapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}snapshot'],
      )!,
    );
  }

  @override
  $DayHistoryTable createAlias(String alias) {
    return $DayHistoryTable(attachedDatabase, alias);
  }
}

class DayHistoryRow extends DataClass implements Insertable<DayHistoryRow> {
  final int id;
  final int routineId;

  /// YYYY-MM-DD.
  final String day;

  /// What the change did, as an English key the UI translates.
  final String label;

  /// Exercise the change was about, if any.
  final String detail;
  final DateTime at;

  /// The strength logs and the day plan before the change, as JSON.
  final String snapshot;
  const DayHistoryRow({
    required this.id,
    required this.routineId,
    required this.day,
    required this.label,
    required this.detail,
    required this.at,
    required this.snapshot,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['routine_id'] = Variable<int>(routineId);
    map['day'] = Variable<String>(day);
    map['label'] = Variable<String>(label);
    map['detail'] = Variable<String>(detail);
    map['at'] = Variable<DateTime>(at);
    map['snapshot'] = Variable<String>(snapshot);
    return map;
  }

  DayHistoryCompanion toCompanion(bool nullToAbsent) {
    return DayHistoryCompanion(
      id: Value(id),
      routineId: Value(routineId),
      day: Value(day),
      label: Value(label),
      detail: Value(detail),
      at: Value(at),
      snapshot: Value(snapshot),
    );
  }

  factory DayHistoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayHistoryRow(
      id: serializer.fromJson<int>(json['id']),
      routineId: serializer.fromJson<int>(json['routineId']),
      day: serializer.fromJson<String>(json['day']),
      label: serializer.fromJson<String>(json['label']),
      detail: serializer.fromJson<String>(json['detail']),
      at: serializer.fromJson<DateTime>(json['at']),
      snapshot: serializer.fromJson<String>(json['snapshot']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'routineId': serializer.toJson<int>(routineId),
      'day': serializer.toJson<String>(day),
      'label': serializer.toJson<String>(label),
      'detail': serializer.toJson<String>(detail),
      'at': serializer.toJson<DateTime>(at),
      'snapshot': serializer.toJson<String>(snapshot),
    };
  }

  DayHistoryRow copyWith({
    int? id,
    int? routineId,
    String? day,
    String? label,
    String? detail,
    DateTime? at,
    String? snapshot,
  }) => DayHistoryRow(
    id: id ?? this.id,
    routineId: routineId ?? this.routineId,
    day: day ?? this.day,
    label: label ?? this.label,
    detail: detail ?? this.detail,
    at: at ?? this.at,
    snapshot: snapshot ?? this.snapshot,
  );
  DayHistoryRow copyWithCompanion(DayHistoryCompanion data) {
    return DayHistoryRow(
      id: data.id.present ? data.id.value : this.id,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      day: data.day.present ? data.day.value : this.day,
      label: data.label.present ? data.label.value : this.label,
      detail: data.detail.present ? data.detail.value : this.detail,
      at: data.at.present ? data.at.value : this.at,
      snapshot: data.snapshot.present ? data.snapshot.value : this.snapshot,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayHistoryRow(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('day: $day, ')
          ..write('label: $label, ')
          ..write('detail: $detail, ')
          ..write('at: $at, ')
          ..write('snapshot: $snapshot')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, routineId, day, label, detail, at, snapshot);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayHistoryRow &&
          other.id == this.id &&
          other.routineId == this.routineId &&
          other.day == this.day &&
          other.label == this.label &&
          other.detail == this.detail &&
          other.at == this.at &&
          other.snapshot == this.snapshot);
}

class DayHistoryCompanion extends UpdateCompanion<DayHistoryRow> {
  final Value<int> id;
  final Value<int> routineId;
  final Value<String> day;
  final Value<String> label;
  final Value<String> detail;
  final Value<DateTime> at;
  final Value<String> snapshot;
  const DayHistoryCompanion({
    this.id = const Value.absent(),
    this.routineId = const Value.absent(),
    this.day = const Value.absent(),
    this.label = const Value.absent(),
    this.detail = const Value.absent(),
    this.at = const Value.absent(),
    this.snapshot = const Value.absent(),
  });
  DayHistoryCompanion.insert({
    this.id = const Value.absent(),
    required int routineId,
    required String day,
    required String label,
    this.detail = const Value.absent(),
    required DateTime at,
    required String snapshot,
  }) : routineId = Value(routineId),
       day = Value(day),
       label = Value(label),
       at = Value(at),
       snapshot = Value(snapshot);
  static Insertable<DayHistoryRow> custom({
    Expression<int>? id,
    Expression<int>? routineId,
    Expression<String>? day,
    Expression<String>? label,
    Expression<String>? detail,
    Expression<DateTime>? at,
    Expression<String>? snapshot,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routineId != null) 'routine_id': routineId,
      if (day != null) 'day': day,
      if (label != null) 'label': label,
      if (detail != null) 'detail': detail,
      if (at != null) 'at': at,
      if (snapshot != null) 'snapshot': snapshot,
    });
  }

  DayHistoryCompanion copyWith({
    Value<int>? id,
    Value<int>? routineId,
    Value<String>? day,
    Value<String>? label,
    Value<String>? detail,
    Value<DateTime>? at,
    Value<String>? snapshot,
  }) {
    return DayHistoryCompanion(
      id: id ?? this.id,
      routineId: routineId ?? this.routineId,
      day: day ?? this.day,
      label: label ?? this.label,
      detail: detail ?? this.detail,
      at: at ?? this.at,
      snapshot: snapshot ?? this.snapshot,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<int>(routineId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (snapshot.present) {
      map['snapshot'] = Variable<String>(snapshot.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayHistoryCompanion(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('day: $day, ')
          ..write('label: $label, ')
          ..write('detail: $detail, ')
          ..write('at: $at, ')
          ..write('snapshot: $snapshot')
          ..write(')'))
        .toString();
  }
}

class $EquipmentItemsTable extends EquipmentItems
    with TableInfo<$EquipmentItemsTable, EquipmentItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EquipmentItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseMeta = const VerificationMeta('base');
  @override
  late final GeneratedColumn<String> base = GeneratedColumn<String>(
    'base',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _incrementKgMeta = const VerificationMeta(
    'incrementKg',
  );
  @override
  late final GeneratedColumn<double> incrementKg = GeneratedColumn<double>(
    'increment_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, base, notes, incrementKg];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'equipment_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<EquipmentItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('base')) {
      context.handle(
        _baseMeta,
        base.isAcceptableOrUnknown(data['base']!, _baseMeta),
      );
    } else if (isInserting) {
      context.missing(_baseMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('increment_kg')) {
      context.handle(
        _incrementKgMeta,
        incrementKg.isAcceptableOrUnknown(
          data['increment_kg']!,
          _incrementKgMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EquipmentItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EquipmentItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      base: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      incrementKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}increment_kg'],
      ),
    );
  }

  @override
  $EquipmentItemsTable createAlias(String alias) {
    return $EquipmentItemsTable(attachedDatabase, alias);
  }
}

class EquipmentItemRow extends DataClass
    implements Insertable<EquipmentItemRow> {
  final int id;
  final String name;

  /// Storage key of the base [Equipment] kind.
  final String base;
  final String? notes;

  /// Weight step of this item, such as a cable stack's plates. Null uses
  /// the routine increment.
  final double? incrementKg;
  const EquipmentItemRow({
    required this.id,
    required this.name,
    required this.base,
    this.notes,
    this.incrementKg,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['base'] = Variable<String>(base);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || incrementKg != null) {
      map['increment_kg'] = Variable<double>(incrementKg);
    }
    return map;
  }

  EquipmentItemsCompanion toCompanion(bool nullToAbsent) {
    return EquipmentItemsCompanion(
      id: Value(id),
      name: Value(name),
      base: Value(base),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      incrementKg: incrementKg == null && nullToAbsent
          ? const Value.absent()
          : Value(incrementKg),
    );
  }

  factory EquipmentItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EquipmentItemRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      base: serializer.fromJson<String>(json['base']),
      notes: serializer.fromJson<String?>(json['notes']),
      incrementKg: serializer.fromJson<double?>(json['incrementKg']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'base': serializer.toJson<String>(base),
      'notes': serializer.toJson<String?>(notes),
      'incrementKg': serializer.toJson<double?>(incrementKg),
    };
  }

  EquipmentItemRow copyWith({
    int? id,
    String? name,
    String? base,
    Value<String?> notes = const Value.absent(),
    Value<double?> incrementKg = const Value.absent(),
  }) => EquipmentItemRow(
    id: id ?? this.id,
    name: name ?? this.name,
    base: base ?? this.base,
    notes: notes.present ? notes.value : this.notes,
    incrementKg: incrementKg.present ? incrementKg.value : this.incrementKg,
  );
  EquipmentItemRow copyWithCompanion(EquipmentItemsCompanion data) {
    return EquipmentItemRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      base: data.base.present ? data.base.value : this.base,
      notes: data.notes.present ? data.notes.value : this.notes,
      incrementKg: data.incrementKg.present
          ? data.incrementKg.value
          : this.incrementKg,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EquipmentItemRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('base: $base, ')
          ..write('notes: $notes, ')
          ..write('incrementKg: $incrementKg')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, base, notes, incrementKg);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EquipmentItemRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.base == this.base &&
          other.notes == this.notes &&
          other.incrementKg == this.incrementKg);
}

class EquipmentItemsCompanion extends UpdateCompanion<EquipmentItemRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> base;
  final Value<String?> notes;
  final Value<double?> incrementKg;
  const EquipmentItemsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.base = const Value.absent(),
    this.notes = const Value.absent(),
    this.incrementKg = const Value.absent(),
  });
  EquipmentItemsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String base,
    this.notes = const Value.absent(),
    this.incrementKg = const Value.absent(),
  }) : name = Value(name),
       base = Value(base);
  static Insertable<EquipmentItemRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? base,
    Expression<String>? notes,
    Expression<double>? incrementKg,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (base != null) 'base': base,
      if (notes != null) 'notes': notes,
      if (incrementKg != null) 'increment_kg': incrementKg,
    });
  }

  EquipmentItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? base,
    Value<String?>? notes,
    Value<double?>? incrementKg,
  }) {
    return EquipmentItemsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      base: base ?? this.base,
      notes: notes ?? this.notes,
      incrementKg: incrementKg ?? this.incrementKg,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (base.present) {
      map['base'] = Variable<String>(base.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (incrementKg.present) {
      map['increment_kg'] = Variable<double>(incrementKg.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EquipmentItemsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('base: $base, ')
          ..write('notes: $notes, ')
          ..write('incrementKg: $incrementKg')
          ..write(')'))
        .toString();
  }
}

class $ExerciseEquipmentTable extends ExerciseEquipment
    with TableInfo<$ExerciseEquipmentTable, ExerciseEquipmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExerciseEquipmentTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<Exercise, String> exercise =
      GeneratedColumn<String>(
        'exercise',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Exercise>($ExerciseEquipmentTable.$converterexercise);
  static const VerificationMeta _equipmentIdMeta = const VerificationMeta(
    'equipmentId',
  );
  @override
  late final GeneratedColumn<int> equipmentId = GeneratedColumn<int>(
    'equipment_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES equipment_items (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [exercise, equipmentId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercise_equipment';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExerciseEquipmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('equipment_id')) {
      context.handle(
        _equipmentIdMeta,
        equipmentId.isAcceptableOrUnknown(
          data['equipment_id']!,
          _equipmentIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_equipmentIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {exercise, equipmentId};
  @override
  ExerciseEquipmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExerciseEquipmentRow(
      exercise: $ExerciseEquipmentTable.$converterexercise.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}exercise'],
        )!,
      ),
      equipmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}equipment_id'],
      )!,
    );
  }

  @override
  $ExerciseEquipmentTable createAlias(String alias) {
    return $ExerciseEquipmentTable(attachedDatabase, alias);
  }

  static TypeConverter<Exercise, String> $converterexercise =
      const ExerciseConverter();
}

class ExerciseEquipmentRow extends DataClass
    implements Insertable<ExerciseEquipmentRow> {
  final Exercise exercise;
  final int equipmentId;
  const ExerciseEquipmentRow({
    required this.exercise,
    required this.equipmentId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['exercise'] = Variable<String>(
        $ExerciseEquipmentTable.$converterexercise.toSql(exercise),
      );
    }
    map['equipment_id'] = Variable<int>(equipmentId);
    return map;
  }

  ExerciseEquipmentCompanion toCompanion(bool nullToAbsent) {
    return ExerciseEquipmentCompanion(
      exercise: Value(exercise),
      equipmentId: Value(equipmentId),
    );
  }

  factory ExerciseEquipmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExerciseEquipmentRow(
      exercise: serializer.fromJson<Exercise>(json['exercise']),
      equipmentId: serializer.fromJson<int>(json['equipmentId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'exercise': serializer.toJson<Exercise>(exercise),
      'equipmentId': serializer.toJson<int>(equipmentId),
    };
  }

  ExerciseEquipmentRow copyWith({Exercise? exercise, int? equipmentId}) =>
      ExerciseEquipmentRow(
        exercise: exercise ?? this.exercise,
        equipmentId: equipmentId ?? this.equipmentId,
      );
  ExerciseEquipmentRow copyWithCompanion(ExerciseEquipmentCompanion data) {
    return ExerciseEquipmentRow(
      exercise: data.exercise.present ? data.exercise.value : this.exercise,
      equipmentId: data.equipmentId.present
          ? data.equipmentId.value
          : this.equipmentId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseEquipmentRow(')
          ..write('exercise: $exercise, ')
          ..write('equipmentId: $equipmentId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(exercise, equipmentId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExerciseEquipmentRow &&
          other.exercise == this.exercise &&
          other.equipmentId == this.equipmentId);
}

class ExerciseEquipmentCompanion extends UpdateCompanion<ExerciseEquipmentRow> {
  final Value<Exercise> exercise;
  final Value<int> equipmentId;
  final Value<int> rowid;
  const ExerciseEquipmentCompanion({
    this.exercise = const Value.absent(),
    this.equipmentId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExerciseEquipmentCompanion.insert({
    required Exercise exercise,
    required int equipmentId,
    this.rowid = const Value.absent(),
  }) : exercise = Value(exercise),
       equipmentId = Value(equipmentId);
  static Insertable<ExerciseEquipmentRow> custom({
    Expression<String>? exercise,
    Expression<int>? equipmentId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (exercise != null) 'exercise': exercise,
      if (equipmentId != null) 'equipment_id': equipmentId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExerciseEquipmentCompanion copyWith({
    Value<Exercise>? exercise,
    Value<int>? equipmentId,
    Value<int>? rowid,
  }) {
    return ExerciseEquipmentCompanion(
      exercise: exercise ?? this.exercise,
      equipmentId: equipmentId ?? this.equipmentId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (exercise.present) {
      map['exercise'] = Variable<String>(
        $ExerciseEquipmentTable.$converterexercise.toSql(exercise.value),
      );
    }
    if (equipmentId.present) {
      map['equipment_id'] = Variable<int>(equipmentId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseEquipmentCompanion(')
          ..write('exercise: $exercise, ')
          ..write('equipmentId: $equipmentId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UpcomingWorkoutsTable extends UpcomingWorkouts
    with TableInfo<$UpcomingWorkoutsTable, UpcomingWorkoutRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UpcomingWorkoutsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<int> routineId = GeneratedColumn<int>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES routines (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workoutIdMeta = const VerificationMeta(
    'workoutId',
  );
  @override
  late final GeneratedColumn<int> workoutId = GeneratedColumn<int>(
    'workout_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workouts (id)',
    ),
  );
  static const VerificationMeta _sinceMeta = const VerificationMeta('since');
  @override
  late final GeneratedColumn<String> since = GeneratedColumn<String>(
    'since',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [routineId, position, workoutId, since];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'upcoming_workouts';
  @override
  VerificationContext validateIntegrity(
    Insertable<UpcomingWorkoutRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('workout_id')) {
      context.handle(
        _workoutIdMeta,
        workoutId.isAcceptableOrUnknown(data['workout_id']!, _workoutIdMeta),
      );
    } else if (isInserting) {
      context.missing(_workoutIdMeta);
    }
    if (data.containsKey('since')) {
      context.handle(
        _sinceMeta,
        since.isAcceptableOrUnknown(data['since']!, _sinceMeta),
      );
    } else if (isInserting) {
      context.missing(_sinceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {routineId, position};
  @override
  UpcomingWorkoutRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UpcomingWorkoutRow(
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}routine_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      workoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}workout_id'],
      )!,
      since: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}since'],
      )!,
    );
  }

  @override
  $UpcomingWorkoutsTable createAlias(String alias) {
    return $UpcomingWorkoutsTable(attachedDatabase, alias);
  }
}

class UpcomingWorkoutRow extends DataClass
    implements Insertable<UpcomingWorkoutRow> {
  final int routineId;
  final int position;
  final int workoutId;

  /// YYYY-MM-DD the order was set.
  final String since;
  const UpcomingWorkoutRow({
    required this.routineId,
    required this.position,
    required this.workoutId,
    required this.since,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['routine_id'] = Variable<int>(routineId);
    map['position'] = Variable<int>(position);
    map['workout_id'] = Variable<int>(workoutId);
    map['since'] = Variable<String>(since);
    return map;
  }

  UpcomingWorkoutsCompanion toCompanion(bool nullToAbsent) {
    return UpcomingWorkoutsCompanion(
      routineId: Value(routineId),
      position: Value(position),
      workoutId: Value(workoutId),
      since: Value(since),
    );
  }

  factory UpcomingWorkoutRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UpcomingWorkoutRow(
      routineId: serializer.fromJson<int>(json['routineId']),
      position: serializer.fromJson<int>(json['position']),
      workoutId: serializer.fromJson<int>(json['workoutId']),
      since: serializer.fromJson<String>(json['since']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'routineId': serializer.toJson<int>(routineId),
      'position': serializer.toJson<int>(position),
      'workoutId': serializer.toJson<int>(workoutId),
      'since': serializer.toJson<String>(since),
    };
  }

  UpcomingWorkoutRow copyWith({
    int? routineId,
    int? position,
    int? workoutId,
    String? since,
  }) => UpcomingWorkoutRow(
    routineId: routineId ?? this.routineId,
    position: position ?? this.position,
    workoutId: workoutId ?? this.workoutId,
    since: since ?? this.since,
  );
  UpcomingWorkoutRow copyWithCompanion(UpcomingWorkoutsCompanion data) {
    return UpcomingWorkoutRow(
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      position: data.position.present ? data.position.value : this.position,
      workoutId: data.workoutId.present ? data.workoutId.value : this.workoutId,
      since: data.since.present ? data.since.value : this.since,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UpcomingWorkoutRow(')
          ..write('routineId: $routineId, ')
          ..write('position: $position, ')
          ..write('workoutId: $workoutId, ')
          ..write('since: $since')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(routineId, position, workoutId, since);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UpcomingWorkoutRow &&
          other.routineId == this.routineId &&
          other.position == this.position &&
          other.workoutId == this.workoutId &&
          other.since == this.since);
}

class UpcomingWorkoutsCompanion extends UpdateCompanion<UpcomingWorkoutRow> {
  final Value<int> routineId;
  final Value<int> position;
  final Value<int> workoutId;
  final Value<String> since;
  final Value<int> rowid;
  const UpcomingWorkoutsCompanion({
    this.routineId = const Value.absent(),
    this.position = const Value.absent(),
    this.workoutId = const Value.absent(),
    this.since = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UpcomingWorkoutsCompanion.insert({
    required int routineId,
    required int position,
    required int workoutId,
    required String since,
    this.rowid = const Value.absent(),
  }) : routineId = Value(routineId),
       position = Value(position),
       workoutId = Value(workoutId),
       since = Value(since);
  static Insertable<UpcomingWorkoutRow> custom({
    Expression<int>? routineId,
    Expression<int>? position,
    Expression<int>? workoutId,
    Expression<String>? since,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (routineId != null) 'routine_id': routineId,
      if (position != null) 'position': position,
      if (workoutId != null) 'workout_id': workoutId,
      if (since != null) 'since': since,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UpcomingWorkoutsCompanion copyWith({
    Value<int>? routineId,
    Value<int>? position,
    Value<int>? workoutId,
    Value<String>? since,
    Value<int>? rowid,
  }) {
    return UpcomingWorkoutsCompanion(
      routineId: routineId ?? this.routineId,
      position: position ?? this.position,
      workoutId: workoutId ?? this.workoutId,
      since: since ?? this.since,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (routineId.present) {
      map['routine_id'] = Variable<int>(routineId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (workoutId.present) {
      map['workout_id'] = Variable<int>(workoutId.value);
    }
    if (since.present) {
      map['since'] = Variable<String>(since.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UpcomingWorkoutsCompanion(')
          ..write('routineId: $routineId, ')
          ..write('position: $position, ')
          ..write('workoutId: $workoutId, ')
          ..write('since: $since, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $RoutinesTable routines = $RoutinesTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $BodyWeightsTable bodyWeights = $BodyWeightsTable(this);
  late final $WorkoutsTable workouts = $WorkoutsTable(this);
  late final $WorkoutExercisesTable workoutExercises = $WorkoutExercisesTable(
    this,
  );
  late final $RoutineWeekdaysTable routineWeekdays = $RoutineWeekdaysTable(
    this,
  );
  late final $TrainingSlotsTable trainingSlots = $TrainingSlotsTable(this);
  late final $ExerciseStartsTable exerciseStarts = $ExerciseStartsTable(this);
  late final $SessionsTable sessions = $SessionsTable(this);
  late final $ExerciseLogsTable exerciseLogs = $ExerciseLogsTable(this);
  late final $SetLogsTable setLogs = $SetLogsTable(this);
  late final $SprintIntervalTargetsTable sprintIntervalTargets =
      $SprintIntervalTargetsTable(this);
  late final $WorkoutSetTargetsTable workoutSetTargets =
      $WorkoutSetTargetsTable(this);
  late final $DayPicksTable dayPicks = $DayPicksTable(this);
  late final $CustomExercisesTable customExercises = $CustomExercisesTable(
    this,
  );
  late final $ScheduleAdjustmentsTable scheduleAdjustments =
      $ScheduleAdjustmentsTable(this);
  late final $NextAdjustmentsTable nextAdjustments = $NextAdjustmentsTable(
    this,
  );
  late final $SessionNotesTable sessionNotes = $SessionNotesTable(this);
  late final $DayPlanExercisesTable dayPlanExercises = $DayPlanExercisesTable(
    this,
  );
  late final $DayHistoryTable dayHistory = $DayHistoryTable(this);
  late final $EquipmentItemsTable equipmentItems = $EquipmentItemsTable(this);
  late final $ExerciseEquipmentTable exerciseEquipment =
      $ExerciseEquipmentTable(this);
  late final $UpcomingWorkoutsTable upcomingWorkouts = $UpcomingWorkoutsTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    routines,
    appSettings,
    bodyWeights,
    workouts,
    workoutExercises,
    routineWeekdays,
    trainingSlots,
    exerciseStarts,
    sessions,
    exerciseLogs,
    setLogs,
    sprintIntervalTargets,
    workoutSetTargets,
    dayPicks,
    customExercises,
    scheduleAdjustments,
    nextAdjustments,
    sessionNotes,
    dayPlanExercises,
    dayHistory,
    equipmentItems,
    exerciseEquipment,
    upcomingWorkouts,
  ];
}

typedef $$RoutinesTableCreateCompanionBuilder = RoutinesCompanion Function({
  Value<int> id,
  required String name,
  Value<DateTime> createdAt,
  Value<String?> anchorMonday,
  Value<String> kind,
  Value<bool> incrementsEnabled,
  Value<double> incrementAmount,
  Value<String> incrementUnit,
  Value<int> restSeconds,
  Value<int> weekStart,
  Value<int> exerciseRestSeconds,
  Value<String> progressionMode,
  Value<String> volumeTarget,
  Value<int> volumeStep,
  Value<int?> volumeMaxReps,
  Value<bool> deloadEnabled,
  Value<int> deloadAfter,
  Value<double> deloadPercent,
  Value<double> rpeTarget,
  Value<String> rpeAdjust,
  Value<double> rpeKgPerPoint,
  Value<int> rpeRepsPerPoint,
});
typedef $$RoutinesTableUpdateCompanionBuilder = RoutinesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<DateTime> createdAt,
  Value<String?> anchorMonday,
  Value<String> kind,
  Value<bool> incrementsEnabled,
  Value<double> incrementAmount,
  Value<String> incrementUnit,
  Value<int> restSeconds,
  Value<int> weekStart,
  Value<int> exerciseRestSeconds,
  Value<String> progressionMode,
  Value<String> volumeTarget,
  Value<int> volumeStep,
  Value<int?> volumeMaxReps,
  Value<bool> deloadEnabled,
  Value<int> deloadAfter,
  Value<double> deloadPercent,
  Value<double> rpeTarget,
  Value<String> rpeAdjust,
  Value<double> rpeKgPerPoint,
  Value<int> rpeRepsPerPoint,
});

final class $$RoutinesTableReferences
    extends BaseReferences<_$AppDatabase, $RoutinesTable, Routine> {
  $$RoutinesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$AppSettingsTable, List<AppSetting>>
  _appSettingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.appSettings,
    aliasName: 'routines__id__app_settings__current_routine_id',
  );

  $$AppSettingsTableProcessedTableManager get appSettingsRefs {
    final manager = $$AppSettingsTableTableManager(
      $_db,
      $_db.appSettings,
    ).filter((f) => f.currentRoutineId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_appSettingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WorkoutsTable, List<Workout>> _workoutsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.workouts,
    aliasName: 'routines__id__workouts__routine_id',
  );

  $$WorkoutsTableProcessedTableManager get workoutsRefs {
    final manager = $$WorkoutsTableTableManager(
      $_db,
      $_db.workouts,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_workoutsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RoutineWeekdaysTable, List<RoutineWeekday>>
  _routineWeekdaysRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.routineWeekdays,
    aliasName: 'routines__id__routine_weekdays__routine_id',
  );

  $$RoutineWeekdaysTableProcessedTableManager get routineWeekdaysRefs {
    final manager = $$RoutineWeekdaysTableTableManager(
      $_db,
      $_db.routineWeekdays,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _routineWeekdaysRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TrainingSlotsTable, List<TrainingSlot>>
  _trainingSlotsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.trainingSlots,
    aliasName: 'routines__id__training_slots__routine_id',
  );

  $$TrainingSlotsTableProcessedTableManager get trainingSlotsRefs {
    final manager = $$TrainingSlotsTableTableManager(
      $_db,
      $_db.trainingSlots,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_trainingSlotsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExerciseStartsTable, List<ExerciseStart>>
  _exerciseStartsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.exerciseStarts,
    aliasName: 'routines__id__exercise_starts__routine_id',
  );

  $$ExerciseStartsTableProcessedTableManager get exerciseStartsRefs {
    final manager = $$ExerciseStartsTableTableManager(
      $_db,
      $_db.exerciseStarts,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_exerciseStartsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SessionsTable, List<Session>> _sessionsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.sessions,
    aliasName: 'routines__id__sessions__routine_id',
  );

  $$SessionsTableProcessedTableManager get sessionsRefs {
    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DayPicksTable, List<DayPick>> _dayPicksRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.dayPicks,
    aliasName: 'routines__id__day_picks__routine_id',
  );

  $$DayPicksTableProcessedTableManager get dayPicksRefs {
    final manager = $$DayPicksTableTableManager(
      $_db,
      $_db.dayPicks,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_dayPicksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ScheduleAdjustmentsTable,
    List<ScheduleAdjustment>
  >
  _scheduleAdjustmentsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.scheduleAdjustments,
        aliasName: 'routines__id__schedule_adjustments__routine_id',
      );

  $$ScheduleAdjustmentsTableProcessedTableManager get scheduleAdjustmentsRefs {
    final manager = $$ScheduleAdjustmentsTableTableManager(
      $_db,
      $_db.scheduleAdjustments,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _scheduleAdjustmentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$NextAdjustmentsTable, List<NextAdjustment>>
  _nextAdjustmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.nextAdjustments,
    aliasName: 'routines__id__next_adjustments__routine_id',
  );

  $$NextAdjustmentsTableProcessedTableManager get nextAdjustmentsRefs {
    final manager = $$NextAdjustmentsTableTableManager(
      $_db,
      $_db.nextAdjustments,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _nextAdjustmentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SessionNotesTable, List<SessionNote>>
  _sessionNotesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sessionNotes,
    aliasName: 'routines__id__session_notes__routine_id',
  );

  $$SessionNotesTableProcessedTableManager get sessionNotesRefs {
    final manager = $$SessionNotesTableTableManager(
      $_db,
      $_db.sessionNotes,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessionNotesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$UpcomingWorkoutsTable, List<UpcomingWorkoutRow>>
  _upcomingWorkoutsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.upcomingWorkouts,
    aliasName: 'routines__id__upcoming_workouts__routine_id',
  );

  $$UpcomingWorkoutsTableProcessedTableManager get upcomingWorkoutsRefs {
    final manager = $$UpcomingWorkoutsTableTableManager(
      $_db,
      $_db.upcomingWorkouts,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _upcomingWorkoutsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RoutinesTableFilterComposer
    extends Composer<_$AppDatabase, $RoutinesTable> {
  $$RoutinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anchorMonday => $composableBuilder(
    column: $table.anchorMonday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get incrementsEnabled => $composableBuilder(
    column: $table.incrementsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get incrementAmount => $composableBuilder(
    column: $table.incrementAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get incrementUnit => $composableBuilder(
    column: $table.incrementUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekStart => $composableBuilder(
    column: $table.weekStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get exerciseRestSeconds => $composableBuilder(
    column: $table.exerciseRestSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get progressionMode => $composableBuilder(
    column: $table.progressionMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get volumeTarget => $composableBuilder(
    column: $table.volumeTarget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get volumeStep => $composableBuilder(
    column: $table.volumeStep,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get volumeMaxReps => $composableBuilder(
    column: $table.volumeMaxReps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deloadEnabled => $composableBuilder(
    column: $table.deloadEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deloadAfter => $composableBuilder(
    column: $table.deloadAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get deloadPercent => $composableBuilder(
    column: $table.deloadPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rpeTarget => $composableBuilder(
    column: $table.rpeTarget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rpeAdjust => $composableBuilder(
    column: $table.rpeAdjust,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rpeKgPerPoint => $composableBuilder(
    column: $table.rpeKgPerPoint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rpeRepsPerPoint => $composableBuilder(
    column: $table.rpeRepsPerPoint,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> appSettingsRefs(
    Expression<bool> Function($$AppSettingsTableFilterComposer f) f,
  ) {
    final $$AppSettingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appSettings,
      getReferencedColumn: (t) => t.currentRoutineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppSettingsTableFilterComposer(
            $db: $db,
            $table: $db.appSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> workoutsRefs(
    Expression<bool> Function($$WorkoutsTableFilterComposer f) f,
  ) {
    final $$WorkoutsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableFilterComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> routineWeekdaysRefs(
    Expression<bool> Function($$RoutineWeekdaysTableFilterComposer f) f,
  ) {
    final $$RoutineWeekdaysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routineWeekdays,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutineWeekdaysTableFilterComposer(
            $db: $db,
            $table: $db.routineWeekdays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> trainingSlotsRefs(
    Expression<bool> Function($$TrainingSlotsTableFilterComposer f) f,
  ) {
    final $$TrainingSlotsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trainingSlots,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrainingSlotsTableFilterComposer(
            $db: $db,
            $table: $db.trainingSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> exerciseStartsRefs(
    Expression<bool> Function($$ExerciseStartsTableFilterComposer f) f,
  ) {
    final $$ExerciseStartsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.exerciseStarts,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExerciseStartsTableFilterComposer(
            $db: $db,
            $table: $db.exerciseStarts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sessionsRefs(
    Expression<bool> Function($$SessionsTableFilterComposer f) f,
  ) {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dayPicksRefs(
    Expression<bool> Function($$DayPicksTableFilterComposer f) f,
  ) {
    final $$DayPicksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dayPicks,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayPicksTableFilterComposer(
            $db: $db,
            $table: $db.dayPicks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> scheduleAdjustmentsRefs(
    Expression<bool> Function($$ScheduleAdjustmentsTableFilterComposer f) f,
  ) {
    final $$ScheduleAdjustmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.scheduleAdjustments,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScheduleAdjustmentsTableFilterComposer(
            $db: $db,
            $table: $db.scheduleAdjustments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> nextAdjustmentsRefs(
    Expression<bool> Function($$NextAdjustmentsTableFilterComposer f) f,
  ) {
    final $$NextAdjustmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.nextAdjustments,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NextAdjustmentsTableFilterComposer(
            $db: $db,
            $table: $db.nextAdjustments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sessionNotesRefs(
    Expression<bool> Function($$SessionNotesTableFilterComposer f) f,
  ) {
    final $$SessionNotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionNotes,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionNotesTableFilterComposer(
            $db: $db,
            $table: $db.sessionNotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> upcomingWorkoutsRefs(
    Expression<bool> Function($$UpcomingWorkoutsTableFilterComposer f) f,
  ) {
    final $$UpcomingWorkoutsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.upcomingWorkouts,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UpcomingWorkoutsTableFilterComposer(
            $db: $db,
            $table: $db.upcomingWorkouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RoutinesTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutinesTable> {
  $$RoutinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anchorMonday => $composableBuilder(
    column: $table.anchorMonday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get incrementsEnabled => $composableBuilder(
    column: $table.incrementsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get incrementAmount => $composableBuilder(
    column: $table.incrementAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get incrementUnit => $composableBuilder(
    column: $table.incrementUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekStart => $composableBuilder(
    column: $table.weekStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get exerciseRestSeconds => $composableBuilder(
    column: $table.exerciseRestSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get progressionMode => $composableBuilder(
    column: $table.progressionMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get volumeTarget => $composableBuilder(
    column: $table.volumeTarget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get volumeStep => $composableBuilder(
    column: $table.volumeStep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get volumeMaxReps => $composableBuilder(
    column: $table.volumeMaxReps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deloadEnabled => $composableBuilder(
    column: $table.deloadEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deloadAfter => $composableBuilder(
    column: $table.deloadAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get deloadPercent => $composableBuilder(
    column: $table.deloadPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rpeTarget => $composableBuilder(
    column: $table.rpeTarget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rpeAdjust => $composableBuilder(
    column: $table.rpeAdjust,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rpeKgPerPoint => $composableBuilder(
    column: $table.rpeKgPerPoint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rpeRepsPerPoint => $composableBuilder(
    column: $table.rpeRepsPerPoint,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RoutinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutinesTable> {
  $$RoutinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get anchorMonday => $composableBuilder(
    column: $table.anchorMonday,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<bool> get incrementsEnabled => $composableBuilder(
    column: $table.incrementsEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<double> get incrementAmount => $composableBuilder(
    column: $table.incrementAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get incrementUnit => $composableBuilder(
    column: $table.incrementUnit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weekStart =>
      $composableBuilder(column: $table.weekStart, builder: (column) => column);

  GeneratedColumn<int> get exerciseRestSeconds => $composableBuilder(
    column: $table.exerciseRestSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get progressionMode => $composableBuilder(
    column: $table.progressionMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get volumeTarget => $composableBuilder(
    column: $table.volumeTarget,
    builder: (column) => column,
  );

  GeneratedColumn<int> get volumeStep => $composableBuilder(
    column: $table.volumeStep,
    builder: (column) => column,
  );

  GeneratedColumn<int> get volumeMaxReps => $composableBuilder(
    column: $table.volumeMaxReps,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deloadEnabled => $composableBuilder(
    column: $table.deloadEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deloadAfter => $composableBuilder(
    column: $table.deloadAfter,
    builder: (column) => column,
  );

  GeneratedColumn<double> get deloadPercent => $composableBuilder(
    column: $table.deloadPercent,
    builder: (column) => column,
  );

  GeneratedColumn<double> get rpeTarget =>
      $composableBuilder(column: $table.rpeTarget, builder: (column) => column);

  GeneratedColumn<String> get rpeAdjust =>
      $composableBuilder(column: $table.rpeAdjust, builder: (column) => column);

  GeneratedColumn<double> get rpeKgPerPoint => $composableBuilder(
    column: $table.rpeKgPerPoint,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rpeRepsPerPoint => $composableBuilder(
    column: $table.rpeRepsPerPoint,
    builder: (column) => column,
  );

  Expression<T> appSettingsRefs<T extends Object>(
    Expression<T> Function($$AppSettingsTableAnnotationComposer a) f,
  ) {
    final $$AppSettingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appSettings,
      getReferencedColumn: (t) => t.currentRoutineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppSettingsTableAnnotationComposer(
            $db: $db,
            $table: $db.appSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> workoutsRefs<T extends Object>(
    Expression<T> Function($$WorkoutsTableAnnotationComposer a) f,
  ) {
    final $$WorkoutsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableAnnotationComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> routineWeekdaysRefs<T extends Object>(
    Expression<T> Function($$RoutineWeekdaysTableAnnotationComposer a) f,
  ) {
    final $$RoutineWeekdaysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routineWeekdays,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutineWeekdaysTableAnnotationComposer(
            $db: $db,
            $table: $db.routineWeekdays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> trainingSlotsRefs<T extends Object>(
    Expression<T> Function($$TrainingSlotsTableAnnotationComposer a) f,
  ) {
    final $$TrainingSlotsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trainingSlots,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrainingSlotsTableAnnotationComposer(
            $db: $db,
            $table: $db.trainingSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> exerciseStartsRefs<T extends Object>(
    Expression<T> Function($$ExerciseStartsTableAnnotationComposer a) f,
  ) {
    final $$ExerciseStartsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.exerciseStarts,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExerciseStartsTableAnnotationComposer(
            $db: $db,
            $table: $db.exerciseStarts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sessionsRefs<T extends Object>(
    Expression<T> Function($$SessionsTableAnnotationComposer a) f,
  ) {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> dayPicksRefs<T extends Object>(
    Expression<T> Function($$DayPicksTableAnnotationComposer a) f,
  ) {
    final $$DayPicksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dayPicks,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayPicksTableAnnotationComposer(
            $db: $db,
            $table: $db.dayPicks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> scheduleAdjustmentsRefs<T extends Object>(
    Expression<T> Function($$ScheduleAdjustmentsTableAnnotationComposer a) f,
  ) {
    final $$ScheduleAdjustmentsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.scheduleAdjustments,
          getReferencedColumn: (t) => t.routineId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScheduleAdjustmentsTableAnnotationComposer(
                $db: $db,
                $table: $db.scheduleAdjustments,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> nextAdjustmentsRefs<T extends Object>(
    Expression<T> Function($$NextAdjustmentsTableAnnotationComposer a) f,
  ) {
    final $$NextAdjustmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.nextAdjustments,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NextAdjustmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.nextAdjustments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sessionNotesRefs<T extends Object>(
    Expression<T> Function($$SessionNotesTableAnnotationComposer a) f,
  ) {
    final $$SessionNotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionNotes,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionNotesTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionNotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> upcomingWorkoutsRefs<T extends Object>(
    Expression<T> Function($$UpcomingWorkoutsTableAnnotationComposer a) f,
  ) {
    final $$UpcomingWorkoutsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.upcomingWorkouts,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UpcomingWorkoutsTableAnnotationComposer(
            $db: $db,
            $table: $db.upcomingWorkouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RoutinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutinesTable,
          Routine,
          $$RoutinesTableFilterComposer,
          $$RoutinesTableOrderingComposer,
          $$RoutinesTableAnnotationComposer,
          $$RoutinesTableCreateCompanionBuilder,
          $$RoutinesTableUpdateCompanionBuilder,
          (Routine, $$RoutinesTableReferences),
          Routine,
          PrefetchHooks Function({
            bool appSettingsRefs,
            bool workoutsRefs,
            bool routineWeekdaysRefs,
            bool trainingSlotsRefs,
            bool exerciseStartsRefs,
            bool sessionsRefs,
            bool dayPicksRefs,
            bool scheduleAdjustmentsRefs,
            bool nextAdjustmentsRefs,
            bool sessionNotesRefs,
            bool upcomingWorkoutsRefs,
          })
        > {
  $$RoutinesTableTableManager(_$AppDatabase db, $RoutinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> anchorMonday = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<bool> incrementsEnabled = const Value.absent(),
                Value<double> incrementAmount = const Value.absent(),
                Value<String> incrementUnit = const Value.absent(),
                Value<int> restSeconds = const Value.absent(),
                Value<int> weekStart = const Value.absent(),
                Value<int> exerciseRestSeconds = const Value.absent(),
                Value<String> progressionMode = const Value.absent(),
                Value<String> volumeTarget = const Value.absent(),
                Value<int> volumeStep = const Value.absent(),
                Value<int?> volumeMaxReps = const Value.absent(),
                Value<bool> deloadEnabled = const Value.absent(),
                Value<int> deloadAfter = const Value.absent(),
                Value<double> deloadPercent = const Value.absent(),
                Value<double> rpeTarget = const Value.absent(),
                Value<String> rpeAdjust = const Value.absent(),
                Value<double> rpeKgPerPoint = const Value.absent(),
                Value<int> rpeRepsPerPoint = const Value.absent(),
              }) => RoutinesCompanion(
                id: id,
                name: name,
                createdAt: createdAt,
                anchorMonday: anchorMonday,
                kind: kind,
                incrementsEnabled: incrementsEnabled,
                incrementAmount: incrementAmount,
                incrementUnit: incrementUnit,
                restSeconds: restSeconds,
                weekStart: weekStart,
                exerciseRestSeconds: exerciseRestSeconds,
                progressionMode: progressionMode,
                volumeTarget: volumeTarget,
                volumeStep: volumeStep,
                volumeMaxReps: volumeMaxReps,
                deloadEnabled: deloadEnabled,
                deloadAfter: deloadAfter,
                deloadPercent: deloadPercent,
                rpeTarget: rpeTarget,
                rpeAdjust: rpeAdjust,
                rpeKgPerPoint: rpeKgPerPoint,
                rpeRepsPerPoint: rpeRepsPerPoint,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> anchorMonday = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<bool> incrementsEnabled = const Value.absent(),
                Value<double> incrementAmount = const Value.absent(),
                Value<String> incrementUnit = const Value.absent(),
                Value<int> restSeconds = const Value.absent(),
                Value<int> weekStart = const Value.absent(),
                Value<int> exerciseRestSeconds = const Value.absent(),
                Value<String> progressionMode = const Value.absent(),
                Value<String> volumeTarget = const Value.absent(),
                Value<int> volumeStep = const Value.absent(),
                Value<int?> volumeMaxReps = const Value.absent(),
                Value<bool> deloadEnabled = const Value.absent(),
                Value<int> deloadAfter = const Value.absent(),
                Value<double> deloadPercent = const Value.absent(),
                Value<double> rpeTarget = const Value.absent(),
                Value<String> rpeAdjust = const Value.absent(),
                Value<double> rpeKgPerPoint = const Value.absent(),
                Value<int> rpeRepsPerPoint = const Value.absent(),
              }) => RoutinesCompanion.insert(
                id: id,
                name: name,
                createdAt: createdAt,
                anchorMonday: anchorMonday,
                kind: kind,
                incrementsEnabled: incrementsEnabled,
                incrementAmount: incrementAmount,
                incrementUnit: incrementUnit,
                restSeconds: restSeconds,
                weekStart: weekStart,
                exerciseRestSeconds: exerciseRestSeconds,
                progressionMode: progressionMode,
                volumeTarget: volumeTarget,
                volumeStep: volumeStep,
                volumeMaxReps: volumeMaxReps,
                deloadEnabled: deloadEnabled,
                deloadAfter: deloadAfter,
                deloadPercent: deloadPercent,
                rpeTarget: rpeTarget,
                rpeAdjust: rpeAdjust,
                rpeKgPerPoint: rpeKgPerPoint,
                rpeRepsPerPoint: rpeRepsPerPoint,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoutinesTable, Routine>(table),
                  $$RoutinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                appSettingsRefs = false,
                workoutsRefs = false,
                routineWeekdaysRefs = false,
                trainingSlotsRefs = false,
                exerciseStartsRefs = false,
                sessionsRefs = false,
                dayPicksRefs = false,
                scheduleAdjustmentsRefs = false,
                nextAdjustmentsRefs = false,
                sessionNotesRefs = false,
                upcomingWorkoutsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (appSettingsRefs) db.appSettings,
                    if (workoutsRefs) db.workouts,
                    if (routineWeekdaysRefs) db.routineWeekdays,
                    if (trainingSlotsRefs) db.trainingSlots,
                    if (exerciseStartsRefs) db.exerciseStarts,
                    if (sessionsRefs) db.sessions,
                    if (dayPicksRefs) db.dayPicks,
                    if (scheduleAdjustmentsRefs) db.scheduleAdjustments,
                    if (nextAdjustmentsRefs) db.nextAdjustments,
                    if (sessionNotesRefs) db.sessionNotes,
                    if (upcomingWorkoutsRefs) db.upcomingWorkouts,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (appSettingsRefs)
                        await $_getPrefetchedDataByColumns<
                          Routine,
                          $RoutinesTable,
                          AppSetting,
                          $AppSettingsTable
                        >(
                          currentTable: table,
                          referencedTable: $$RoutinesTableReferences
                              ._appSettingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RoutinesTableReferences(
                                db,
                                table,
                                p0,
                              ).appSettingsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'current_routine_id',
                          typedResults: items,
                        ),
                      if (workoutsRefs)
                        await $_getPrefetchedDataByColumns<
                          Routine,
                          $RoutinesTable,
                          Workout,
                          $WorkoutsTable
                        >(
                          currentTable: table,
                          referencedTable: $$RoutinesTableReferences
                              ._workoutsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RoutinesTableReferences(
                                db,
                                table,
                                p0,
                              ).workoutsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'routine_id',
                          typedResults: items,
                        ),
                      if (routineWeekdaysRefs)
                        await $_getPrefetchedDataByColumns<
                          Routine,
                          $RoutinesTable,
                          RoutineWeekday,
                          $RoutineWeekdaysTable
                        >(
                          currentTable: table,
                          referencedTable: $$RoutinesTableReferences
                              ._routineWeekdaysRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RoutinesTableReferences(
                                db,
                                table,
                                p0,
                              ).routineWeekdaysRefs,
                          currentColumn: 'id',
                          referencedColumn: 'routine_id',
                          typedResults: items,
                        ),
                      if (trainingSlotsRefs)
                        await $_getPrefetchedDataByColumns<
                          Routine,
                          $RoutinesTable,
                          TrainingSlot,
                          $TrainingSlotsTable
                        >(
                          currentTable: table,
                          referencedTable: $$RoutinesTableReferences
                              ._trainingSlotsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RoutinesTableReferences(
                                db,
                                table,
                                p0,
                              ).trainingSlotsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'routine_id',
                          typedResults: items,
                        ),
                      if (exerciseStartsRefs)
                        await $_getPrefetchedDataByColumns<
                          Routine,
                          $RoutinesTable,
                          ExerciseStart,
                          $ExerciseStartsTable
                        >(
                          currentTable: table,
                          referencedTable: $$RoutinesTableReferences
                              ._exerciseStartsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RoutinesTableReferences(
                                db,
                                table,
                                p0,
                              ).exerciseStartsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'routine_id',
                          typedResults: items,
                        ),
                      if (sessionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Routine,
                          $RoutinesTable,
                          Session,
                          $SessionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$RoutinesTableReferences
                              ._sessionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RoutinesTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'routine_id',
                          typedResults: items,
                        ),
                      if (dayPicksRefs)
                        await $_getPrefetchedDataByColumns<
                          Routine,
                          $RoutinesTable,
                          DayPick,
                          $DayPicksTable
                        >(
                          currentTable: table,
                          referencedTable: $$RoutinesTableReferences
                              ._dayPicksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RoutinesTableReferences(
                                db,
                                table,
                                p0,
                              ).dayPicksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'routine_id',
                          typedResults: items,
                        ),
                      if (scheduleAdjustmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Routine,
                          $RoutinesTable,
                          ScheduleAdjustment,
                          $ScheduleAdjustmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$RoutinesTableReferences
                              ._scheduleAdjustmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RoutinesTableReferences(
                                db,
                                table,
                                p0,
                              ).scheduleAdjustmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'routine_id',
                          typedResults: items,
                        ),
                      if (nextAdjustmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Routine,
                          $RoutinesTable,
                          NextAdjustment,
                          $NextAdjustmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$RoutinesTableReferences
                              ._nextAdjustmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RoutinesTableReferences(
                                db,
                                table,
                                p0,
                              ).nextAdjustmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'routine_id',
                          typedResults: items,
                        ),
                      if (sessionNotesRefs)
                        await $_getPrefetchedDataByColumns<
                          Routine,
                          $RoutinesTable,
                          SessionNote,
                          $SessionNotesTable
                        >(
                          currentTable: table,
                          referencedTable: $$RoutinesTableReferences
                              ._sessionNotesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RoutinesTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionNotesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'routine_id',
                          typedResults: items,
                        ),
                      if (upcomingWorkoutsRefs)
                        await $_getPrefetchedDataByColumns<
                          Routine,
                          $RoutinesTable,
                          UpcomingWorkoutRow,
                          $UpcomingWorkoutsTable
                        >(
                          currentTable: table,
                          referencedTable: $$RoutinesTableReferences
                              ._upcomingWorkoutsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RoutinesTableReferences(
                                db,
                                table,
                                p0,
                              ).upcomingWorkoutsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'routine_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RoutinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutinesTable,
      Routine,
      $$RoutinesTableFilterComposer,
      $$RoutinesTableOrderingComposer,
      $$RoutinesTableAnnotationComposer,
      $$RoutinesTableCreateCompanionBuilder,
      $$RoutinesTableUpdateCompanionBuilder,
      (Routine, $$RoutinesTableReferences),
      Routine,
      PrefetchHooks Function({
        bool appSettingsRefs,
        bool workoutsRefs,
        bool routineWeekdaysRefs,
        bool trainingSlotsRefs,
        bool exerciseStartsRefs,
        bool sessionsRefs,
        bool dayPicksRefs,
        bool scheduleAdjustmentsRefs,
        bool nextAdjustmentsRefs,
        bool sessionNotesRefs,
        bool upcomingWorkoutsRefs,
      })
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<int?> currentRoutineId,
      Value<bool> advancedMode,
      Value<double> barKg,
      Value<String> platesKg,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<int?> currentRoutineId,
      Value<bool> advancedMode,
      Value<double> barKg,
      Value<String> platesKg,
    });

final class $$AppSettingsTableReferences
    extends BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting> {
  $$AppSettingsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RoutinesTable _currentRoutineIdTable(_$AppDatabase db) =>
      db.routines.createAlias('app_settings__current_routine_id__routines__id');

  $$RoutinesTableProcessedTableManager? get currentRoutineId {
    final $_column = $_itemColumn<int>('current_routine_id');
    if ($_column == null) return null;
    final manager = $$RoutinesTableTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_currentRoutineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get advancedMode => $composableBuilder(
    column: $table.advancedMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get barKg => $composableBuilder(
    column: $table.barKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get platesKg => $composableBuilder(
    column: $table.platesKg,
    builder: (column) => ColumnFilters(column),
  );

  $$RoutinesTableFilterComposer get currentRoutineId {
    final $$RoutinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currentRoutineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get advancedMode => $composableBuilder(
    column: $table.advancedMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get barKg => $composableBuilder(
    column: $table.barKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get platesKg => $composableBuilder(
    column: $table.platesKg,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoutinesTableOrderingComposer get currentRoutineId {
    final $$RoutinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currentRoutineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get advancedMode => $composableBuilder(
    column: $table.advancedMode,
    builder: (column) => column,
  );

  GeneratedColumn<double> get barKg =>
      $composableBuilder(column: $table.barKg, builder: (column) => column);

  GeneratedColumn<String> get platesKg =>
      $composableBuilder(column: $table.platesKg, builder: (column) => column);

  $$RoutinesTableAnnotationComposer get currentRoutineId {
    final $$RoutinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currentRoutineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (AppSetting, $$AppSettingsTableReferences),
          AppSetting,
          PrefetchHooks Function({bool currentRoutineId})
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> currentRoutineId = const Value.absent(),
                Value<bool> advancedMode = const Value.absent(),
                Value<double> barKg = const Value.absent(),
                Value<String> platesKg = const Value.absent(),
              }) => AppSettingsCompanion(
                id: id,
                currentRoutineId: currentRoutineId,
                advancedMode: advancedMode,
                barKg: barKg,
                platesKg: platesKg,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> currentRoutineId = const Value.absent(),
                Value<bool> advancedMode = const Value.absent(),
                Value<double> barKg = const Value.absent(),
                Value<String> platesKg = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                id: id,
                currentRoutineId: currentRoutineId,
                advancedMode: advancedMode,
                barKg: barKg,
                platesKg: platesKg,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSetting>(table),
                  $$AppSettingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({currentRoutineId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (currentRoutineId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.currentRoutineId,
                        referencedTable: $$AppSettingsTableReferences
                            ._currentRoutineIdTable(db),
                        referencedColumn: $$AppSettingsTableReferences
                            ._currentRoutineIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (AppSetting, $$AppSettingsTableReferences),
      AppSetting,
      PrefetchHooks Function({bool currentRoutineId})
    >;
typedef $$BodyWeightsTableCreateCompanionBuilder =
    BodyWeightsCompanion Function({
      required String day,
      required double weightKg,
      Value<String> source,
      Value<int> rowid,
    });
typedef $$BodyWeightsTableUpdateCompanionBuilder =
    BodyWeightsCompanion Function({
      Value<String> day,
      Value<double> weightKg,
      Value<String> source,
      Value<int> rowid,
    });

class $$BodyWeightsTableFilterComposer
    extends Composer<_$AppDatabase, $BodyWeightsTable> {
  $$BodyWeightsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BodyWeightsTableOrderingComposer
    extends Composer<_$AppDatabase, $BodyWeightsTable> {
  $$BodyWeightsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BodyWeightsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BodyWeightsTable> {
  $$BodyWeightsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$BodyWeightsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BodyWeightsTable,
          BodyWeight,
          $$BodyWeightsTableFilterComposer,
          $$BodyWeightsTableOrderingComposer,
          $$BodyWeightsTableAnnotationComposer,
          $$BodyWeightsTableCreateCompanionBuilder,
          $$BodyWeightsTableUpdateCompanionBuilder,
          (
            BodyWeight,
            BaseReferences<_$AppDatabase, $BodyWeightsTable, BodyWeight>,
          ),
          BodyWeight,
          PrefetchHooks Function()
        > {
  $$BodyWeightsTableTableManager(_$AppDatabase db, $BodyWeightsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BodyWeightsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BodyWeightsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BodyWeightsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<double> weightKg = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BodyWeightsCompanion(
                day: day,
                weightKg: weightKg,
                source: source,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required double weightKg,
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BodyWeightsCompanion.insert(
                day: day,
                weightKg: weightKg,
                source: source,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BodyWeightsTable, BodyWeight>(table),
                  BaseReferences<_$AppDatabase, $BodyWeightsTable, BodyWeight>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BodyWeightsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BodyWeightsTable,
      BodyWeight,
      $$BodyWeightsTableFilterComposer,
      $$BodyWeightsTableOrderingComposer,
      $$BodyWeightsTableAnnotationComposer,
      $$BodyWeightsTableCreateCompanionBuilder,
      $$BodyWeightsTableUpdateCompanionBuilder,
      (
        BodyWeight,
        BaseReferences<_$AppDatabase, $BodyWeightsTable, BodyWeight>,
      ),
      BodyWeight,
      PrefetchHooks Function()
    >;
typedef $$WorkoutsTableCreateCompanionBuilder = WorkoutsCompanion Function({
  Value<int> id,
  required int routineId,
  required String name,
  required int position,
  Value<int?> setRestSeconds,
  Value<int?> exerciseRestSeconds,
});
typedef $$WorkoutsTableUpdateCompanionBuilder = WorkoutsCompanion Function({
  Value<int> id,
  Value<int> routineId,
  Value<String> name,
  Value<int> position,
  Value<int?> setRestSeconds,
  Value<int?> exerciseRestSeconds,
});

final class $$WorkoutsTableReferences
    extends BaseReferences<_$AppDatabase, $WorkoutsTable, Workout> {
  $$WorkoutsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RoutinesTable _routineIdTable(_$AppDatabase db) =>
      db.routines.createAlias('workouts__routine_id__routines__id');

  $$RoutinesTableProcessedTableManager get routineId {
    final $_column = $_itemColumn<int>('routine_id')!;

    final manager = $$RoutinesTableTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$WorkoutExercisesTable, List<WorkoutExercise>>
  _workoutExercisesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.workoutExercises,
    aliasName: 'workouts__id__workout_exercises__workout_id',
  );

  $$WorkoutExercisesTableProcessedTableManager get workoutExercisesRefs {
    final manager = $$WorkoutExercisesTableTableManager(
      $_db,
      $_db.workoutExercises,
    ).filter((f) => f.workoutId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _workoutExercisesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RoutineWeekdaysTable, List<RoutineWeekday>>
  _routineWeekdaysRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.routineWeekdays,
    aliasName: 'workouts__id__routine_weekdays__workout_id',
  );

  $$RoutineWeekdaysTableProcessedTableManager get routineWeekdaysRefs {
    final manager = $$RoutineWeekdaysTableTableManager(
      $_db,
      $_db.routineWeekdays,
    ).filter((f) => f.workoutId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _routineWeekdaysRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TrainingSlotsTable, List<TrainingSlot>>
  _trainingSlotsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.trainingSlots,
    aliasName: 'workouts__id__training_slots__workout_id',
  );

  $$TrainingSlotsTableProcessedTableManager get trainingSlotsRefs {
    final manager = $$TrainingSlotsTableTableManager(
      $_db,
      $_db.trainingSlots,
    ).filter((f) => f.workoutId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_trainingSlotsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SessionsTable, List<Session>> _sessionsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.sessions,
    aliasName: 'workouts__id__sessions__workout_id',
  );

  $$SessionsTableProcessedTableManager get sessionsRefs {
    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.workoutId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DayPicksTable, List<DayPick>> _dayPicksRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.dayPicks,
    aliasName: 'workouts__id__day_picks__workout_id',
  );

  $$DayPicksTableProcessedTableManager get dayPicksRefs {
    final manager = $$DayPicksTableTableManager(
      $_db,
      $_db.dayPicks,
    ).filter((f) => f.workoutId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_dayPicksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$NextAdjustmentsTable, List<NextAdjustment>>
  _nextAdjustmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.nextAdjustments,
    aliasName: 'workouts__id__next_adjustments__workout_id',
  );

  $$NextAdjustmentsTableProcessedTableManager get nextAdjustmentsRefs {
    final manager = $$NextAdjustmentsTableTableManager(
      $_db,
      $_db.nextAdjustments,
    ).filter((f) => f.workoutId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _nextAdjustmentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$UpcomingWorkoutsTable, List<UpcomingWorkoutRow>>
  _upcomingWorkoutsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.upcomingWorkouts,
    aliasName: 'workouts__id__upcoming_workouts__workout_id',
  );

  $$UpcomingWorkoutsTableProcessedTableManager get upcomingWorkoutsRefs {
    final manager = $$UpcomingWorkoutsTableTableManager(
      $_db,
      $_db.upcomingWorkouts,
    ).filter((f) => f.workoutId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _upcomingWorkoutsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkoutsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutsTable> {
  $$WorkoutsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get setRestSeconds => $composableBuilder(
    column: $table.setRestSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get exerciseRestSeconds => $composableBuilder(
    column: $table.exerciseRestSeconds,
    builder: (column) => ColumnFilters(column),
  );

  $$RoutinesTableFilterComposer get routineId {
    final $$RoutinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> workoutExercisesRefs(
    Expression<bool> Function($$WorkoutExercisesTableFilterComposer f) f,
  ) {
    final $$WorkoutExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutExercises,
      getReferencedColumn: (t) => t.workoutId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutExercisesTableFilterComposer(
            $db: $db,
            $table: $db.workoutExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> routineWeekdaysRefs(
    Expression<bool> Function($$RoutineWeekdaysTableFilterComposer f) f,
  ) {
    final $$RoutineWeekdaysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routineWeekdays,
      getReferencedColumn: (t) => t.workoutId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutineWeekdaysTableFilterComposer(
            $db: $db,
            $table: $db.routineWeekdays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> trainingSlotsRefs(
    Expression<bool> Function($$TrainingSlotsTableFilterComposer f) f,
  ) {
    final $$TrainingSlotsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trainingSlots,
      getReferencedColumn: (t) => t.workoutId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrainingSlotsTableFilterComposer(
            $db: $db,
            $table: $db.trainingSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sessionsRefs(
    Expression<bool> Function($$SessionsTableFilterComposer f) f,
  ) {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.workoutId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dayPicksRefs(
    Expression<bool> Function($$DayPicksTableFilterComposer f) f,
  ) {
    final $$DayPicksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dayPicks,
      getReferencedColumn: (t) => t.workoutId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayPicksTableFilterComposer(
            $db: $db,
            $table: $db.dayPicks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> nextAdjustmentsRefs(
    Expression<bool> Function($$NextAdjustmentsTableFilterComposer f) f,
  ) {
    final $$NextAdjustmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.nextAdjustments,
      getReferencedColumn: (t) => t.workoutId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NextAdjustmentsTableFilterComposer(
            $db: $db,
            $table: $db.nextAdjustments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> upcomingWorkoutsRefs(
    Expression<bool> Function($$UpcomingWorkoutsTableFilterComposer f) f,
  ) {
    final $$UpcomingWorkoutsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.upcomingWorkouts,
      getReferencedColumn: (t) => t.workoutId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UpcomingWorkoutsTableFilterComposer(
            $db: $db,
            $table: $db.upcomingWorkouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutsTable> {
  $$WorkoutsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get setRestSeconds => $composableBuilder(
    column: $table.setRestSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get exerciseRestSeconds => $composableBuilder(
    column: $table.exerciseRestSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoutinesTableOrderingComposer get routineId {
    final $$RoutinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutsTable> {
  $$WorkoutsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get setRestSeconds => $composableBuilder(
    column: $table.setRestSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get exerciseRestSeconds => $composableBuilder(
    column: $table.exerciseRestSeconds,
    builder: (column) => column,
  );

  $$RoutinesTableAnnotationComposer get routineId {
    final $$RoutinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> workoutExercisesRefs<T extends Object>(
    Expression<T> Function($$WorkoutExercisesTableAnnotationComposer a) f,
  ) {
    final $$WorkoutExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutExercises,
      getReferencedColumn: (t) => t.workoutId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> routineWeekdaysRefs<T extends Object>(
    Expression<T> Function($$RoutineWeekdaysTableAnnotationComposer a) f,
  ) {
    final $$RoutineWeekdaysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routineWeekdays,
      getReferencedColumn: (t) => t.workoutId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutineWeekdaysTableAnnotationComposer(
            $db: $db,
            $table: $db.routineWeekdays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> trainingSlotsRefs<T extends Object>(
    Expression<T> Function($$TrainingSlotsTableAnnotationComposer a) f,
  ) {
    final $$TrainingSlotsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trainingSlots,
      getReferencedColumn: (t) => t.workoutId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrainingSlotsTableAnnotationComposer(
            $db: $db,
            $table: $db.trainingSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sessionsRefs<T extends Object>(
    Expression<T> Function($$SessionsTableAnnotationComposer a) f,
  ) {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.workoutId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> dayPicksRefs<T extends Object>(
    Expression<T> Function($$DayPicksTableAnnotationComposer a) f,
  ) {
    final $$DayPicksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dayPicks,
      getReferencedColumn: (t) => t.workoutId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayPicksTableAnnotationComposer(
            $db: $db,
            $table: $db.dayPicks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> nextAdjustmentsRefs<T extends Object>(
    Expression<T> Function($$NextAdjustmentsTableAnnotationComposer a) f,
  ) {
    final $$NextAdjustmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.nextAdjustments,
      getReferencedColumn: (t) => t.workoutId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NextAdjustmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.nextAdjustments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> upcomingWorkoutsRefs<T extends Object>(
    Expression<T> Function($$UpcomingWorkoutsTableAnnotationComposer a) f,
  ) {
    final $$UpcomingWorkoutsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.upcomingWorkouts,
      getReferencedColumn: (t) => t.workoutId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UpcomingWorkoutsTableAnnotationComposer(
            $db: $db,
            $table: $db.upcomingWorkouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutsTable,
          Workout,
          $$WorkoutsTableFilterComposer,
          $$WorkoutsTableOrderingComposer,
          $$WorkoutsTableAnnotationComposer,
          $$WorkoutsTableCreateCompanionBuilder,
          $$WorkoutsTableUpdateCompanionBuilder,
          (Workout, $$WorkoutsTableReferences),
          Workout,
          PrefetchHooks Function({
            bool routineId,
            bool workoutExercisesRefs,
            bool routineWeekdaysRefs,
            bool trainingSlotsRefs,
            bool sessionsRefs,
            bool dayPicksRefs,
            bool nextAdjustmentsRefs,
            bool upcomingWorkoutsRefs,
          })
        > {
  $$WorkoutsTableTableManager(_$AppDatabase db, $WorkoutsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> routineId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int?> setRestSeconds = const Value.absent(),
                Value<int?> exerciseRestSeconds = const Value.absent(),
              }) => WorkoutsCompanion(
                id: id,
                routineId: routineId,
                name: name,
                position: position,
                setRestSeconds: setRestSeconds,
                exerciseRestSeconds: exerciseRestSeconds,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int routineId,
                required String name,
                required int position,
                Value<int?> setRestSeconds = const Value.absent(),
                Value<int?> exerciseRestSeconds = const Value.absent(),
              }) => WorkoutsCompanion.insert(
                id: id,
                routineId: routineId,
                name: name,
                position: position,
                setRestSeconds: setRestSeconds,
                exerciseRestSeconds: exerciseRestSeconds,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutsTable, Workout>(table),
                  $$WorkoutsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                routineId = false,
                workoutExercisesRefs = false,
                routineWeekdaysRefs = false,
                trainingSlotsRefs = false,
                sessionsRefs = false,
                dayPicksRefs = false,
                nextAdjustmentsRefs = false,
                upcomingWorkoutsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (workoutExercisesRefs) db.workoutExercises,
                    if (routineWeekdaysRefs) db.routineWeekdays,
                    if (trainingSlotsRefs) db.trainingSlots,
                    if (sessionsRefs) db.sessions,
                    if (dayPicksRefs) db.dayPicks,
                    if (nextAdjustmentsRefs) db.nextAdjustments,
                    if (upcomingWorkoutsRefs) db.upcomingWorkouts,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (routineId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.routineId,
                            referencedTable: $$WorkoutsTableReferences
                                ._routineIdTable(db),
                            referencedColumn: $$WorkoutsTableReferences
                                ._routineIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (workoutExercisesRefs)
                        await $_getPrefetchedDataByColumns<
                          Workout,
                          $WorkoutsTable,
                          WorkoutExercise,
                          $WorkoutExercisesTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutsTableReferences
                              ._workoutExercisesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutsTableReferences(
                                db,
                                table,
                                p0,
                              ).workoutExercisesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'workout_id',
                          typedResults: items,
                        ),
                      if (routineWeekdaysRefs)
                        await $_getPrefetchedDataByColumns<
                          Workout,
                          $WorkoutsTable,
                          RoutineWeekday,
                          $RoutineWeekdaysTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutsTableReferences
                              ._routineWeekdaysRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutsTableReferences(
                                db,
                                table,
                                p0,
                              ).routineWeekdaysRefs,
                          currentColumn: 'id',
                          referencedColumn: 'workout_id',
                          typedResults: items,
                        ),
                      if (trainingSlotsRefs)
                        await $_getPrefetchedDataByColumns<
                          Workout,
                          $WorkoutsTable,
                          TrainingSlot,
                          $TrainingSlotsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutsTableReferences
                              ._trainingSlotsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutsTableReferences(
                                db,
                                table,
                                p0,
                              ).trainingSlotsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'workout_id',
                          typedResults: items,
                        ),
                      if (sessionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Workout,
                          $WorkoutsTable,
                          Session,
                          $SessionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutsTableReferences
                              ._sessionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutsTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'workout_id',
                          typedResults: items,
                        ),
                      if (dayPicksRefs)
                        await $_getPrefetchedDataByColumns<
                          Workout,
                          $WorkoutsTable,
                          DayPick,
                          $DayPicksTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutsTableReferences
                              ._dayPicksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutsTableReferences(
                                db,
                                table,
                                p0,
                              ).dayPicksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'workout_id',
                          typedResults: items,
                        ),
                      if (nextAdjustmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Workout,
                          $WorkoutsTable,
                          NextAdjustment,
                          $NextAdjustmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutsTableReferences
                              ._nextAdjustmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutsTableReferences(
                                db,
                                table,
                                p0,
                              ).nextAdjustmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'workout_id',
                          typedResults: items,
                        ),
                      if (upcomingWorkoutsRefs)
                        await $_getPrefetchedDataByColumns<
                          Workout,
                          $WorkoutsTable,
                          UpcomingWorkoutRow,
                          $UpcomingWorkoutsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutsTableReferences
                              ._upcomingWorkoutsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutsTableReferences(
                                db,
                                table,
                                p0,
                              ).upcomingWorkoutsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'workout_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WorkoutsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutsTable,
      Workout,
      $$WorkoutsTableFilterComposer,
      $$WorkoutsTableOrderingComposer,
      $$WorkoutsTableAnnotationComposer,
      $$WorkoutsTableCreateCompanionBuilder,
      $$WorkoutsTableUpdateCompanionBuilder,
      (Workout, $$WorkoutsTableReferences),
      Workout,
      PrefetchHooks Function({
        bool routineId,
        bool workoutExercisesRefs,
        bool routineWeekdaysRefs,
        bool trainingSlotsRefs,
        bool sessionsRefs,
        bool dayPicksRefs,
        bool nextAdjustmentsRefs,
        bool upcomingWorkoutsRefs,
      })
    >;
typedef $$WorkoutExercisesTableCreateCompanionBuilder =
    WorkoutExercisesCompanion Function({
      Value<int> id,
      required int workoutId,
      required int position,
      Value<int?> groupId,
      Value<int?> groupRestSeconds,
      required int sets,
      required int reps,
      Value<int?> repsMax,
      required Exercise exercise,
      Value<double?> targetWeightKg,
      Value<int?> targetMinutes,
      Value<double?> targetSpeedKmh,
      Value<int?> restSeconds,
      Value<double?> incrementAmount,
      Value<String?> incrementUnit,
      Value<int?> volumeStep,
      Value<String?> note,
      Value<bool?> timed,
      Value<int?> equipmentId,
    });
typedef $$WorkoutExercisesTableUpdateCompanionBuilder =
    WorkoutExercisesCompanion Function({
      Value<int> id,
      Value<int> workoutId,
      Value<int> position,
      Value<int?> groupId,
      Value<int?> groupRestSeconds,
      Value<int> sets,
      Value<int> reps,
      Value<int?> repsMax,
      Value<Exercise> exercise,
      Value<double?> targetWeightKg,
      Value<int?> targetMinutes,
      Value<double?> targetSpeedKmh,
      Value<int?> restSeconds,
      Value<double?> incrementAmount,
      Value<String?> incrementUnit,
      Value<int?> volumeStep,
      Value<String?> note,
      Value<bool?> timed,
      Value<int?> equipmentId,
    });

final class $$WorkoutExercisesTableReferences
    extends
        BaseReferences<_$AppDatabase, $WorkoutExercisesTable, WorkoutExercise> {
  $$WorkoutExercisesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkoutsTable _workoutIdTable(_$AppDatabase db) =>
      db.workouts.createAlias('workout_exercises__workout_id__workouts__id');

  $$WorkoutsTableProcessedTableManager get workoutId {
    final $_column = $_itemColumn<int>('workout_id')!;

    final manager = $$WorkoutsTableTableManager(
      $_db,
      $_db.workouts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workoutIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $SprintIntervalTargetsTable,
    List<SprintIntervalTarget>
  >
  _sprintIntervalTargetsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.sprintIntervalTargets,
    aliasName:
        'workout_exercises__id__sprint_interval_targets__workout_exercise_id',
  );

  $$SprintIntervalTargetsTableProcessedTableManager
  get sprintIntervalTargetsRefs {
    final manager = $$SprintIntervalTargetsTableTableManager(
      $_db,
      $_db.sprintIntervalTargets,
    ).filter((f) => f.workoutExerciseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _sprintIntervalTargetsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WorkoutSetTargetsTable, List<WorkoutSetTarget>>
  _workoutSetTargetsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.workoutSetTargets,
        aliasName:
            'workout_exercises__id__workout_set_targets__workout_exercise_id',
      );

  $$WorkoutSetTargetsTableProcessedTableManager get workoutSetTargetsRefs {
    final manager = $$WorkoutSetTargetsTableTableManager(
      $_db,
      $_db.workoutSetTargets,
    ).filter((f) => f.workoutExerciseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _workoutSetTargetsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkoutExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutExercisesTable> {
  $$WorkoutExercisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get groupRestSeconds => $composableBuilder(
    column: $table.groupRestSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sets => $composableBuilder(
    column: $table.sets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repsMax => $composableBuilder(
    column: $table.repsMax,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Exercise, Exercise, String> get exercise =>
      $composableBuilder(
        column: $table.exercise,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetMinutes => $composableBuilder(
    column: $table.targetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetSpeedKmh => $composableBuilder(
    column: $table.targetSpeedKmh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get incrementAmount => $composableBuilder(
    column: $table.incrementAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get incrementUnit => $composableBuilder(
    column: $table.incrementUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get volumeStep => $composableBuilder(
    column: $table.volumeStep,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get timed => $composableBuilder(
    column: $table.timed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get equipmentId => $composableBuilder(
    column: $table.equipmentId,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutsTableFilterComposer get workoutId {
    final $$WorkoutsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableFilterComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> sprintIntervalTargetsRefs(
    Expression<bool> Function($$SprintIntervalTargetsTableFilterComposer f) f,
  ) {
    final $$SprintIntervalTargetsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.sprintIntervalTargets,
          getReferencedColumn: (t) => t.workoutExerciseId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SprintIntervalTargetsTableFilterComposer(
                $db: $db,
                $table: $db.sprintIntervalTargets,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> workoutSetTargetsRefs(
    Expression<bool> Function($$WorkoutSetTargetsTableFilterComposer f) f,
  ) {
    final $$WorkoutSetTargetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutSetTargets,
      getReferencedColumn: (t) => t.workoutExerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSetTargetsTableFilterComposer(
            $db: $db,
            $table: $db.workoutSetTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutExercisesTable> {
  $$WorkoutExercisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get groupRestSeconds => $composableBuilder(
    column: $table.groupRestSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sets => $composableBuilder(
    column: $table.sets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repsMax => $composableBuilder(
    column: $table.repsMax,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exercise => $composableBuilder(
    column: $table.exercise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetMinutes => $composableBuilder(
    column: $table.targetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetSpeedKmh => $composableBuilder(
    column: $table.targetSpeedKmh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get incrementAmount => $composableBuilder(
    column: $table.incrementAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get incrementUnit => $composableBuilder(
    column: $table.incrementUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get volumeStep => $composableBuilder(
    column: $table.volumeStep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get timed => $composableBuilder(
    column: $table.timed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get equipmentId => $composableBuilder(
    column: $table.equipmentId,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutsTableOrderingComposer get workoutId {
    final $$WorkoutsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableOrderingComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutExercisesTable> {
  $$WorkoutExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<int> get groupRestSeconds => $composableBuilder(
    column: $table.groupRestSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sets =>
      $composableBuilder(column: $table.sets, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get repsMax =>
      $composableBuilder(column: $table.repsMax, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Exercise, String> get exercise =>
      $composableBuilder(column: $table.exercise, builder: (column) => column);

  GeneratedColumn<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetMinutes => $composableBuilder(
    column: $table.targetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<double> get targetSpeedKmh => $composableBuilder(
    column: $table.targetSpeedKmh,
    builder: (column) => column,
  );

  GeneratedColumn<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<double> get incrementAmount => $composableBuilder(
    column: $table.incrementAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get incrementUnit => $composableBuilder(
    column: $table.incrementUnit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get volumeStep => $composableBuilder(
    column: $table.volumeStep,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<bool> get timed =>
      $composableBuilder(column: $table.timed, builder: (column) => column);

  GeneratedColumn<int> get equipmentId => $composableBuilder(
    column: $table.equipmentId,
    builder: (column) => column,
  );

  $$WorkoutsTableAnnotationComposer get workoutId {
    final $$WorkoutsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableAnnotationComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> sprintIntervalTargetsRefs<T extends Object>(
    Expression<T> Function($$SprintIntervalTargetsTableAnnotationComposer a) f,
  ) {
    final $$SprintIntervalTargetsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.sprintIntervalTargets,
          getReferencedColumn: (t) => t.workoutExerciseId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SprintIntervalTargetsTableAnnotationComposer(
                $db: $db,
                $table: $db.sprintIntervalTargets,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> workoutSetTargetsRefs<T extends Object>(
    Expression<T> Function($$WorkoutSetTargetsTableAnnotationComposer a) f,
  ) {
    final $$WorkoutSetTargetsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.workoutSetTargets,
          getReferencedColumn: (t) => t.workoutExerciseId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutSetTargetsTableAnnotationComposer(
                $db: $db,
                $table: $db.workoutSetTargets,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$WorkoutExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutExercisesTable,
          WorkoutExercise,
          $$WorkoutExercisesTableFilterComposer,
          $$WorkoutExercisesTableOrderingComposer,
          $$WorkoutExercisesTableAnnotationComposer,
          $$WorkoutExercisesTableCreateCompanionBuilder,
          $$WorkoutExercisesTableUpdateCompanionBuilder,
          (WorkoutExercise, $$WorkoutExercisesTableReferences),
          WorkoutExercise,
          PrefetchHooks Function({
            bool workoutId,
            bool sprintIntervalTargetsRefs,
            bool workoutSetTargetsRefs,
          })
        > {
  $$WorkoutExercisesTableTableManager(
    _$AppDatabase db,
    $WorkoutExercisesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> workoutId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int?> groupId = const Value.absent(),
                Value<int?> groupRestSeconds = const Value.absent(),
                Value<int> sets = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<int?> repsMax = const Value.absent(),
                Value<Exercise> exercise = const Value.absent(),
                Value<double?> targetWeightKg = const Value.absent(),
                Value<int?> targetMinutes = const Value.absent(),
                Value<double?> targetSpeedKmh = const Value.absent(),
                Value<int?> restSeconds = const Value.absent(),
                Value<double?> incrementAmount = const Value.absent(),
                Value<String?> incrementUnit = const Value.absent(),
                Value<int?> volumeStep = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<bool?> timed = const Value.absent(),
                Value<int?> equipmentId = const Value.absent(),
              }) => WorkoutExercisesCompanion(
                id: id,
                workoutId: workoutId,
                position: position,
                groupId: groupId,
                groupRestSeconds: groupRestSeconds,
                sets: sets,
                reps: reps,
                repsMax: repsMax,
                exercise: exercise,
                targetWeightKg: targetWeightKg,
                targetMinutes: targetMinutes,
                targetSpeedKmh: targetSpeedKmh,
                restSeconds: restSeconds,
                incrementAmount: incrementAmount,
                incrementUnit: incrementUnit,
                volumeStep: volumeStep,
                note: note,
                timed: timed,
                equipmentId: equipmentId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int workoutId,
                required int position,
                Value<int?> groupId = const Value.absent(),
                Value<int?> groupRestSeconds = const Value.absent(),
                required int sets,
                required int reps,
                Value<int?> repsMax = const Value.absent(),
                required Exercise exercise,
                Value<double?> targetWeightKg = const Value.absent(),
                Value<int?> targetMinutes = const Value.absent(),
                Value<double?> targetSpeedKmh = const Value.absent(),
                Value<int?> restSeconds = const Value.absent(),
                Value<double?> incrementAmount = const Value.absent(),
                Value<String?> incrementUnit = const Value.absent(),
                Value<int?> volumeStep = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<bool?> timed = const Value.absent(),
                Value<int?> equipmentId = const Value.absent(),
              }) => WorkoutExercisesCompanion.insert(
                id: id,
                workoutId: workoutId,
                position: position,
                groupId: groupId,
                groupRestSeconds: groupRestSeconds,
                sets: sets,
                reps: reps,
                repsMax: repsMax,
                exercise: exercise,
                targetWeightKg: targetWeightKg,
                targetMinutes: targetMinutes,
                targetSpeedKmh: targetSpeedKmh,
                restSeconds: restSeconds,
                incrementAmount: incrementAmount,
                incrementUnit: incrementUnit,
                volumeStep: volumeStep,
                note: note,
                timed: timed,
                equipmentId: equipmentId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutExercisesTable, WorkoutExercise>(table),
                  $$WorkoutExercisesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                workoutId = false,
                sprintIntervalTargetsRefs = false,
                workoutSetTargetsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (sprintIntervalTargetsRefs) db.sprintIntervalTargets,
                    if (workoutSetTargetsRefs) db.workoutSetTargets,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (workoutId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.workoutId,
                            referencedTable: $$WorkoutExercisesTableReferences
                                ._workoutIdTable(db),
                            referencedColumn: $$WorkoutExercisesTableReferences
                                ._workoutIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (sprintIntervalTargetsRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkoutExercise,
                          $WorkoutExercisesTable,
                          SprintIntervalTarget,
                          $SprintIntervalTargetsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutExercisesTableReferences
                              ._sprintIntervalTargetsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutExercisesTableReferences(
                                db,
                                table,
                                p0,
                              ).sprintIntervalTargetsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'workout_exercise_id',
                          typedResults: items,
                        ),
                      if (workoutSetTargetsRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkoutExercise,
                          $WorkoutExercisesTable,
                          WorkoutSetTarget,
                          $WorkoutSetTargetsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutExercisesTableReferences
                              ._workoutSetTargetsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutExercisesTableReferences(
                                db,
                                table,
                                p0,
                              ).workoutSetTargetsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'workout_exercise_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WorkoutExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutExercisesTable,
      WorkoutExercise,
      $$WorkoutExercisesTableFilterComposer,
      $$WorkoutExercisesTableOrderingComposer,
      $$WorkoutExercisesTableAnnotationComposer,
      $$WorkoutExercisesTableCreateCompanionBuilder,
      $$WorkoutExercisesTableUpdateCompanionBuilder,
      (WorkoutExercise, $$WorkoutExercisesTableReferences),
      WorkoutExercise,
      PrefetchHooks Function({
        bool workoutId,
        bool sprintIntervalTargetsRefs,
        bool workoutSetTargetsRefs,
      })
    >;
typedef $$RoutineWeekdaysTableCreateCompanionBuilder =
    RoutineWeekdaysCompanion Function({
      required int routineId,
      required int weekday,
      required bool isRest,
      Value<int?> workoutId,
      Value<int> rowid,
    });
typedef $$RoutineWeekdaysTableUpdateCompanionBuilder =
    RoutineWeekdaysCompanion Function({
      Value<int> routineId,
      Value<int> weekday,
      Value<bool> isRest,
      Value<int?> workoutId,
      Value<int> rowid,
    });

final class $$RoutineWeekdaysTableReferences
    extends
        BaseReferences<_$AppDatabase, $RoutineWeekdaysTable, RoutineWeekday> {
  $$RoutineWeekdaysTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RoutinesTable _routineIdTable(_$AppDatabase db) =>
      db.routines.createAlias('routine_weekdays__routine_id__routines__id');

  $$RoutinesTableProcessedTableManager get routineId {
    final $_column = $_itemColumn<int>('routine_id')!;

    final manager = $$RoutinesTableTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $WorkoutsTable _workoutIdTable(_$AppDatabase db) =>
      db.workouts.createAlias('routine_weekdays__workout_id__workouts__id');

  $$WorkoutsTableProcessedTableManager? get workoutId {
    final $_column = $_itemColumn<int>('workout_id');
    if ($_column == null) return null;
    final manager = $$WorkoutsTableTableManager(
      $_db,
      $_db.workouts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workoutIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RoutineWeekdaysTableFilterComposer
    extends Composer<_$AppDatabase, $RoutineWeekdaysTable> {
  $$RoutineWeekdaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRest => $composableBuilder(
    column: $table.isRest,
    builder: (column) => ColumnFilters(column),
  );

  $$RoutinesTableFilterComposer get routineId {
    final $$RoutinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkoutsTableFilterComposer get workoutId {
    final $$WorkoutsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableFilterComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineWeekdaysTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutineWeekdaysTable> {
  $$RoutineWeekdaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRest => $composableBuilder(
    column: $table.isRest,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoutinesTableOrderingComposer get routineId {
    final $$RoutinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkoutsTableOrderingComposer get workoutId {
    final $$WorkoutsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableOrderingComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineWeekdaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutineWeekdaysTable> {
  $$RoutineWeekdaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get weekday =>
      $composableBuilder(column: $table.weekday, builder: (column) => column);

  GeneratedColumn<bool> get isRest =>
      $composableBuilder(column: $table.isRest, builder: (column) => column);

  $$RoutinesTableAnnotationComposer get routineId {
    final $$RoutinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkoutsTableAnnotationComposer get workoutId {
    final $$WorkoutsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableAnnotationComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineWeekdaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutineWeekdaysTable,
          RoutineWeekday,
          $$RoutineWeekdaysTableFilterComposer,
          $$RoutineWeekdaysTableOrderingComposer,
          $$RoutineWeekdaysTableAnnotationComposer,
          $$RoutineWeekdaysTableCreateCompanionBuilder,
          $$RoutineWeekdaysTableUpdateCompanionBuilder,
          (RoutineWeekday, $$RoutineWeekdaysTableReferences),
          RoutineWeekday,
          PrefetchHooks Function({bool routineId, bool workoutId})
        > {
  $$RoutineWeekdaysTableTableManager(
    _$AppDatabase db,
    $RoutineWeekdaysTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutineWeekdaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutineWeekdaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutineWeekdaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> routineId = const Value.absent(),
                Value<int> weekday = const Value.absent(),
                Value<bool> isRest = const Value.absent(),
                Value<int?> workoutId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutineWeekdaysCompanion(
                routineId: routineId,
                weekday: weekday,
                isRest: isRest,
                workoutId: workoutId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int routineId,
                required int weekday,
                required bool isRest,
                Value<int?> workoutId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutineWeekdaysCompanion.insert(
                routineId: routineId,
                weekday: weekday,
                isRest: isRest,
                workoutId: workoutId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoutineWeekdaysTable, RoutineWeekday>(table),
                  $$RoutineWeekdaysTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routineId = false, workoutId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (routineId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.routineId,
                        referencedTable: $$RoutineWeekdaysTableReferences
                            ._routineIdTable(db),
                        referencedColumn: $$RoutineWeekdaysTableReferences
                            ._routineIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (workoutId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workoutId,
                        referencedTable: $$RoutineWeekdaysTableReferences
                            ._workoutIdTable(db),
                        referencedColumn: $$RoutineWeekdaysTableReferences
                            ._workoutIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RoutineWeekdaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutineWeekdaysTable,
      RoutineWeekday,
      $$RoutineWeekdaysTableFilterComposer,
      $$RoutineWeekdaysTableOrderingComposer,
      $$RoutineWeekdaysTableAnnotationComposer,
      $$RoutineWeekdaysTableCreateCompanionBuilder,
      $$RoutineWeekdaysTableUpdateCompanionBuilder,
      (RoutineWeekday, $$RoutineWeekdaysTableReferences),
      RoutineWeekday,
      PrefetchHooks Function({bool routineId, bool workoutId})
    >;
typedef $$TrainingSlotsTableCreateCompanionBuilder =
    TrainingSlotsCompanion Function({
      Value<int> id,
      required int routineId,
      required int sequenceIndex,
      required int workoutId,
    });
typedef $$TrainingSlotsTableUpdateCompanionBuilder =
    TrainingSlotsCompanion Function({
      Value<int> id,
      Value<int> routineId,
      Value<int> sequenceIndex,
      Value<int> workoutId,
    });

final class $$TrainingSlotsTableReferences
    extends BaseReferences<_$AppDatabase, $TrainingSlotsTable, TrainingSlot> {
  $$TrainingSlotsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RoutinesTable _routineIdTable(_$AppDatabase db) =>
      db.routines.createAlias('training_slots__routine_id__routines__id');

  $$RoutinesTableProcessedTableManager get routineId {
    final $_column = $_itemColumn<int>('routine_id')!;

    final manager = $$RoutinesTableTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $WorkoutsTable _workoutIdTable(_$AppDatabase db) =>
      db.workouts.createAlias('training_slots__workout_id__workouts__id');

  $$WorkoutsTableProcessedTableManager get workoutId {
    final $_column = $_itemColumn<int>('workout_id')!;

    final manager = $$WorkoutsTableTableManager(
      $_db,
      $_db.workouts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workoutIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SessionsTable, List<Session>> _sessionsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.sessions,
    aliasName: 'training_slots__id__sessions__training_slot_id',
  );

  $$SessionsTableProcessedTableManager get sessionsRefs {
    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.trainingSlotId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TrainingSlotsTableFilterComposer
    extends Composer<_$AppDatabase, $TrainingSlotsTable> {
  $$TrainingSlotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sequenceIndex => $composableBuilder(
    column: $table.sequenceIndex,
    builder: (column) => ColumnFilters(column),
  );

  $$RoutinesTableFilterComposer get routineId {
    final $$RoutinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkoutsTableFilterComposer get workoutId {
    final $$WorkoutsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableFilterComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> sessionsRefs(
    Expression<bool> Function($$SessionsTableFilterComposer f) f,
  ) {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.trainingSlotId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TrainingSlotsTableOrderingComposer
    extends Composer<_$AppDatabase, $TrainingSlotsTable> {
  $$TrainingSlotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sequenceIndex => $composableBuilder(
    column: $table.sequenceIndex,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoutinesTableOrderingComposer get routineId {
    final $$RoutinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkoutsTableOrderingComposer get workoutId {
    final $$WorkoutsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableOrderingComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrainingSlotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrainingSlotsTable> {
  $$TrainingSlotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get sequenceIndex => $composableBuilder(
    column: $table.sequenceIndex,
    builder: (column) => column,
  );

  $$RoutinesTableAnnotationComposer get routineId {
    final $$RoutinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkoutsTableAnnotationComposer get workoutId {
    final $$WorkoutsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableAnnotationComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> sessionsRefs<T extends Object>(
    Expression<T> Function($$SessionsTableAnnotationComposer a) f,
  ) {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.trainingSlotId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TrainingSlotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrainingSlotsTable,
          TrainingSlot,
          $$TrainingSlotsTableFilterComposer,
          $$TrainingSlotsTableOrderingComposer,
          $$TrainingSlotsTableAnnotationComposer,
          $$TrainingSlotsTableCreateCompanionBuilder,
          $$TrainingSlotsTableUpdateCompanionBuilder,
          (TrainingSlot, $$TrainingSlotsTableReferences),
          TrainingSlot,
          PrefetchHooks Function({
            bool routineId,
            bool workoutId,
            bool sessionsRefs,
          })
        > {
  $$TrainingSlotsTableTableManager(_$AppDatabase db, $TrainingSlotsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrainingSlotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrainingSlotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrainingSlotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> routineId = const Value.absent(),
                Value<int> sequenceIndex = const Value.absent(),
                Value<int> workoutId = const Value.absent(),
              }) => TrainingSlotsCompanion(
                id: id,
                routineId: routineId,
                sequenceIndex: sequenceIndex,
                workoutId: workoutId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int routineId,
                required int sequenceIndex,
                required int workoutId,
              }) => TrainingSlotsCompanion.insert(
                id: id,
                routineId: routineId,
                sequenceIndex: sequenceIndex,
                workoutId: workoutId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrainingSlotsTable, TrainingSlot>(table),
                  $$TrainingSlotsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({routineId = false, workoutId = false, sessionsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (sessionsRefs) db.sessions],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (routineId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.routineId,
                            referencedTable: $$TrainingSlotsTableReferences
                                ._routineIdTable(db),
                            referencedColumn: $$TrainingSlotsTableReferences
                                ._routineIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (workoutId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.workoutId,
                            referencedTable: $$TrainingSlotsTableReferences
                                ._workoutIdTable(db),
                            referencedColumn: $$TrainingSlotsTableReferences
                                ._workoutIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (sessionsRefs)
                        await $_getPrefetchedDataByColumns<
                          TrainingSlot,
                          $TrainingSlotsTable,
                          Session,
                          $SessionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TrainingSlotsTableReferences
                              ._sessionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TrainingSlotsTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'training_slot_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TrainingSlotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrainingSlotsTable,
      TrainingSlot,
      $$TrainingSlotsTableFilterComposer,
      $$TrainingSlotsTableOrderingComposer,
      $$TrainingSlotsTableAnnotationComposer,
      $$TrainingSlotsTableCreateCompanionBuilder,
      $$TrainingSlotsTableUpdateCompanionBuilder,
      (TrainingSlot, $$TrainingSlotsTableReferences),
      TrainingSlot,
      PrefetchHooks Function({
        bool routineId,
        bool workoutId,
        bool sessionsRefs,
      })
    >;
typedef $$ExerciseStartsTableCreateCompanionBuilder =
    ExerciseStartsCompanion Function({
      required int routineId,
      required Exercise exercise,
      required double startWeightKg,
      Value<int> rowid,
    });
typedef $$ExerciseStartsTableUpdateCompanionBuilder =
    ExerciseStartsCompanion Function({
      Value<int> routineId,
      Value<Exercise> exercise,
      Value<double> startWeightKg,
      Value<int> rowid,
    });

final class $$ExerciseStartsTableReferences
    extends BaseReferences<_$AppDatabase, $ExerciseStartsTable, ExerciseStart> {
  $$ExerciseStartsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RoutinesTable _routineIdTable(_$AppDatabase db) =>
      db.routines.createAlias('exercise_starts__routine_id__routines__id');

  $$RoutinesTableProcessedTableManager get routineId {
    final $_column = $_itemColumn<int>('routine_id')!;

    final manager = $$RoutinesTableTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ExerciseStartsTableFilterComposer
    extends Composer<_$AppDatabase, $ExerciseStartsTable> {
  $$ExerciseStartsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<Exercise, Exercise, String> get exercise =>
      $composableBuilder(
        column: $table.exercise,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get startWeightKg => $composableBuilder(
    column: $table.startWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  $$RoutinesTableFilterComposer get routineId {
    final $$RoutinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExerciseStartsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExerciseStartsTable> {
  $$ExerciseStartsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get exercise => $composableBuilder(
    column: $table.exercise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get startWeightKg => $composableBuilder(
    column: $table.startWeightKg,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoutinesTableOrderingComposer get routineId {
    final $$RoutinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExerciseStartsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExerciseStartsTable> {
  $$ExerciseStartsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<Exercise, String> get exercise =>
      $composableBuilder(column: $table.exercise, builder: (column) => column);

  GeneratedColumn<double> get startWeightKg => $composableBuilder(
    column: $table.startWeightKg,
    builder: (column) => column,
  );

  $$RoutinesTableAnnotationComposer get routineId {
    final $$RoutinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExerciseStartsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExerciseStartsTable,
          ExerciseStart,
          $$ExerciseStartsTableFilterComposer,
          $$ExerciseStartsTableOrderingComposer,
          $$ExerciseStartsTableAnnotationComposer,
          $$ExerciseStartsTableCreateCompanionBuilder,
          $$ExerciseStartsTableUpdateCompanionBuilder,
          (ExerciseStart, $$ExerciseStartsTableReferences),
          ExerciseStart,
          PrefetchHooks Function({bool routineId})
        > {
  $$ExerciseStartsTableTableManager(
    _$AppDatabase db,
    $ExerciseStartsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExerciseStartsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExerciseStartsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExerciseStartsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> routineId = const Value.absent(),
                Value<Exercise> exercise = const Value.absent(),
                Value<double> startWeightKg = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExerciseStartsCompanion(
                routineId: routineId,
                exercise: exercise,
                startWeightKg: startWeightKg,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int routineId,
                required Exercise exercise,
                required double startWeightKg,
                Value<int> rowid = const Value.absent(),
              }) => ExerciseStartsCompanion.insert(
                routineId: routineId,
                exercise: exercise,
                startWeightKg: startWeightKg,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExerciseStartsTable, ExerciseStart>(table),
                  $$ExerciseStartsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routineId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (routineId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.routineId,
                        referencedTable: $$ExerciseStartsTableReferences
                            ._routineIdTable(db),
                        referencedColumn: $$ExerciseStartsTableReferences
                            ._routineIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ExerciseStartsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExerciseStartsTable,
      ExerciseStart,
      $$ExerciseStartsTableFilterComposer,
      $$ExerciseStartsTableOrderingComposer,
      $$ExerciseStartsTableAnnotationComposer,
      $$ExerciseStartsTableCreateCompanionBuilder,
      $$ExerciseStartsTableUpdateCompanionBuilder,
      (ExerciseStart, $$ExerciseStartsTableReferences),
      ExerciseStart,
      PrefetchHooks Function({bool routineId})
    >;
typedef $$SessionsTableCreateCompanionBuilder = SessionsCompanion Function({
  Value<int> id,
  required int routineId,
  required String loggedOn,
  Value<int?> trainingSlotId,
  required int workoutId,
  Value<DateTime?> startedAt,
  Value<DateTime?> finishedAt,
  Value<int?> gymCrowd,
});
typedef $$SessionsTableUpdateCompanionBuilder = SessionsCompanion Function({
  Value<int> id,
  Value<int> routineId,
  Value<String> loggedOn,
  Value<int?> trainingSlotId,
  Value<int> workoutId,
  Value<DateTime?> startedAt,
  Value<DateTime?> finishedAt,
  Value<int?> gymCrowd,
});

final class $$SessionsTableReferences
    extends BaseReferences<_$AppDatabase, $SessionsTable, Session> {
  $$SessionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RoutinesTable _routineIdTable(_$AppDatabase db) =>
      db.routines.createAlias('sessions__routine_id__routines__id');

  $$RoutinesTableProcessedTableManager get routineId {
    final $_column = $_itemColumn<int>('routine_id')!;

    final manager = $$RoutinesTableTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TrainingSlotsTable _trainingSlotIdTable(_$AppDatabase db) => db
      .trainingSlots
      .createAlias('sessions__training_slot_id__training_slots__id');

  $$TrainingSlotsTableProcessedTableManager? get trainingSlotId {
    final $_column = $_itemColumn<int>('training_slot_id');
    if ($_column == null) return null;
    final manager = $$TrainingSlotsTableTableManager(
      $_db,
      $_db.trainingSlots,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_trainingSlotIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $WorkoutsTable _workoutIdTable(_$AppDatabase db) =>
      db.workouts.createAlias('sessions__workout_id__workouts__id');

  $$WorkoutsTableProcessedTableManager get workoutId {
    final $_column = $_itemColumn<int>('workout_id')!;

    final manager = $$WorkoutsTableTableManager(
      $_db,
      $_db.workouts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workoutIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ExerciseLogsTable, List<ExerciseLog>>
  _exerciseLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.exerciseLogs,
    aliasName: 'sessions__id__exercise_logs__session_id',
  );

  $$ExerciseLogsTableProcessedTableManager get exerciseLogsRefs {
    final manager = $$ExerciseLogsTableTableManager(
      $_db,
      $_db.exerciseLogs,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_exerciseLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SessionsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loggedOn => $composableBuilder(
    column: $table.loggedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gymCrowd => $composableBuilder(
    column: $table.gymCrowd,
    builder: (column) => ColumnFilters(column),
  );

  $$RoutinesTableFilterComposer get routineId {
    final $$RoutinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TrainingSlotsTableFilterComposer get trainingSlotId {
    final $$TrainingSlotsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trainingSlotId,
      referencedTable: $db.trainingSlots,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrainingSlotsTableFilterComposer(
            $db: $db,
            $table: $db.trainingSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkoutsTableFilterComposer get workoutId {
    final $$WorkoutsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableFilterComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> exerciseLogsRefs(
    Expression<bool> Function($$ExerciseLogsTableFilterComposer f) f,
  ) {
    final $$ExerciseLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.exerciseLogs,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExerciseLogsTableFilterComposer(
            $db: $db,
            $table: $db.exerciseLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loggedOn => $composableBuilder(
    column: $table.loggedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gymCrowd => $composableBuilder(
    column: $table.gymCrowd,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoutinesTableOrderingComposer get routineId {
    final $$RoutinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TrainingSlotsTableOrderingComposer get trainingSlotId {
    final $$TrainingSlotsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trainingSlotId,
      referencedTable: $db.trainingSlots,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrainingSlotsTableOrderingComposer(
            $db: $db,
            $table: $db.trainingSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkoutsTableOrderingComposer get workoutId {
    final $$WorkoutsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableOrderingComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get loggedOn =>
      $composableBuilder(column: $table.loggedOn, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get gymCrowd =>
      $composableBuilder(column: $table.gymCrowd, builder: (column) => column);

  $$RoutinesTableAnnotationComposer get routineId {
    final $$RoutinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TrainingSlotsTableAnnotationComposer get trainingSlotId {
    final $$TrainingSlotsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trainingSlotId,
      referencedTable: $db.trainingSlots,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrainingSlotsTableAnnotationComposer(
            $db: $db,
            $table: $db.trainingSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkoutsTableAnnotationComposer get workoutId {
    final $$WorkoutsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableAnnotationComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> exerciseLogsRefs<T extends Object>(
    Expression<T> Function($$ExerciseLogsTableAnnotationComposer a) f,
  ) {
    final $$ExerciseLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.exerciseLogs,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExerciseLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.exerciseLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionsTable,
          Session,
          $$SessionsTableFilterComposer,
          $$SessionsTableOrderingComposer,
          $$SessionsTableAnnotationComposer,
          $$SessionsTableCreateCompanionBuilder,
          $$SessionsTableUpdateCompanionBuilder,
          (Session, $$SessionsTableReferences),
          Session,
          PrefetchHooks Function({
            bool routineId,
            bool trainingSlotId,
            bool workoutId,
            bool exerciseLogsRefs,
          })
        > {
  $$SessionsTableTableManager(_$AppDatabase db, $SessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> routineId = const Value.absent(),
                Value<String> loggedOn = const Value.absent(),
                Value<int?> trainingSlotId = const Value.absent(),
                Value<int> workoutId = const Value.absent(),
                Value<DateTime?> startedAt = const Value.absent(),
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<int?> gymCrowd = const Value.absent(),
              }) => SessionsCompanion(
                id: id,
                routineId: routineId,
                loggedOn: loggedOn,
                trainingSlotId: trainingSlotId,
                workoutId: workoutId,
                startedAt: startedAt,
                finishedAt: finishedAt,
                gymCrowd: gymCrowd,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int routineId,
                required String loggedOn,
                Value<int?> trainingSlotId = const Value.absent(),
                required int workoutId,
                Value<DateTime?> startedAt = const Value.absent(),
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<int?> gymCrowd = const Value.absent(),
              }) => SessionsCompanion.insert(
                id: id,
                routineId: routineId,
                loggedOn: loggedOn,
                trainingSlotId: trainingSlotId,
                workoutId: workoutId,
                startedAt: startedAt,
                finishedAt: finishedAt,
                gymCrowd: gymCrowd,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionsTable, Session>(table),
                  $$SessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                routineId = false,
                trainingSlotId = false,
                workoutId = false,
                exerciseLogsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (exerciseLogsRefs) db.exerciseLogs,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (routineId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.routineId,
                            referencedTable: $$SessionsTableReferences
                                ._routineIdTable(db),
                            referencedColumn: $$SessionsTableReferences
                                ._routineIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (trainingSlotId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.trainingSlotId,
                            referencedTable: $$SessionsTableReferences
                                ._trainingSlotIdTable(db),
                            referencedColumn: $$SessionsTableReferences
                                ._trainingSlotIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (workoutId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.workoutId,
                            referencedTable: $$SessionsTableReferences
                                ._workoutIdTable(db),
                            referencedColumn: $$SessionsTableReferences
                                ._workoutIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (exerciseLogsRefs)
                        await $_getPrefetchedDataByColumns<
                          Session,
                          $SessionsTable,
                          ExerciseLog,
                          $ExerciseLogsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SessionsTableReferences
                              ._exerciseLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).exerciseLogsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionsTable,
      Session,
      $$SessionsTableFilterComposer,
      $$SessionsTableOrderingComposer,
      $$SessionsTableAnnotationComposer,
      $$SessionsTableCreateCompanionBuilder,
      $$SessionsTableUpdateCompanionBuilder,
      (Session, $$SessionsTableReferences),
      Session,
      PrefetchHooks Function({
        bool routineId,
        bool trainingSlotId,
        bool workoutId,
        bool exerciseLogsRefs,
      })
    >;
typedef $$ExerciseLogsTableCreateCompanionBuilder =
    ExerciseLogsCompanion Function({
      Value<int> id,
      required int sessionId,
      required Exercise exercise,
      required double weightKg,
      Value<int?> targetReps,
    });
typedef $$ExerciseLogsTableUpdateCompanionBuilder =
    ExerciseLogsCompanion Function({
      Value<int> id,
      Value<int> sessionId,
      Value<Exercise> exercise,
      Value<double> weightKg,
      Value<int?> targetReps,
    });

final class $$ExerciseLogsTableReferences
    extends BaseReferences<_$AppDatabase, $ExerciseLogsTable, ExerciseLog> {
  $$ExerciseLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SessionsTable _sessionIdTable(_$AppDatabase db) =>
      db.sessions.createAlias('exercise_logs__session_id__sessions__id');

  $$SessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<int>('session_id')!;

    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SetLogsTable, List<SetLog>> _setLogsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.setLogs,
    aliasName: 'exercise_logs__id__set_logs__exercise_log_id',
  );

  $$SetLogsTableProcessedTableManager get setLogsRefs {
    final manager = $$SetLogsTableTableManager(
      $_db,
      $_db.setLogs,
    ).filter((f) => f.exerciseLogId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_setLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExerciseLogsTableFilterComposer
    extends Composer<_$AppDatabase, $ExerciseLogsTable> {
  $$ExerciseLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Exercise, Exercise, String> get exercise =>
      $composableBuilder(
        column: $table.exercise,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionsTableFilterComposer get sessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> setLogsRefs(
    Expression<bool> Function($$SetLogsTableFilterComposer f) f,
  ) {
    final $$SetLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.setLogs,
      getReferencedColumn: (t) => t.exerciseLogId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SetLogsTableFilterComposer(
            $db: $db,
            $table: $db.setLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExerciseLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExerciseLogsTable> {
  $$ExerciseLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exercise => $composableBuilder(
    column: $table.exercise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionsTableOrderingComposer get sessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExerciseLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExerciseLogsTable> {
  $$ExerciseLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Exercise, String> get exercise =>
      $composableBuilder(column: $table.exercise, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => column,
  );

  $$SessionsTableAnnotationComposer get sessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> setLogsRefs<T extends Object>(
    Expression<T> Function($$SetLogsTableAnnotationComposer a) f,
  ) {
    final $$SetLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.setLogs,
      getReferencedColumn: (t) => t.exerciseLogId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SetLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.setLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExerciseLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExerciseLogsTable,
          ExerciseLog,
          $$ExerciseLogsTableFilterComposer,
          $$ExerciseLogsTableOrderingComposer,
          $$ExerciseLogsTableAnnotationComposer,
          $$ExerciseLogsTableCreateCompanionBuilder,
          $$ExerciseLogsTableUpdateCompanionBuilder,
          (ExerciseLog, $$ExerciseLogsTableReferences),
          ExerciseLog,
          PrefetchHooks Function({bool sessionId, bool setLogsRefs})
        > {
  $$ExerciseLogsTableTableManager(_$AppDatabase db, $ExerciseLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExerciseLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExerciseLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExerciseLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionId = const Value.absent(),
                Value<Exercise> exercise = const Value.absent(),
                Value<double> weightKg = const Value.absent(),
                Value<int?> targetReps = const Value.absent(),
              }) => ExerciseLogsCompanion(
                id: id,
                sessionId: sessionId,
                exercise: exercise,
                weightKg: weightKg,
                targetReps: targetReps,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sessionId,
                required Exercise exercise,
                required double weightKg,
                Value<int?> targetReps = const Value.absent(),
              }) => ExerciseLogsCompanion.insert(
                id: id,
                sessionId: sessionId,
                exercise: exercise,
                weightKg: weightKg,
                targetReps: targetReps,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExerciseLogsTable, ExerciseLog>(table),
                  $$ExerciseLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false, setLogsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (setLogsRefs) db.setLogs],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sessionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$ExerciseLogsTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$ExerciseLogsTableReferences
                            ._sessionIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (setLogsRefs)
                    await $_getPrefetchedDataByColumns<
                      ExerciseLog,
                      $ExerciseLogsTable,
                      SetLog,
                      $SetLogsTable
                    >(
                      currentTable: table,
                      referencedTable: $$ExerciseLogsTableReferences
                          ._setLogsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ExerciseLogsTableReferences(
                            db,
                            table,
                            p0,
                          ).setLogsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'exercise_log_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ExerciseLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExerciseLogsTable,
      ExerciseLog,
      $$ExerciseLogsTableFilterComposer,
      $$ExerciseLogsTableOrderingComposer,
      $$ExerciseLogsTableAnnotationComposer,
      $$ExerciseLogsTableCreateCompanionBuilder,
      $$ExerciseLogsTableUpdateCompanionBuilder,
      (ExerciseLog, $$ExerciseLogsTableReferences),
      ExerciseLog,
      PrefetchHooks Function({bool sessionId, bool setLogsRefs})
    >;
typedef $$SetLogsTableCreateCompanionBuilder = SetLogsCompanion Function({
  Value<int> id,
  required int exerciseLogId,
  required int setIndex,
  required int reps,
  Value<double?> weightKg,
  Value<double?> speedKmh,
  Value<int?> durationSeconds,
  Value<String?> durationUnit,
  Value<bool> isWarmup,
  Value<bool> isDrop,
  Value<bool> isTimed,
  Value<int?> equipmentId,
  Value<double?> rpe,
  Value<DateTime?> completedAt,
  Value<int?> repsMin,
  Value<int?> repsMax,
});
typedef $$SetLogsTableUpdateCompanionBuilder = SetLogsCompanion Function({
  Value<int> id,
  Value<int> exerciseLogId,
  Value<int> setIndex,
  Value<int> reps,
  Value<double?> weightKg,
  Value<double?> speedKmh,
  Value<int?> durationSeconds,
  Value<String?> durationUnit,
  Value<bool> isWarmup,
  Value<bool> isDrop,
  Value<bool> isTimed,
  Value<int?> equipmentId,
  Value<double?> rpe,
  Value<DateTime?> completedAt,
  Value<int?> repsMin,
  Value<int?> repsMax,
});

final class $$SetLogsTableReferences
    extends BaseReferences<_$AppDatabase, $SetLogsTable, SetLog> {
  $$SetLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ExerciseLogsTable _exerciseLogIdTable(_$AppDatabase db) => db
      .exerciseLogs
      .createAlias('set_logs__exercise_log_id__exercise_logs__id');

  $$ExerciseLogsTableProcessedTableManager get exerciseLogId {
    final $_column = $_itemColumn<int>('exercise_log_id')!;

    final manager = $$ExerciseLogsTableTableManager(
      $_db,
      $_db.exerciseLogs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_exerciseLogIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SetLogsTableFilterComposer
    extends Composer<_$AppDatabase, $SetLogsTable> {
  $$SetLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get setIndex => $composableBuilder(
    column: $table.setIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get speedKmh => $composableBuilder(
    column: $table.speedKmh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get durationUnit => $composableBuilder(
    column: $table.durationUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isWarmup => $composableBuilder(
    column: $table.isWarmup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDrop => $composableBuilder(
    column: $table.isDrop,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isTimed => $composableBuilder(
    column: $table.isTimed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get equipmentId => $composableBuilder(
    column: $table.equipmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rpe => $composableBuilder(
    column: $table.rpe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repsMin => $composableBuilder(
    column: $table.repsMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repsMax => $composableBuilder(
    column: $table.repsMax,
    builder: (column) => ColumnFilters(column),
  );

  $$ExerciseLogsTableFilterComposer get exerciseLogId {
    final $$ExerciseLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseLogId,
      referencedTable: $db.exerciseLogs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExerciseLogsTableFilterComposer(
            $db: $db,
            $table: $db.exerciseLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SetLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $SetLogsTable> {
  $$SetLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get setIndex => $composableBuilder(
    column: $table.setIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get speedKmh => $composableBuilder(
    column: $table.speedKmh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get durationUnit => $composableBuilder(
    column: $table.durationUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isWarmup => $composableBuilder(
    column: $table.isWarmup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDrop => $composableBuilder(
    column: $table.isDrop,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isTimed => $composableBuilder(
    column: $table.isTimed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get equipmentId => $composableBuilder(
    column: $table.equipmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rpe => $composableBuilder(
    column: $table.rpe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repsMin => $composableBuilder(
    column: $table.repsMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repsMax => $composableBuilder(
    column: $table.repsMax,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExerciseLogsTableOrderingComposer get exerciseLogId {
    final $$ExerciseLogsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseLogId,
      referencedTable: $db.exerciseLogs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExerciseLogsTableOrderingComposer(
            $db: $db,
            $table: $db.exerciseLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SetLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SetLogsTable> {
  $$SetLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get setIndex =>
      $composableBuilder(column: $table.setIndex, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<double> get speedKmh =>
      $composableBuilder(column: $table.speedKmh, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get durationUnit => $composableBuilder(
    column: $table.durationUnit,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isWarmup =>
      $composableBuilder(column: $table.isWarmup, builder: (column) => column);

  GeneratedColumn<bool> get isDrop =>
      $composableBuilder(column: $table.isDrop, builder: (column) => column);

  GeneratedColumn<bool> get isTimed =>
      $composableBuilder(column: $table.isTimed, builder: (column) => column);

  GeneratedColumn<int> get equipmentId => $composableBuilder(
    column: $table.equipmentId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get rpe =>
      $composableBuilder(column: $table.rpe, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get repsMin =>
      $composableBuilder(column: $table.repsMin, builder: (column) => column);

  GeneratedColumn<int> get repsMax =>
      $composableBuilder(column: $table.repsMax, builder: (column) => column);

  $$ExerciseLogsTableAnnotationComposer get exerciseLogId {
    final $$ExerciseLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseLogId,
      referencedTable: $db.exerciseLogs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExerciseLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.exerciseLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SetLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SetLogsTable,
          SetLog,
          $$SetLogsTableFilterComposer,
          $$SetLogsTableOrderingComposer,
          $$SetLogsTableAnnotationComposer,
          $$SetLogsTableCreateCompanionBuilder,
          $$SetLogsTableUpdateCompanionBuilder,
          (SetLog, $$SetLogsTableReferences),
          SetLog,
          PrefetchHooks Function({bool exerciseLogId})
        > {
  $$SetLogsTableTableManager(_$AppDatabase db, $SetLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SetLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SetLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SetLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> exerciseLogId = const Value.absent(),
                Value<int> setIndex = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                Value<double?> speedKmh = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<String?> durationUnit = const Value.absent(),
                Value<bool> isWarmup = const Value.absent(),
                Value<bool> isDrop = const Value.absent(),
                Value<bool> isTimed = const Value.absent(),
                Value<int?> equipmentId = const Value.absent(),
                Value<double?> rpe = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int?> repsMin = const Value.absent(),
                Value<int?> repsMax = const Value.absent(),
              }) => SetLogsCompanion(
                id: id,
                exerciseLogId: exerciseLogId,
                setIndex: setIndex,
                reps: reps,
                weightKg: weightKg,
                speedKmh: speedKmh,
                durationSeconds: durationSeconds,
                durationUnit: durationUnit,
                isWarmup: isWarmup,
                isDrop: isDrop,
                isTimed: isTimed,
                equipmentId: equipmentId,
                rpe: rpe,
                completedAt: completedAt,
                repsMin: repsMin,
                repsMax: repsMax,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int exerciseLogId,
                required int setIndex,
                required int reps,
                Value<double?> weightKg = const Value.absent(),
                Value<double?> speedKmh = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<String?> durationUnit = const Value.absent(),
                Value<bool> isWarmup = const Value.absent(),
                Value<bool> isDrop = const Value.absent(),
                Value<bool> isTimed = const Value.absent(),
                Value<int?> equipmentId = const Value.absent(),
                Value<double?> rpe = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int?> repsMin = const Value.absent(),
                Value<int?> repsMax = const Value.absent(),
              }) => SetLogsCompanion.insert(
                id: id,
                exerciseLogId: exerciseLogId,
                setIndex: setIndex,
                reps: reps,
                weightKg: weightKg,
                speedKmh: speedKmh,
                durationSeconds: durationSeconds,
                durationUnit: durationUnit,
                isWarmup: isWarmup,
                isDrop: isDrop,
                isTimed: isTimed,
                equipmentId: equipmentId,
                rpe: rpe,
                completedAt: completedAt,
                repsMin: repsMin,
                repsMax: repsMax,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SetLogsTable, SetLog>(table),
                  $$SetLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({exerciseLogId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (exerciseLogId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.exerciseLogId,
                        referencedTable: $$SetLogsTableReferences
                            ._exerciseLogIdTable(db),
                        referencedColumn: $$SetLogsTableReferences
                            ._exerciseLogIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SetLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SetLogsTable,
      SetLog,
      $$SetLogsTableFilterComposer,
      $$SetLogsTableOrderingComposer,
      $$SetLogsTableAnnotationComposer,
      $$SetLogsTableCreateCompanionBuilder,
      $$SetLogsTableUpdateCompanionBuilder,
      (SetLog, $$SetLogsTableReferences),
      SetLog,
      PrefetchHooks Function({bool exerciseLogId})
    >;
typedef $$SprintIntervalTargetsTableCreateCompanionBuilder =
    SprintIntervalTargetsCompanion Function({
      Value<int> id,
      required int workoutExerciseId,
      required int intervalIndex,
      required double speedKmh,
      required int durationSeconds,
      required String durationUnit,
    });
typedef $$SprintIntervalTargetsTableUpdateCompanionBuilder =
    SprintIntervalTargetsCompanion Function({
      Value<int> id,
      Value<int> workoutExerciseId,
      Value<int> intervalIndex,
      Value<double> speedKmh,
      Value<int> durationSeconds,
      Value<String> durationUnit,
    });

final class $$SprintIntervalTargetsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $SprintIntervalTargetsTable,
          SprintIntervalTarget
        > {
  $$SprintIntervalTargetsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkoutExercisesTable _workoutExerciseIdTable(_$AppDatabase db) =>
      db.workoutExercises.createAlias(
        'sprint_interval_targets__workout_exercise_id__workout_exercises__id',
      );

  $$WorkoutExercisesTableProcessedTableManager get workoutExerciseId {
    final $_column = $_itemColumn<int>('workout_exercise_id')!;

    final manager = $$WorkoutExercisesTableTableManager(
      $_db,
      $_db.workoutExercises,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workoutExerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SprintIntervalTargetsTableFilterComposer
    extends Composer<_$AppDatabase, $SprintIntervalTargetsTable> {
  $$SprintIntervalTargetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalIndex => $composableBuilder(
    column: $table.intervalIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get speedKmh => $composableBuilder(
    column: $table.speedKmh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get durationUnit => $composableBuilder(
    column: $table.durationUnit,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutExercisesTableFilterComposer get workoutExerciseId {
    final $$WorkoutExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutExerciseId,
      referencedTable: $db.workoutExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutExercisesTableFilterComposer(
            $db: $db,
            $table: $db.workoutExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SprintIntervalTargetsTableOrderingComposer
    extends Composer<_$AppDatabase, $SprintIntervalTargetsTable> {
  $$SprintIntervalTargetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalIndex => $composableBuilder(
    column: $table.intervalIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get speedKmh => $composableBuilder(
    column: $table.speedKmh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get durationUnit => $composableBuilder(
    column: $table.durationUnit,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutExercisesTableOrderingComposer get workoutExerciseId {
    final $$WorkoutExercisesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutExerciseId,
      referencedTable: $db.workoutExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutExercisesTableOrderingComposer(
            $db: $db,
            $table: $db.workoutExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SprintIntervalTargetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SprintIntervalTargetsTable> {
  $$SprintIntervalTargetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get intervalIndex => $composableBuilder(
    column: $table.intervalIndex,
    builder: (column) => column,
  );

  GeneratedColumn<double> get speedKmh =>
      $composableBuilder(column: $table.speedKmh, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get durationUnit => $composableBuilder(
    column: $table.durationUnit,
    builder: (column) => column,
  );

  $$WorkoutExercisesTableAnnotationComposer get workoutExerciseId {
    final $$WorkoutExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutExerciseId,
      referencedTable: $db.workoutExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SprintIntervalTargetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SprintIntervalTargetsTable,
          SprintIntervalTarget,
          $$SprintIntervalTargetsTableFilterComposer,
          $$SprintIntervalTargetsTableOrderingComposer,
          $$SprintIntervalTargetsTableAnnotationComposer,
          $$SprintIntervalTargetsTableCreateCompanionBuilder,
          $$SprintIntervalTargetsTableUpdateCompanionBuilder,
          (SprintIntervalTarget, $$SprintIntervalTargetsTableReferences),
          SprintIntervalTarget,
          PrefetchHooks Function({bool workoutExerciseId})
        > {
  $$SprintIntervalTargetsTableTableManager(
    _$AppDatabase db,
    $SprintIntervalTargetsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SprintIntervalTargetsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$SprintIntervalTargetsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SprintIntervalTargetsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> workoutExerciseId = const Value.absent(),
                Value<int> intervalIndex = const Value.absent(),
                Value<double> speedKmh = const Value.absent(),
                Value<int> durationSeconds = const Value.absent(),
                Value<String> durationUnit = const Value.absent(),
              }) => SprintIntervalTargetsCompanion(
                id: id,
                workoutExerciseId: workoutExerciseId,
                intervalIndex: intervalIndex,
                speedKmh: speedKmh,
                durationSeconds: durationSeconds,
                durationUnit: durationUnit,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int workoutExerciseId,
                required int intervalIndex,
                required double speedKmh,
                required int durationSeconds,
                required String durationUnit,
              }) => SprintIntervalTargetsCompanion.insert(
                id: id,
                workoutExerciseId: workoutExerciseId,
                intervalIndex: intervalIndex,
                speedKmh: speedKmh,
                durationSeconds: durationSeconds,
                durationUnit: durationUnit,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $SprintIntervalTargetsTable,
                    SprintIntervalTarget
                  >(table),
                  $$SprintIntervalTargetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workoutExerciseId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workoutExerciseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workoutExerciseId,
                        referencedTable: $$SprintIntervalTargetsTableReferences
                            ._workoutExerciseIdTable(db),
                        referencedColumn: $$SprintIntervalTargetsTableReferences
                            ._workoutExerciseIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SprintIntervalTargetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SprintIntervalTargetsTable,
      SprintIntervalTarget,
      $$SprintIntervalTargetsTableFilterComposer,
      $$SprintIntervalTargetsTableOrderingComposer,
      $$SprintIntervalTargetsTableAnnotationComposer,
      $$SprintIntervalTargetsTableCreateCompanionBuilder,
      $$SprintIntervalTargetsTableUpdateCompanionBuilder,
      (SprintIntervalTarget, $$SprintIntervalTargetsTableReferences),
      SprintIntervalTarget,
      PrefetchHooks Function({bool workoutExerciseId})
    >;
typedef $$WorkoutSetTargetsTableCreateCompanionBuilder =
    WorkoutSetTargetsCompanion Function({
      Value<int> id,
      required int workoutExerciseId,
      required int setIndex,
      Value<bool> isWarmup,
      Value<bool> isDrop,
      Value<double?> dropPercent,
      Value<double?> weightKg,
      required int reps,
      Value<int?> repsMax,
    });
typedef $$WorkoutSetTargetsTableUpdateCompanionBuilder =
    WorkoutSetTargetsCompanion Function({
      Value<int> id,
      Value<int> workoutExerciseId,
      Value<int> setIndex,
      Value<bool> isWarmup,
      Value<bool> isDrop,
      Value<double?> dropPercent,
      Value<double?> weightKg,
      Value<int> reps,
      Value<int?> repsMax,
    });

final class $$WorkoutSetTargetsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $WorkoutSetTargetsTable,
          WorkoutSetTarget
        > {
  $$WorkoutSetTargetsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkoutExercisesTable _workoutExerciseIdTable(_$AppDatabase db) =>
      db.workoutExercises.createAlias(
        'workout_set_targets__workout_exercise_id__workout_exercises__id',
      );

  $$WorkoutExercisesTableProcessedTableManager get workoutExerciseId {
    final $_column = $_itemColumn<int>('workout_exercise_id')!;

    final manager = $$WorkoutExercisesTableTableManager(
      $_db,
      $_db.workoutExercises,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workoutExerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WorkoutSetTargetsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutSetTargetsTable> {
  $$WorkoutSetTargetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get setIndex => $composableBuilder(
    column: $table.setIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isWarmup => $composableBuilder(
    column: $table.isWarmup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDrop => $composableBuilder(
    column: $table.isDrop,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get dropPercent => $composableBuilder(
    column: $table.dropPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repsMax => $composableBuilder(
    column: $table.repsMax,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutExercisesTableFilterComposer get workoutExerciseId {
    final $$WorkoutExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutExerciseId,
      referencedTable: $db.workoutExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutExercisesTableFilterComposer(
            $db: $db,
            $table: $db.workoutExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutSetTargetsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutSetTargetsTable> {
  $$WorkoutSetTargetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get setIndex => $composableBuilder(
    column: $table.setIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isWarmup => $composableBuilder(
    column: $table.isWarmup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDrop => $composableBuilder(
    column: $table.isDrop,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get dropPercent => $composableBuilder(
    column: $table.dropPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repsMax => $composableBuilder(
    column: $table.repsMax,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutExercisesTableOrderingComposer get workoutExerciseId {
    final $$WorkoutExercisesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutExerciseId,
      referencedTable: $db.workoutExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutExercisesTableOrderingComposer(
            $db: $db,
            $table: $db.workoutExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutSetTargetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutSetTargetsTable> {
  $$WorkoutSetTargetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get setIndex =>
      $composableBuilder(column: $table.setIndex, builder: (column) => column);

  GeneratedColumn<bool> get isWarmup =>
      $composableBuilder(column: $table.isWarmup, builder: (column) => column);

  GeneratedColumn<bool> get isDrop =>
      $composableBuilder(column: $table.isDrop, builder: (column) => column);

  GeneratedColumn<double> get dropPercent => $composableBuilder(
    column: $table.dropPercent,
    builder: (column) => column,
  );

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get repsMax =>
      $composableBuilder(column: $table.repsMax, builder: (column) => column);

  $$WorkoutExercisesTableAnnotationComposer get workoutExerciseId {
    final $$WorkoutExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutExerciseId,
      referencedTable: $db.workoutExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutSetTargetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutSetTargetsTable,
          WorkoutSetTarget,
          $$WorkoutSetTargetsTableFilterComposer,
          $$WorkoutSetTargetsTableOrderingComposer,
          $$WorkoutSetTargetsTableAnnotationComposer,
          $$WorkoutSetTargetsTableCreateCompanionBuilder,
          $$WorkoutSetTargetsTableUpdateCompanionBuilder,
          (WorkoutSetTarget, $$WorkoutSetTargetsTableReferences),
          WorkoutSetTarget,
          PrefetchHooks Function({bool workoutExerciseId})
        > {
  $$WorkoutSetTargetsTableTableManager(
    _$AppDatabase db,
    $WorkoutSetTargetsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutSetTargetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutSetTargetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutSetTargetsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> workoutExerciseId = const Value.absent(),
                Value<int> setIndex = const Value.absent(),
                Value<bool> isWarmup = const Value.absent(),
                Value<bool> isDrop = const Value.absent(),
                Value<double?> dropPercent = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<int?> repsMax = const Value.absent(),
              }) => WorkoutSetTargetsCompanion(
                id: id,
                workoutExerciseId: workoutExerciseId,
                setIndex: setIndex,
                isWarmup: isWarmup,
                isDrop: isDrop,
                dropPercent: dropPercent,
                weightKg: weightKg,
                reps: reps,
                repsMax: repsMax,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int workoutExerciseId,
                required int setIndex,
                Value<bool> isWarmup = const Value.absent(),
                Value<bool> isDrop = const Value.absent(),
                Value<double?> dropPercent = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                required int reps,
                Value<int?> repsMax = const Value.absent(),
              }) => WorkoutSetTargetsCompanion.insert(
                id: id,
                workoutExerciseId: workoutExerciseId,
                setIndex: setIndex,
                isWarmup: isWarmup,
                isDrop: isDrop,
                dropPercent: dropPercent,
                weightKg: weightKg,
                reps: reps,
                repsMax: repsMax,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutSetTargetsTable, WorkoutSetTarget>(table),
                  $$WorkoutSetTargetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workoutExerciseId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workoutExerciseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workoutExerciseId,
                        referencedTable: $$WorkoutSetTargetsTableReferences
                            ._workoutExerciseIdTable(db),
                        referencedColumn: $$WorkoutSetTargetsTableReferences
                            ._workoutExerciseIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$WorkoutSetTargetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutSetTargetsTable,
      WorkoutSetTarget,
      $$WorkoutSetTargetsTableFilterComposer,
      $$WorkoutSetTargetsTableOrderingComposer,
      $$WorkoutSetTargetsTableAnnotationComposer,
      $$WorkoutSetTargetsTableCreateCompanionBuilder,
      $$WorkoutSetTargetsTableUpdateCompanionBuilder,
      (WorkoutSetTarget, $$WorkoutSetTargetsTableReferences),
      WorkoutSetTarget,
      PrefetchHooks Function({bool workoutExerciseId})
    >;
typedef $$DayPicksTableCreateCompanionBuilder = DayPicksCompanion Function({
  required int routineId,
  required String day,
  Value<int?> workoutId,
  Value<bool> isRest,
  Value<String?> movedFrom,
  Value<int> rowid,
});
typedef $$DayPicksTableUpdateCompanionBuilder = DayPicksCompanion Function({
  Value<int> routineId,
  Value<String> day,
  Value<int?> workoutId,
  Value<bool> isRest,
  Value<String?> movedFrom,
  Value<int> rowid,
});

final class $$DayPicksTableReferences
    extends BaseReferences<_$AppDatabase, $DayPicksTable, DayPick> {
  $$DayPicksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RoutinesTable _routineIdTable(_$AppDatabase db) =>
      db.routines.createAlias('day_picks__routine_id__routines__id');

  $$RoutinesTableProcessedTableManager get routineId {
    final $_column = $_itemColumn<int>('routine_id')!;

    final manager = $$RoutinesTableTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $WorkoutsTable _workoutIdTable(_$AppDatabase db) =>
      db.workouts.createAlias('day_picks__workout_id__workouts__id');

  $$WorkoutsTableProcessedTableManager? get workoutId {
    final $_column = $_itemColumn<int>('workout_id');
    if ($_column == null) return null;
    final manager = $$WorkoutsTableTableManager(
      $_db,
      $_db.workouts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workoutIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DayPicksTableFilterComposer
    extends Composer<_$AppDatabase, $DayPicksTable> {
  $$DayPicksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRest => $composableBuilder(
    column: $table.isRest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get movedFrom => $composableBuilder(
    column: $table.movedFrom,
    builder: (column) => ColumnFilters(column),
  );

  $$RoutinesTableFilterComposer get routineId {
    final $$RoutinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkoutsTableFilterComposer get workoutId {
    final $$WorkoutsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableFilterComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DayPicksTableOrderingComposer
    extends Composer<_$AppDatabase, $DayPicksTable> {
  $$DayPicksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRest => $composableBuilder(
    column: $table.isRest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get movedFrom => $composableBuilder(
    column: $table.movedFrom,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoutinesTableOrderingComposer get routineId {
    final $$RoutinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkoutsTableOrderingComposer get workoutId {
    final $$WorkoutsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableOrderingComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DayPicksTableAnnotationComposer
    extends Composer<_$AppDatabase, $DayPicksTable> {
  $$DayPicksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<bool> get isRest =>
      $composableBuilder(column: $table.isRest, builder: (column) => column);

  GeneratedColumn<String> get movedFrom =>
      $composableBuilder(column: $table.movedFrom, builder: (column) => column);

  $$RoutinesTableAnnotationComposer get routineId {
    final $$RoutinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkoutsTableAnnotationComposer get workoutId {
    final $$WorkoutsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableAnnotationComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DayPicksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DayPicksTable,
          DayPick,
          $$DayPicksTableFilterComposer,
          $$DayPicksTableOrderingComposer,
          $$DayPicksTableAnnotationComposer,
          $$DayPicksTableCreateCompanionBuilder,
          $$DayPicksTableUpdateCompanionBuilder,
          (DayPick, $$DayPicksTableReferences),
          DayPick,
          PrefetchHooks Function({bool routineId, bool workoutId})
        > {
  $$DayPicksTableTableManager(_$AppDatabase db, $DayPicksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DayPicksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DayPicksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DayPicksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> routineId = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<int?> workoutId = const Value.absent(),
                Value<bool> isRest = const Value.absent(),
                Value<String?> movedFrom = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayPicksCompanion(
                routineId: routineId,
                day: day,
                workoutId: workoutId,
                isRest: isRest,
                movedFrom: movedFrom,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int routineId,
                required String day,
                Value<int?> workoutId = const Value.absent(),
                Value<bool> isRest = const Value.absent(),
                Value<String?> movedFrom = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayPicksCompanion.insert(
                routineId: routineId,
                day: day,
                workoutId: workoutId,
                isRest: isRest,
                movedFrom: movedFrom,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DayPicksTable, DayPick>(table),
                  $$DayPicksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routineId = false, workoutId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (routineId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.routineId,
                        referencedTable: $$DayPicksTableReferences
                            ._routineIdTable(db),
                        referencedColumn: $$DayPicksTableReferences
                            ._routineIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (workoutId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workoutId,
                        referencedTable: $$DayPicksTableReferences
                            ._workoutIdTable(db),
                        referencedColumn: $$DayPicksTableReferences
                            ._workoutIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DayPicksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DayPicksTable,
      DayPick,
      $$DayPicksTableFilterComposer,
      $$DayPicksTableOrderingComposer,
      $$DayPicksTableAnnotationComposer,
      $$DayPicksTableCreateCompanionBuilder,
      $$DayPicksTableUpdateCompanionBuilder,
      (DayPick, $$DayPicksTableReferences),
      DayPick,
      PrefetchHooks Function({bool routineId, bool workoutId})
    >;
typedef $$CustomExercisesTableCreateCompanionBuilder =
    CustomExercisesCompanion Function({
      required String storageKey,
      required String name,
      required String muscleGroup,
      required String equipment,
      Value<String> kind,
      Value<int> rowid,
    });
typedef $$CustomExercisesTableUpdateCompanionBuilder =
    CustomExercisesCompanion Function({
      Value<String> storageKey,
      Value<String> name,
      Value<String> muscleGroup,
      Value<String> equipment,
      Value<String> kind,
      Value<int> rowid,
    });

class $$CustomExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $CustomExercisesTable> {
  $$CustomExercisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get storageKey => $composableBuilder(
    column: $table.storageKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get muscleGroup => $composableBuilder(
    column: $table.muscleGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomExercisesTable> {
  $$CustomExercisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get storageKey => $composableBuilder(
    column: $table.storageKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get muscleGroup => $composableBuilder(
    column: $table.muscleGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomExercisesTable> {
  $$CustomExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get storageKey => $composableBuilder(
    column: $table.storageKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get muscleGroup => $composableBuilder(
    column: $table.muscleGroup,
    builder: (column) => column,
  );

  GeneratedColumn<String> get equipment =>
      $composableBuilder(column: $table.equipment, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);
}

class $$CustomExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomExercisesTable,
          CustomExercise,
          $$CustomExercisesTableFilterComposer,
          $$CustomExercisesTableOrderingComposer,
          $$CustomExercisesTableAnnotationComposer,
          $$CustomExercisesTableCreateCompanionBuilder,
          $$CustomExercisesTableUpdateCompanionBuilder,
          (
            CustomExercise,
            BaseReferences<
              _$AppDatabase,
              $CustomExercisesTable,
              CustomExercise
            >,
          ),
          CustomExercise,
          PrefetchHooks Function()
        > {
  $$CustomExercisesTableTableManager(
    _$AppDatabase db,
    $CustomExercisesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> storageKey = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> muscleGroup = const Value.absent(),
                Value<String> equipment = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomExercisesCompanion(
                storageKey: storageKey,
                name: name,
                muscleGroup: muscleGroup,
                equipment: equipment,
                kind: kind,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String storageKey,
                required String name,
                required String muscleGroup,
                required String equipment,
                Value<String> kind = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomExercisesCompanion.insert(
                storageKey: storageKey,
                name: name,
                muscleGroup: muscleGroup,
                equipment: equipment,
                kind: kind,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomExercisesTable, CustomExercise>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CustomExercisesTable,
                    CustomExercise
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomExercisesTable,
      CustomExercise,
      $$CustomExercisesTableFilterComposer,
      $$CustomExercisesTableOrderingComposer,
      $$CustomExercisesTableAnnotationComposer,
      $$CustomExercisesTableCreateCompanionBuilder,
      $$CustomExercisesTableUpdateCompanionBuilder,
      (
        CustomExercise,
        BaseReferences<_$AppDatabase, $CustomExercisesTable, CustomExercise>,
      ),
      CustomExercise,
      PrefetchHooks Function()
    >;
typedef $$ScheduleAdjustmentsTableCreateCompanionBuilder =
    ScheduleAdjustmentsCompanion Function({
      Value<int> id,
      required int routineId,
      required String fromDay,
      required int shiftDays,
      required String kind,
    });
typedef $$ScheduleAdjustmentsTableUpdateCompanionBuilder =
    ScheduleAdjustmentsCompanion Function({
      Value<int> id,
      Value<int> routineId,
      Value<String> fromDay,
      Value<int> shiftDays,
      Value<String> kind,
    });

final class $$ScheduleAdjustmentsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ScheduleAdjustmentsTable,
          ScheduleAdjustment
        > {
  $$ScheduleAdjustmentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RoutinesTable _routineIdTable(_$AppDatabase db) =>
      db.routines.createAlias('schedule_adjustments__routine_id__routines__id');

  $$RoutinesTableProcessedTableManager get routineId {
    final $_column = $_itemColumn<int>('routine_id')!;

    final manager = $$RoutinesTableTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ScheduleAdjustmentsTableFilterComposer
    extends Composer<_$AppDatabase, $ScheduleAdjustmentsTable> {
  $$ScheduleAdjustmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromDay => $composableBuilder(
    column: $table.fromDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get shiftDays => $composableBuilder(
    column: $table.shiftDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  $$RoutinesTableFilterComposer get routineId {
    final $$RoutinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduleAdjustmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $ScheduleAdjustmentsTable> {
  $$ScheduleAdjustmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromDay => $composableBuilder(
    column: $table.fromDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get shiftDays => $composableBuilder(
    column: $table.shiftDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoutinesTableOrderingComposer get routineId {
    final $$RoutinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduleAdjustmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScheduleAdjustmentsTable> {
  $$ScheduleAdjustmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fromDay =>
      $composableBuilder(column: $table.fromDay, builder: (column) => column);

  GeneratedColumn<int> get shiftDays =>
      $composableBuilder(column: $table.shiftDays, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  $$RoutinesTableAnnotationComposer get routineId {
    final $$RoutinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduleAdjustmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScheduleAdjustmentsTable,
          ScheduleAdjustment,
          $$ScheduleAdjustmentsTableFilterComposer,
          $$ScheduleAdjustmentsTableOrderingComposer,
          $$ScheduleAdjustmentsTableAnnotationComposer,
          $$ScheduleAdjustmentsTableCreateCompanionBuilder,
          $$ScheduleAdjustmentsTableUpdateCompanionBuilder,
          (ScheduleAdjustment, $$ScheduleAdjustmentsTableReferences),
          ScheduleAdjustment,
          PrefetchHooks Function({bool routineId})
        > {
  $$ScheduleAdjustmentsTableTableManager(
    _$AppDatabase db,
    $ScheduleAdjustmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScheduleAdjustmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScheduleAdjustmentsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ScheduleAdjustmentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> routineId = const Value.absent(),
                Value<String> fromDay = const Value.absent(),
                Value<int> shiftDays = const Value.absent(),
                Value<String> kind = const Value.absent(),
              }) => ScheduleAdjustmentsCompanion(
                id: id,
                routineId: routineId,
                fromDay: fromDay,
                shiftDays: shiftDays,
                kind: kind,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int routineId,
                required String fromDay,
                required int shiftDays,
                required String kind,
              }) => ScheduleAdjustmentsCompanion.insert(
                id: id,
                routineId: routineId,
                fromDay: fromDay,
                shiftDays: shiftDays,
                kind: kind,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ScheduleAdjustmentsTable, ScheduleAdjustment>(
                    table,
                  ),
                  $$ScheduleAdjustmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routineId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (routineId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.routineId,
                        referencedTable: $$ScheduleAdjustmentsTableReferences
                            ._routineIdTable(db),
                        referencedColumn: $$ScheduleAdjustmentsTableReferences
                            ._routineIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ScheduleAdjustmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScheduleAdjustmentsTable,
      ScheduleAdjustment,
      $$ScheduleAdjustmentsTableFilterComposer,
      $$ScheduleAdjustmentsTableOrderingComposer,
      $$ScheduleAdjustmentsTableAnnotationComposer,
      $$ScheduleAdjustmentsTableCreateCompanionBuilder,
      $$ScheduleAdjustmentsTableUpdateCompanionBuilder,
      (ScheduleAdjustment, $$ScheduleAdjustmentsTableReferences),
      ScheduleAdjustment,
      PrefetchHooks Function({bool routineId})
    >;
typedef $$NextAdjustmentsTableCreateCompanionBuilder =
    NextAdjustmentsCompanion Function({
      Value<int> id,
      required int routineId,
      required int workoutId,
      required Exercise exercise,
      required String afterDay,
      required int instances,
      Value<double> deltaKg,
      Value<int> deltaSets,
      Value<int> deltaReps,
    });
typedef $$NextAdjustmentsTableUpdateCompanionBuilder =
    NextAdjustmentsCompanion Function({
      Value<int> id,
      Value<int> routineId,
      Value<int> workoutId,
      Value<Exercise> exercise,
      Value<String> afterDay,
      Value<int> instances,
      Value<double> deltaKg,
      Value<int> deltaSets,
      Value<int> deltaReps,
    });

final class $$NextAdjustmentsTableReferences
    extends
        BaseReferences<_$AppDatabase, $NextAdjustmentsTable, NextAdjustment> {
  $$NextAdjustmentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RoutinesTable _routineIdTable(_$AppDatabase db) =>
      db.routines.createAlias('next_adjustments__routine_id__routines__id');

  $$RoutinesTableProcessedTableManager get routineId {
    final $_column = $_itemColumn<int>('routine_id')!;

    final manager = $$RoutinesTableTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $WorkoutsTable _workoutIdTable(_$AppDatabase db) =>
      db.workouts.createAlias('next_adjustments__workout_id__workouts__id');

  $$WorkoutsTableProcessedTableManager get workoutId {
    final $_column = $_itemColumn<int>('workout_id')!;

    final manager = $$WorkoutsTableTableManager(
      $_db,
      $_db.workouts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workoutIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$NextAdjustmentsTableFilterComposer
    extends Composer<_$AppDatabase, $NextAdjustmentsTable> {
  $$NextAdjustmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Exercise, Exercise, String> get exercise =>
      $composableBuilder(
        column: $table.exercise,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get afterDay => $composableBuilder(
    column: $table.afterDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get instances => $composableBuilder(
    column: $table.instances,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get deltaKg => $composableBuilder(
    column: $table.deltaKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deltaSets => $composableBuilder(
    column: $table.deltaSets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deltaReps => $composableBuilder(
    column: $table.deltaReps,
    builder: (column) => ColumnFilters(column),
  );

  $$RoutinesTableFilterComposer get routineId {
    final $$RoutinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkoutsTableFilterComposer get workoutId {
    final $$WorkoutsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableFilterComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NextAdjustmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $NextAdjustmentsTable> {
  $$NextAdjustmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exercise => $composableBuilder(
    column: $table.exercise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get afterDay => $composableBuilder(
    column: $table.afterDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get instances => $composableBuilder(
    column: $table.instances,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get deltaKg => $composableBuilder(
    column: $table.deltaKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deltaSets => $composableBuilder(
    column: $table.deltaSets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deltaReps => $composableBuilder(
    column: $table.deltaReps,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoutinesTableOrderingComposer get routineId {
    final $$RoutinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkoutsTableOrderingComposer get workoutId {
    final $$WorkoutsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableOrderingComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NextAdjustmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NextAdjustmentsTable> {
  $$NextAdjustmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Exercise, String> get exercise =>
      $composableBuilder(column: $table.exercise, builder: (column) => column);

  GeneratedColumn<String> get afterDay =>
      $composableBuilder(column: $table.afterDay, builder: (column) => column);

  GeneratedColumn<int> get instances =>
      $composableBuilder(column: $table.instances, builder: (column) => column);

  GeneratedColumn<double> get deltaKg =>
      $composableBuilder(column: $table.deltaKg, builder: (column) => column);

  GeneratedColumn<int> get deltaSets =>
      $composableBuilder(column: $table.deltaSets, builder: (column) => column);

  GeneratedColumn<int> get deltaReps =>
      $composableBuilder(column: $table.deltaReps, builder: (column) => column);

  $$RoutinesTableAnnotationComposer get routineId {
    final $$RoutinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkoutsTableAnnotationComposer get workoutId {
    final $$WorkoutsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableAnnotationComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NextAdjustmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NextAdjustmentsTable,
          NextAdjustment,
          $$NextAdjustmentsTableFilterComposer,
          $$NextAdjustmentsTableOrderingComposer,
          $$NextAdjustmentsTableAnnotationComposer,
          $$NextAdjustmentsTableCreateCompanionBuilder,
          $$NextAdjustmentsTableUpdateCompanionBuilder,
          (NextAdjustment, $$NextAdjustmentsTableReferences),
          NextAdjustment,
          PrefetchHooks Function({bool routineId, bool workoutId})
        > {
  $$NextAdjustmentsTableTableManager(
    _$AppDatabase db,
    $NextAdjustmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NextAdjustmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NextAdjustmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NextAdjustmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> routineId = const Value.absent(),
                Value<int> workoutId = const Value.absent(),
                Value<Exercise> exercise = const Value.absent(),
                Value<String> afterDay = const Value.absent(),
                Value<int> instances = const Value.absent(),
                Value<double> deltaKg = const Value.absent(),
                Value<int> deltaSets = const Value.absent(),
                Value<int> deltaReps = const Value.absent(),
              }) => NextAdjustmentsCompanion(
                id: id,
                routineId: routineId,
                workoutId: workoutId,
                exercise: exercise,
                afterDay: afterDay,
                instances: instances,
                deltaKg: deltaKg,
                deltaSets: deltaSets,
                deltaReps: deltaReps,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int routineId,
                required int workoutId,
                required Exercise exercise,
                required String afterDay,
                required int instances,
                Value<double> deltaKg = const Value.absent(),
                Value<int> deltaSets = const Value.absent(),
                Value<int> deltaReps = const Value.absent(),
              }) => NextAdjustmentsCompanion.insert(
                id: id,
                routineId: routineId,
                workoutId: workoutId,
                exercise: exercise,
                afterDay: afterDay,
                instances: instances,
                deltaKg: deltaKg,
                deltaSets: deltaSets,
                deltaReps: deltaReps,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NextAdjustmentsTable, NextAdjustment>(table),
                  $$NextAdjustmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routineId = false, workoutId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (routineId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.routineId,
                        referencedTable: $$NextAdjustmentsTableReferences
                            ._routineIdTable(db),
                        referencedColumn: $$NextAdjustmentsTableReferences
                            ._routineIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (workoutId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workoutId,
                        referencedTable: $$NextAdjustmentsTableReferences
                            ._workoutIdTable(db),
                        referencedColumn: $$NextAdjustmentsTableReferences
                            ._workoutIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$NextAdjustmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NextAdjustmentsTable,
      NextAdjustment,
      $$NextAdjustmentsTableFilterComposer,
      $$NextAdjustmentsTableOrderingComposer,
      $$NextAdjustmentsTableAnnotationComposer,
      $$NextAdjustmentsTableCreateCompanionBuilder,
      $$NextAdjustmentsTableUpdateCompanionBuilder,
      (NextAdjustment, $$NextAdjustmentsTableReferences),
      NextAdjustment,
      PrefetchHooks Function({bool routineId, bool workoutId})
    >;
typedef $$SessionNotesTableCreateCompanionBuilder =
    SessionNotesCompanion Function({
      required int routineId,
      required String day,
      Value<String> exercise,
      required String body,
      Value<int> rowid,
    });
typedef $$SessionNotesTableUpdateCompanionBuilder =
    SessionNotesCompanion Function({
      Value<int> routineId,
      Value<String> day,
      Value<String> exercise,
      Value<String> body,
      Value<int> rowid,
    });

final class $$SessionNotesTableReferences
    extends BaseReferences<_$AppDatabase, $SessionNotesTable, SessionNote> {
  $$SessionNotesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RoutinesTable _routineIdTable(_$AppDatabase db) =>
      db.routines.createAlias('session_notes__routine_id__routines__id');

  $$RoutinesTableProcessedTableManager get routineId {
    final $_column = $_itemColumn<int>('routine_id')!;

    final manager = $$RoutinesTableTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SessionNotesTableFilterComposer
    extends Composer<_$AppDatabase, $SessionNotesTable> {
  $$SessionNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exercise => $composableBuilder(
    column: $table.exercise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  $$RoutinesTableFilterComposer get routineId {
    final $$RoutinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionNotesTable> {
  $$SessionNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exercise => $composableBuilder(
    column: $table.exercise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoutinesTableOrderingComposer get routineId {
    final $$RoutinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionNotesTable> {
  $$SessionNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get exercise =>
      $composableBuilder(column: $table.exercise, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  $$RoutinesTableAnnotationComposer get routineId {
    final $$RoutinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionNotesTable,
          SessionNote,
          $$SessionNotesTableFilterComposer,
          $$SessionNotesTableOrderingComposer,
          $$SessionNotesTableAnnotationComposer,
          $$SessionNotesTableCreateCompanionBuilder,
          $$SessionNotesTableUpdateCompanionBuilder,
          (SessionNote, $$SessionNotesTableReferences),
          SessionNote,
          PrefetchHooks Function({bool routineId})
        > {
  $$SessionNotesTableTableManager(_$AppDatabase db, $SessionNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> routineId = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<String> exercise = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionNotesCompanion(
                routineId: routineId,
                day: day,
                exercise: exercise,
                body: body,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int routineId,
                required String day,
                Value<String> exercise = const Value.absent(),
                required String body,
                Value<int> rowid = const Value.absent(),
              }) => SessionNotesCompanion.insert(
                routineId: routineId,
                day: day,
                exercise: exercise,
                body: body,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionNotesTable, SessionNote>(table),
                  $$SessionNotesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routineId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (routineId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.routineId,
                        referencedTable: $$SessionNotesTableReferences
                            ._routineIdTable(db),
                        referencedColumn: $$SessionNotesTableReferences
                            ._routineIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SessionNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionNotesTable,
      SessionNote,
      $$SessionNotesTableFilterComposer,
      $$SessionNotesTableOrderingComposer,
      $$SessionNotesTableAnnotationComposer,
      $$SessionNotesTableCreateCompanionBuilder,
      $$SessionNotesTableUpdateCompanionBuilder,
      (SessionNote, $$SessionNotesTableReferences),
      SessionNote,
      PrefetchHooks Function({bool routineId})
    >;
typedef $$DayPlanExercisesTableCreateCompanionBuilder =
    DayPlanExercisesCompanion Function({
      required int routineId,
      required String day,
      required int workoutId,
      required int position,
      required Exercise exercise,
      Value<String?> origin,
      Value<int?> groupId,
      required String sets,
      Value<int> rowid,
    });
typedef $$DayPlanExercisesTableUpdateCompanionBuilder =
    DayPlanExercisesCompanion Function({
      Value<int> routineId,
      Value<String> day,
      Value<int> workoutId,
      Value<int> position,
      Value<Exercise> exercise,
      Value<String?> origin,
      Value<int?> groupId,
      Value<String> sets,
      Value<int> rowid,
    });

class $$DayPlanExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $DayPlanExercisesTable> {
  $$DayPlanExercisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get routineId => $composableBuilder(
    column: $table.routineId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get workoutId => $composableBuilder(
    column: $table.workoutId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Exercise, Exercise, String> get exercise =>
      $composableBuilder(
        column: $table.exercise,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sets => $composableBuilder(
    column: $table.sets,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DayPlanExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $DayPlanExercisesTable> {
  $$DayPlanExercisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get routineId => $composableBuilder(
    column: $table.routineId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get workoutId => $composableBuilder(
    column: $table.workoutId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exercise => $composableBuilder(
    column: $table.exercise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sets => $composableBuilder(
    column: $table.sets,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DayPlanExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DayPlanExercisesTable> {
  $$DayPlanExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get routineId =>
      $composableBuilder(column: $table.routineId, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get workoutId =>
      $composableBuilder(column: $table.workoutId, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Exercise, String> get exercise =>
      $composableBuilder(column: $table.exercise, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<int> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get sets =>
      $composableBuilder(column: $table.sets, builder: (column) => column);
}

class $$DayPlanExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DayPlanExercisesTable,
          DayPlanRow,
          $$DayPlanExercisesTableFilterComposer,
          $$DayPlanExercisesTableOrderingComposer,
          $$DayPlanExercisesTableAnnotationComposer,
          $$DayPlanExercisesTableCreateCompanionBuilder,
          $$DayPlanExercisesTableUpdateCompanionBuilder,
          (
            DayPlanRow,
            BaseReferences<_$AppDatabase, $DayPlanExercisesTable, DayPlanRow>,
          ),
          DayPlanRow,
          PrefetchHooks Function()
        > {
  $$DayPlanExercisesTableTableManager(
    _$AppDatabase db,
    $DayPlanExercisesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DayPlanExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DayPlanExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DayPlanExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> routineId = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<int> workoutId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<Exercise> exercise = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<int?> groupId = const Value.absent(),
                Value<String> sets = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayPlanExercisesCompanion(
                routineId: routineId,
                day: day,
                workoutId: workoutId,
                position: position,
                exercise: exercise,
                origin: origin,
                groupId: groupId,
                sets: sets,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int routineId,
                required String day,
                required int workoutId,
                required int position,
                required Exercise exercise,
                Value<String?> origin = const Value.absent(),
                Value<int?> groupId = const Value.absent(),
                required String sets,
                Value<int> rowid = const Value.absent(),
              }) => DayPlanExercisesCompanion.insert(
                routineId: routineId,
                day: day,
                workoutId: workoutId,
                position: position,
                exercise: exercise,
                origin: origin,
                groupId: groupId,
                sets: sets,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DayPlanExercisesTable, DayPlanRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DayPlanExercisesTable,
                    DayPlanRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DayPlanExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DayPlanExercisesTable,
      DayPlanRow,
      $$DayPlanExercisesTableFilterComposer,
      $$DayPlanExercisesTableOrderingComposer,
      $$DayPlanExercisesTableAnnotationComposer,
      $$DayPlanExercisesTableCreateCompanionBuilder,
      $$DayPlanExercisesTableUpdateCompanionBuilder,
      (
        DayPlanRow,
        BaseReferences<_$AppDatabase, $DayPlanExercisesTable, DayPlanRow>,
      ),
      DayPlanRow,
      PrefetchHooks Function()
    >;
typedef $$DayHistoryTableCreateCompanionBuilder = DayHistoryCompanion Function({
  Value<int> id,
  required int routineId,
  required String day,
  required String label,
  Value<String> detail,
  required DateTime at,
  required String snapshot,
});
typedef $$DayHistoryTableUpdateCompanionBuilder = DayHistoryCompanion Function({
  Value<int> id,
  Value<int> routineId,
  Value<String> day,
  Value<String> label,
  Value<String> detail,
  Value<DateTime> at,
  Value<String> snapshot,
});

class $$DayHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $DayHistoryTable> {
  $$DayHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get routineId => $composableBuilder(
    column: $table.routineId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get snapshot => $composableBuilder(
    column: $table.snapshot,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DayHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $DayHistoryTable> {
  $$DayHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get routineId => $composableBuilder(
    column: $table.routineId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get snapshot => $composableBuilder(
    column: $table.snapshot,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DayHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $DayHistoryTable> {
  $$DayHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get routineId =>
      $composableBuilder(column: $table.routineId, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get snapshot =>
      $composableBuilder(column: $table.snapshot, builder: (column) => column);
}

class $$DayHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DayHistoryTable,
          DayHistoryRow,
          $$DayHistoryTableFilterComposer,
          $$DayHistoryTableOrderingComposer,
          $$DayHistoryTableAnnotationComposer,
          $$DayHistoryTableCreateCompanionBuilder,
          $$DayHistoryTableUpdateCompanionBuilder,
          (
            DayHistoryRow,
            BaseReferences<_$AppDatabase, $DayHistoryTable, DayHistoryRow>,
          ),
          DayHistoryRow,
          PrefetchHooks Function()
        > {
  $$DayHistoryTableTableManager(_$AppDatabase db, $DayHistoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DayHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DayHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DayHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> routineId = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> detail = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String> snapshot = const Value.absent(),
              }) => DayHistoryCompanion(
                id: id,
                routineId: routineId,
                day: day,
                label: label,
                detail: detail,
                at: at,
                snapshot: snapshot,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int routineId,
                required String day,
                required String label,
                Value<String> detail = const Value.absent(),
                required DateTime at,
                required String snapshot,
              }) => DayHistoryCompanion.insert(
                id: id,
                routineId: routineId,
                day: day,
                label: label,
                detail: detail,
                at: at,
                snapshot: snapshot,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DayHistoryTable, DayHistoryRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DayHistoryTable,
                    DayHistoryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DayHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DayHistoryTable,
      DayHistoryRow,
      $$DayHistoryTableFilterComposer,
      $$DayHistoryTableOrderingComposer,
      $$DayHistoryTableAnnotationComposer,
      $$DayHistoryTableCreateCompanionBuilder,
      $$DayHistoryTableUpdateCompanionBuilder,
      (
        DayHistoryRow,
        BaseReferences<_$AppDatabase, $DayHistoryTable, DayHistoryRow>,
      ),
      DayHistoryRow,
      PrefetchHooks Function()
    >;
typedef $$EquipmentItemsTableCreateCompanionBuilder =
    EquipmentItemsCompanion Function({
      Value<int> id,
      required String name,
      required String base,
      Value<String?> notes,
      Value<double?> incrementKg,
    });
typedef $$EquipmentItemsTableUpdateCompanionBuilder =
    EquipmentItemsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> base,
      Value<String?> notes,
      Value<double?> incrementKg,
    });

final class $$EquipmentItemsTableReferences
    extends
        BaseReferences<_$AppDatabase, $EquipmentItemsTable, EquipmentItemRow> {
  $$EquipmentItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $ExerciseEquipmentTable,
    List<ExerciseEquipmentRow>
  >
  _exerciseEquipmentRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.exerciseEquipment,
        aliasName: 'equipment_items__id__exercise_equipment__equipment_id',
      );

  $$ExerciseEquipmentTableProcessedTableManager get exerciseEquipmentRefs {
    final manager = $$ExerciseEquipmentTableTableManager(
      $_db,
      $_db.exerciseEquipment,
    ).filter((f) => f.equipmentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _exerciseEquipmentRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EquipmentItemsTableFilterComposer
    extends Composer<_$AppDatabase, $EquipmentItemsTable> {
  $$EquipmentItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get base => $composableBuilder(
    column: $table.base,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get incrementKg => $composableBuilder(
    column: $table.incrementKg,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> exerciseEquipmentRefs(
    Expression<bool> Function($$ExerciseEquipmentTableFilterComposer f) f,
  ) {
    final $$ExerciseEquipmentTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.exerciseEquipment,
      getReferencedColumn: (t) => t.equipmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExerciseEquipmentTableFilterComposer(
            $db: $db,
            $table: $db.exerciseEquipment,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EquipmentItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $EquipmentItemsTable> {
  $$EquipmentItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get base => $composableBuilder(
    column: $table.base,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get incrementKg => $composableBuilder(
    column: $table.incrementKg,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EquipmentItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EquipmentItemsTable> {
  $$EquipmentItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get base =>
      $composableBuilder(column: $table.base, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<double> get incrementKg => $composableBuilder(
    column: $table.incrementKg,
    builder: (column) => column,
  );

  Expression<T> exerciseEquipmentRefs<T extends Object>(
    Expression<T> Function($$ExerciseEquipmentTableAnnotationComposer a) f,
  ) {
    final $$ExerciseEquipmentTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.exerciseEquipment,
          getReferencedColumn: (t) => t.equipmentId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExerciseEquipmentTableAnnotationComposer(
                $db: $db,
                $table: $db.exerciseEquipment,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$EquipmentItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EquipmentItemsTable,
          EquipmentItemRow,
          $$EquipmentItemsTableFilterComposer,
          $$EquipmentItemsTableOrderingComposer,
          $$EquipmentItemsTableAnnotationComposer,
          $$EquipmentItemsTableCreateCompanionBuilder,
          $$EquipmentItemsTableUpdateCompanionBuilder,
          (EquipmentItemRow, $$EquipmentItemsTableReferences),
          EquipmentItemRow,
          PrefetchHooks Function({bool exerciseEquipmentRefs})
        > {
  $$EquipmentItemsTableTableManager(
    _$AppDatabase db,
    $EquipmentItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EquipmentItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EquipmentItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EquipmentItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> base = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<double?> incrementKg = const Value.absent(),
              }) => EquipmentItemsCompanion(
                id: id,
                name: name,
                base: base,
                notes: notes,
                incrementKg: incrementKg,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String base,
                Value<String?> notes = const Value.absent(),
                Value<double?> incrementKg = const Value.absent(),
              }) => EquipmentItemsCompanion.insert(
                id: id,
                name: name,
                base: base,
                notes: notes,
                incrementKg: incrementKg,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EquipmentItemsTable, EquipmentItemRow>(table),
                  $$EquipmentItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({exerciseEquipmentRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (exerciseEquipmentRefs) db.exerciseEquipment,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (exerciseEquipmentRefs)
                    await $_getPrefetchedDataByColumns<
                      EquipmentItemRow,
                      $EquipmentItemsTable,
                      ExerciseEquipmentRow,
                      $ExerciseEquipmentTable
                    >(
                      currentTable: table,
                      referencedTable: $$EquipmentItemsTableReferences
                          ._exerciseEquipmentRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$EquipmentItemsTableReferences(
                            db,
                            table,
                            p0,
                          ).exerciseEquipmentRefs,
                      currentColumn: 'id',
                      referencedColumn: 'equipment_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$EquipmentItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EquipmentItemsTable,
      EquipmentItemRow,
      $$EquipmentItemsTableFilterComposer,
      $$EquipmentItemsTableOrderingComposer,
      $$EquipmentItemsTableAnnotationComposer,
      $$EquipmentItemsTableCreateCompanionBuilder,
      $$EquipmentItemsTableUpdateCompanionBuilder,
      (EquipmentItemRow, $$EquipmentItemsTableReferences),
      EquipmentItemRow,
      PrefetchHooks Function({bool exerciseEquipmentRefs})
    >;
typedef $$ExerciseEquipmentTableCreateCompanionBuilder =
    ExerciseEquipmentCompanion Function({
      required Exercise exercise,
      required int equipmentId,
      Value<int> rowid,
    });
typedef $$ExerciseEquipmentTableUpdateCompanionBuilder =
    ExerciseEquipmentCompanion Function({
      Value<Exercise> exercise,
      Value<int> equipmentId,
      Value<int> rowid,
    });

final class $$ExerciseEquipmentTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ExerciseEquipmentTable,
          ExerciseEquipmentRow
        > {
  $$ExerciseEquipmentTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $EquipmentItemsTable _equipmentIdTable(_$AppDatabase db) => db
      .equipmentItems
      .createAlias('exercise_equipment__equipment_id__equipment_items__id');

  $$EquipmentItemsTableProcessedTableManager get equipmentId {
    final $_column = $_itemColumn<int>('equipment_id')!;

    final manager = $$EquipmentItemsTableTableManager(
      $_db,
      $_db.equipmentItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_equipmentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ExerciseEquipmentTableFilterComposer
    extends Composer<_$AppDatabase, $ExerciseEquipmentTable> {
  $$ExerciseEquipmentTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<Exercise, Exercise, String> get exercise =>
      $composableBuilder(
        column: $table.exercise,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$EquipmentItemsTableFilterComposer get equipmentId {
    final $$EquipmentItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.equipmentId,
      referencedTable: $db.equipmentItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EquipmentItemsTableFilterComposer(
            $db: $db,
            $table: $db.equipmentItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExerciseEquipmentTableOrderingComposer
    extends Composer<_$AppDatabase, $ExerciseEquipmentTable> {
  $$ExerciseEquipmentTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get exercise => $composableBuilder(
    column: $table.exercise,
    builder: (column) => ColumnOrderings(column),
  );

  $$EquipmentItemsTableOrderingComposer get equipmentId {
    final $$EquipmentItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.equipmentId,
      referencedTable: $db.equipmentItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EquipmentItemsTableOrderingComposer(
            $db: $db,
            $table: $db.equipmentItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExerciseEquipmentTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExerciseEquipmentTable> {
  $$ExerciseEquipmentTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<Exercise, String> get exercise =>
      $composableBuilder(column: $table.exercise, builder: (column) => column);

  $$EquipmentItemsTableAnnotationComposer get equipmentId {
    final $$EquipmentItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.equipmentId,
      referencedTable: $db.equipmentItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EquipmentItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.equipmentItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExerciseEquipmentTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExerciseEquipmentTable,
          ExerciseEquipmentRow,
          $$ExerciseEquipmentTableFilterComposer,
          $$ExerciseEquipmentTableOrderingComposer,
          $$ExerciseEquipmentTableAnnotationComposer,
          $$ExerciseEquipmentTableCreateCompanionBuilder,
          $$ExerciseEquipmentTableUpdateCompanionBuilder,
          (ExerciseEquipmentRow, $$ExerciseEquipmentTableReferences),
          ExerciseEquipmentRow,
          PrefetchHooks Function({bool equipmentId})
        > {
  $$ExerciseEquipmentTableTableManager(
    _$AppDatabase db,
    $ExerciseEquipmentTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExerciseEquipmentTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExerciseEquipmentTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExerciseEquipmentTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<Exercise> exercise = const Value.absent(),
                Value<int> equipmentId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExerciseEquipmentCompanion(
                exercise: exercise,
                equipmentId: equipmentId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required Exercise exercise,
                required int equipmentId,
                Value<int> rowid = const Value.absent(),
              }) => ExerciseEquipmentCompanion.insert(
                exercise: exercise,
                equipmentId: equipmentId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExerciseEquipmentTable, ExerciseEquipmentRow>(
                    table,
                  ),
                  $$ExerciseEquipmentTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({equipmentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (equipmentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.equipmentId,
                        referencedTable: $$ExerciseEquipmentTableReferences
                            ._equipmentIdTable(db),
                        referencedColumn: $$ExerciseEquipmentTableReferences
                            ._equipmentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ExerciseEquipmentTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExerciseEquipmentTable,
      ExerciseEquipmentRow,
      $$ExerciseEquipmentTableFilterComposer,
      $$ExerciseEquipmentTableOrderingComposer,
      $$ExerciseEquipmentTableAnnotationComposer,
      $$ExerciseEquipmentTableCreateCompanionBuilder,
      $$ExerciseEquipmentTableUpdateCompanionBuilder,
      (ExerciseEquipmentRow, $$ExerciseEquipmentTableReferences),
      ExerciseEquipmentRow,
      PrefetchHooks Function({bool equipmentId})
    >;
typedef $$UpcomingWorkoutsTableCreateCompanionBuilder =
    UpcomingWorkoutsCompanion Function({
      required int routineId,
      required int position,
      required int workoutId,
      required String since,
      Value<int> rowid,
    });
typedef $$UpcomingWorkoutsTableUpdateCompanionBuilder =
    UpcomingWorkoutsCompanion Function({
      Value<int> routineId,
      Value<int> position,
      Value<int> workoutId,
      Value<String> since,
      Value<int> rowid,
    });

final class $$UpcomingWorkoutsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $UpcomingWorkoutsTable,
          UpcomingWorkoutRow
        > {
  $$UpcomingWorkoutsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RoutinesTable _routineIdTable(_$AppDatabase db) =>
      db.routines.createAlias('upcoming_workouts__routine_id__routines__id');

  $$RoutinesTableProcessedTableManager get routineId {
    final $_column = $_itemColumn<int>('routine_id')!;

    final manager = $$RoutinesTableTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $WorkoutsTable _workoutIdTable(_$AppDatabase db) =>
      db.workouts.createAlias('upcoming_workouts__workout_id__workouts__id');

  $$WorkoutsTableProcessedTableManager get workoutId {
    final $_column = $_itemColumn<int>('workout_id')!;

    final manager = $$WorkoutsTableTableManager(
      $_db,
      $_db.workouts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workoutIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$UpcomingWorkoutsTableFilterComposer
    extends Composer<_$AppDatabase, $UpcomingWorkoutsTable> {
  $$UpcomingWorkoutsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get since => $composableBuilder(
    column: $table.since,
    builder: (column) => ColumnFilters(column),
  );

  $$RoutinesTableFilterComposer get routineId {
    final $$RoutinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkoutsTableFilterComposer get workoutId {
    final $$WorkoutsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableFilterComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UpcomingWorkoutsTableOrderingComposer
    extends Composer<_$AppDatabase, $UpcomingWorkoutsTable> {
  $$UpcomingWorkoutsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get since => $composableBuilder(
    column: $table.since,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoutinesTableOrderingComposer get routineId {
    final $$RoutinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkoutsTableOrderingComposer get workoutId {
    final $$WorkoutsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableOrderingComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UpcomingWorkoutsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UpcomingWorkoutsTable> {
  $$UpcomingWorkoutsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get since =>
      $composableBuilder(column: $table.since, builder: (column) => column);

  $$RoutinesTableAnnotationComposer get routineId {
    final $$RoutinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkoutsTableAnnotationComposer get workoutId {
    final $$WorkoutsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableAnnotationComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UpcomingWorkoutsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UpcomingWorkoutsTable,
          UpcomingWorkoutRow,
          $$UpcomingWorkoutsTableFilterComposer,
          $$UpcomingWorkoutsTableOrderingComposer,
          $$UpcomingWorkoutsTableAnnotationComposer,
          $$UpcomingWorkoutsTableCreateCompanionBuilder,
          $$UpcomingWorkoutsTableUpdateCompanionBuilder,
          (UpcomingWorkoutRow, $$UpcomingWorkoutsTableReferences),
          UpcomingWorkoutRow,
          PrefetchHooks Function({bool routineId, bool workoutId})
        > {
  $$UpcomingWorkoutsTableTableManager(
    _$AppDatabase db,
    $UpcomingWorkoutsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UpcomingWorkoutsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UpcomingWorkoutsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UpcomingWorkoutsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> routineId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> workoutId = const Value.absent(),
                Value<String> since = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UpcomingWorkoutsCompanion(
                routineId: routineId,
                position: position,
                workoutId: workoutId,
                since: since,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int routineId,
                required int position,
                required int workoutId,
                required String since,
                Value<int> rowid = const Value.absent(),
              }) => UpcomingWorkoutsCompanion.insert(
                routineId: routineId,
                position: position,
                workoutId: workoutId,
                since: since,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UpcomingWorkoutsTable, UpcomingWorkoutRow>(
                    table,
                  ),
                  $$UpcomingWorkoutsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routineId = false, workoutId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (routineId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.routineId,
                        referencedTable: $$UpcomingWorkoutsTableReferences
                            ._routineIdTable(db),
                        referencedColumn: $$UpcomingWorkoutsTableReferences
                            ._routineIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (workoutId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workoutId,
                        referencedTable: $$UpcomingWorkoutsTableReferences
                            ._workoutIdTable(db),
                        referencedColumn: $$UpcomingWorkoutsTableReferences
                            ._workoutIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$UpcomingWorkoutsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UpcomingWorkoutsTable,
      UpcomingWorkoutRow,
      $$UpcomingWorkoutsTableFilterComposer,
      $$UpcomingWorkoutsTableOrderingComposer,
      $$UpcomingWorkoutsTableAnnotationComposer,
      $$UpcomingWorkoutsTableCreateCompanionBuilder,
      $$UpcomingWorkoutsTableUpdateCompanionBuilder,
      (UpcomingWorkoutRow, $$UpcomingWorkoutsTableReferences),
      UpcomingWorkoutRow,
      PrefetchHooks Function({bool routineId, bool workoutId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$RoutinesTableTableManager get routines =>
      $$RoutinesTableTableManager(_db, _db.routines);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$BodyWeightsTableTableManager get bodyWeights =>
      $$BodyWeightsTableTableManager(_db, _db.bodyWeights);
  $$WorkoutsTableTableManager get workouts =>
      $$WorkoutsTableTableManager(_db, _db.workouts);
  $$WorkoutExercisesTableTableManager get workoutExercises =>
      $$WorkoutExercisesTableTableManager(_db, _db.workoutExercises);
  $$RoutineWeekdaysTableTableManager get routineWeekdays =>
      $$RoutineWeekdaysTableTableManager(_db, _db.routineWeekdays);
  $$TrainingSlotsTableTableManager get trainingSlots =>
      $$TrainingSlotsTableTableManager(_db, _db.trainingSlots);
  $$ExerciseStartsTableTableManager get exerciseStarts =>
      $$ExerciseStartsTableTableManager(_db, _db.exerciseStarts);
  $$SessionsTableTableManager get sessions =>
      $$SessionsTableTableManager(_db, _db.sessions);
  $$ExerciseLogsTableTableManager get exerciseLogs =>
      $$ExerciseLogsTableTableManager(_db, _db.exerciseLogs);
  $$SetLogsTableTableManager get setLogs =>
      $$SetLogsTableTableManager(_db, _db.setLogs);
  $$SprintIntervalTargetsTableTableManager get sprintIntervalTargets =>
      $$SprintIntervalTargetsTableTableManager(_db, _db.sprintIntervalTargets);
  $$WorkoutSetTargetsTableTableManager get workoutSetTargets =>
      $$WorkoutSetTargetsTableTableManager(_db, _db.workoutSetTargets);
  $$DayPicksTableTableManager get dayPicks =>
      $$DayPicksTableTableManager(_db, _db.dayPicks);
  $$CustomExercisesTableTableManager get customExercises =>
      $$CustomExercisesTableTableManager(_db, _db.customExercises);
  $$ScheduleAdjustmentsTableTableManager get scheduleAdjustments =>
      $$ScheduleAdjustmentsTableTableManager(_db, _db.scheduleAdjustments);
  $$NextAdjustmentsTableTableManager get nextAdjustments =>
      $$NextAdjustmentsTableTableManager(_db, _db.nextAdjustments);
  $$SessionNotesTableTableManager get sessionNotes =>
      $$SessionNotesTableTableManager(_db, _db.sessionNotes);
  $$DayPlanExercisesTableTableManager get dayPlanExercises =>
      $$DayPlanExercisesTableTableManager(_db, _db.dayPlanExercises);
  $$DayHistoryTableTableManager get dayHistory =>
      $$DayHistoryTableTableManager(_db, _db.dayHistory);
  $$EquipmentItemsTableTableManager get equipmentItems =>
      $$EquipmentItemsTableTableManager(_db, _db.equipmentItems);
  $$ExerciseEquipmentTableTableManager get exerciseEquipment =>
      $$ExerciseEquipmentTableTableManager(_db, _db.exerciseEquipment);
  $$UpcomingWorkoutsTableTableManager get upcomingWorkouts =>
      $$UpcomingWorkoutsTableTableManager(_db, _db.upcomingWorkouts);
}
