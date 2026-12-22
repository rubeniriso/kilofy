import 'dart:convert';

import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/progression.dart';
import 'package:gym_app/domain/routine_kind.dart';

class TemplateFile {
  const TemplateFile({
    required this.name,
    required this.kind,
    required this.increment,
    required this.workouts,
    this.restSeconds = defaultRestSeconds,
    this.exerciseRestSeconds = defaultExerciseRestSeconds,
    this.progressionMode = ProgressionMode.linearWeight,
    this.volume = const VolumeSettings(),
    this.rpe = const RpeSettings(),
    this.deload = const DeloadSettings(),
    this.anchorMonday,
    this.weekStart = DateTime.monday,
    this.startWeightsKg = const {},
    this.customExercises = const [],
    this.weekdays = const [],
    this.slots = const [],
    this.patternStart,
    this.pattern = const [],
    this.history,
  });

  final String name;
  final RoutineKind kind;
  final WeightIncrement increment;
  final int restSeconds;
  final int exerciseRestSeconds;
  final ProgressionMode progressionMode;
  final VolumeSettings volume;
  final RpeSettings rpe;
  final DeloadSettings deload;
  final String? anchorMonday;

  /// Weekday a weekly routine's week starts on.
  final int weekStart;
  final Map<Exercise, double> startWeightsKg;
  final List<Exercise> customExercises;
  final List<TemplateWeekday> weekdays;
  final List<TemplateWorkout> workouts;

  /// Workout names in session order. Empty when the week itself assigns them.
  final List<String> slots;

  /// First calendar day of a custom pattern.
  final String? patternStart;
  final List<TemplatePatternDay> pattern;

  /// Logged training, when the file was exported with it. Null otherwise.
  final TemplateHistory? history;

  /// The same routine with its workouts on other days of the week.
  TemplateFile withWeekdays(List<TemplateWeekday> weekdays) => TemplateFile(
    name: name,
    kind: kind,
    increment: increment,
    workouts: workouts,
    restSeconds: restSeconds,
    exerciseRestSeconds: exerciseRestSeconds,
    progressionMode: progressionMode,
    volume: volume,
    rpe: rpe,
    deload: deload,
    anchorMonday: anchorMonday,
    weekStart: weekStart,
    startWeightsKg: startWeightsKg,
    customExercises: customExercises,
    weekdays: weekdays,
    slots: slots,
    patternStart: patternStart,
    pattern: pattern,
    history: history,
  );
}

/// Everything the user logged on a routine: sessions with their sets, skipped
/// or postponed days, workouts picked by hand and next-session tweaks.
class TemplateHistory {
  const TemplateHistory({
    this.sessions = const [],
    this.scheduleAdjustments = const [],
    this.dayPicks = const [],
    this.nextAdjustments = const [],
    this.notes = const [],
  });

  /// Session notes, and notes on one exercise in a session.
  final List<TemplateNote> notes;
  final List<TemplateSession> sessions;
  final List<TemplateScheduleAdjustment> scheduleAdjustments;
  final List<TemplateDayPick> dayPicks;
  final List<TemplateNextAdjustment> nextAdjustments;

  bool get isEmpty =>
      sessions.isEmpty &&
      scheduleAdjustments.isEmpty &&
      dayPicks.isEmpty &&
      nextAdjustments.isEmpty &&
      notes.isEmpty;
}

class TemplateNote {
  const TemplateNote({required this.day, required this.body, this.exercise});

  /// YYYY-MM-DD.
  final String day;
  final Exercise? exercise;
  final String body;
}

class TemplateSession {
  const TemplateSession({
    required this.day,
    required this.workoutName,
    required this.lifts,
    this.slotIndex,
    this.startedAt,
    this.finishedAt,
    this.gymCrowd,
  });

  /// YYYY-MM-DD.
  final String day;
  final DateTime? startedAt;
  final DateTime? finishedAt;

  /// How full the gym was, 1 to 5. See `GymCrowd`.
  final int? gymCrowd;
  final String workoutName;

  /// Position in [TemplateFile.slots] it was logged against, if any.
  final int? slotIndex;
  final List<TemplateLift> lifts;
}

class TemplateLift {
  const TemplateLift({
    required this.exercise,
    required this.weightKg,
    required this.sets,
    this.targetReps,
  });

  final Exercise exercise;
  final double weightKg;
  final int? targetReps;
  final List<TemplateLoggedSet> sets;
}

class TemplateLoggedSet {
  const TemplateLoggedSet({
    required this.setIndex,
    required this.reps,
    this.weightKg,
    this.speedKmh,
    this.durationSeconds,
    this.durationUnit,
    this.warmup = false,
    this.drop = false,
    this.timed = false,
    this.rpe,
    this.completedAt,
  });

  /// Held for time: [reps] are seconds.
  final bool timed;
  final int setIndex;
  final DateTime? completedAt;
  final int reps;
  final double? weightKg;
  final double? speedKmh;
  final int? durationSeconds;

  /// Storage key of a [DurationUnit].
  final String? durationUnit;
  final bool warmup;
  final bool drop;
  final double? rpe;
}

class TemplateScheduleAdjustment {
  const TemplateScheduleAdjustment({
    required this.fromDay,
    required this.shiftDays,
    required this.kind,
  });

  final String fromDay;
  final int shiftDays;
  final String kind;
}

class TemplateDayPick {
  const TemplateDayPick({
    required this.day,
    required this.workoutName,
    this.movedFrom,
  });

  final String day;

  /// The date whose workout moved here. See `DayPicks.movedFrom`.
  final String? movedFrom;

  /// Null when the day was swapped to rest.
  final String? workoutName;

  bool get isRest => workoutName == null;
}

class TemplateNextAdjustment {
  const TemplateNextAdjustment({
    required this.workoutName,
    required this.exercise,
    required this.afterDay,
    required this.instances,
    this.deltaKg = 0,
    this.deltaSets = 0,
    this.deltaReps = 0,
  });

  final String workoutName;
  final Exercise exercise;
  final String afterDay;
  final int instances;
  final double deltaKg;
  final int deltaSets;
  final int deltaReps;
}

class TemplateWeekday {
  const TemplateWeekday({
    required this.weekday,
    required this.isRest,
    this.workoutName,
  });

  final int weekday;
  final bool isRest;
  final String? workoutName;
}

class TemplatePatternDay {
  const TemplatePatternDay({
    required this.position,
    required this.isRest,
    this.workoutName,
  });

  final int position;
  final bool isRest;
  final String? workoutName;
}

class TemplateWorkout {
  const TemplateWorkout({
    required this.name,
    required this.exercises,
    this.setRestSeconds,
    this.exerciseRestSeconds,
  });

  final String name;
  final List<TemplateExercise> exercises;
  final int? setRestSeconds;
  final int? exerciseRestSeconds;
}

class TemplateExercise {
  const TemplateExercise({
    required this.exercise,
    required this.sets,
    required this.reps,
    this.repsMax,
    this.targetWeightKg,
    this.targetDurationSeconds,
    this.targetSpeedKmh,
    this.restSeconds,
    this.increment,
    this.intervals = const [],
    this.customSets = const [],
    this.note,
    this.groupId,
    this.groupRestSeconds,
  });

  final Exercise exercise;

  /// Superset or circuit within the workout, and its rest after a round.
  final int? groupId;
  final int? groupRestSeconds;

  /// Fixed note of the exercise in its workout.
  final String? note;
  final int sets;
  final int reps;
  final int? repsMax;
  final double? targetWeightKg;

  /// Sets planned one by one, warm-ups first. Empty repeats sets × reps.
  final List<PlannedSet> customSets;

  /// Jogging length in seconds.
  final int? targetDurationSeconds;
  final double? targetSpeedKmh;
  final int? restSeconds;

  /// Null uses the routine increment.
  final WeightIncrement? increment;
  final List<TemplateInterval> intervals;
}

class TemplateInterval {
  const TemplateInterval({
    required this.speedKmh,
    required this.durationSeconds,
    required this.unit,
  });

  final double speedKmh;
  final int durationSeconds;
  final DurationUnit unit;
}

String encodeTemplate(TemplateFile file) {
  return const JsonEncoder.withIndent('  ').convert(_toMap(file));
}

TemplateFile decodeTemplate(String source) {
  final decoded = jsonDecode(source);
  if (decoded is! Map) {
    throw ArgumentError('That file is not a template.');
  }
  final map = Map<String, Object?>.from(decoded);
  if (map['format'] != 'gym-template') {
    throw ArgumentError('That file is not a template.');
  }
  final name = map['name'];
  if (name is! String || name.trim().isEmpty) {
    throw ArgumentError('Enter a name.');
  }
  final customExercises = _customExercises(map['customExercises']);
  final workouts = map['workouts'];
  return TemplateFile(
    name: name.trim(),
    kind: RoutineKind.fromStorage(map['kind'] as String?),
    increment: _routineIncrement(map),
    restSeconds: map['restSeconds'] is int
        ? map['restSeconds']! as int
        : defaultRestSeconds,
    exerciseRestSeconds: map['exerciseRestSeconds'] is int
        ? map['exerciseRestSeconds']! as int
        : map['restSeconds'] is int
        ? map['restSeconds']! as int
        : defaultExerciseRestSeconds,
    progressionMode: ProgressionMode.fromStorage(
      map['progressionMode'] as String?,
    ),
    volume: VolumeSettings(
      target: VolumeTarget.fromStorage(map['volumeTarget'] as String?),
      step: map['volumeStep'] is int ? map['volumeStep']! as int : 1,
      maxReps: map['volumeMaxReps'] is int ? map['volumeMaxReps'] as int : null,
    ),
    rpe: RpeSettings(
      target: map['rpeTarget'] is num
          ? (map['rpeTarget']! as num).toDouble()
          : 8,
      adjust: RpeAdjust.fromStorage(map['rpeAdjust'] as String?),
      kgPerPoint: map['rpeKgPerPoint'] is num
          ? (map['rpeKgPerPoint']! as num).toDouble()
          : 2.5,
      repsPerPoint: map['rpeRepsPerPoint'] is int
          ? map['rpeRepsPerPoint']! as int
          : 1,
    ),
    deload: DeloadSettings(
      enabled: map['deloadEnabled'] is bool
          ? map['deloadEnabled']! as bool
          : true,
      after: map['deloadAfter'] is int ? map['deloadAfter']! as int : 3,
      percent: map['deloadPercent'] is num
          ? (map['deloadPercent']! as num).toDouble()
          : 10,
    ),
    anchorMonday: map['anchorMonday'] as String?,
    weekStart:
        map['weekStart'] is int &&
            (map['weekStart']! as int) >= DateTime.monday &&
            (map['weekStart']! as int) <= DateTime.sunday
        ? map['weekStart']! as int
        : DateTime.monday,
    startWeightsKg: _weights(map['startWeightsKg']),
    customExercises: customExercises,
    weekdays: [
      if (map['weekdays'] is List)
        for (final day in map['weekdays'] as List)
          if (day is Map) _weekday(Map<String, Object?>.from(day)),
    ],
    slots: [
      if (map['slots'] is List)
        for (final slot in map['slots'] as List)
          if (slot is String) slot,
    ],
    patternStart: map['patternStart'] as String?,
    pattern: [
      if (map['pattern'] is List)
        for (final day in map['pattern'] as List)
          if (day is Map) _patternDay(Map<String, Object?>.from(day)),
    ],
    workouts: [
      if (workouts is List)
        for (final workout in workouts)
          if (workout is Map) _workout(Map<String, Object?>.from(workout)),
    ],
    history: map['history'] is Map
        ? _history(Map<String, Object?>.from(map['history']! as Map))
        : null,
  );
}

Map<String, Object?> _toMap(TemplateFile file) {
  return {
    'format': 'gym-template',
    'version': 1,
    'name': file.name,
    'kind': file.kind.storageKey,
    'increments': file.increment.amount > 0,
    'incrementAmount': file.increment.amount,
    'incrementUnit': file.increment.unit.storageKey,
    'restSeconds': file.restSeconds,
    'exerciseRestSeconds': file.exerciseRestSeconds,
    'progressionMode': file.progressionMode.storageKey,
    'volumeTarget': file.volume.target.storageKey,
    'volumeStep': file.volume.step,
    'volumeMaxReps': file.volume.maxReps,
    'rpeTarget': file.rpe.target,
    'rpeAdjust': file.rpe.adjust.storageKey,
    'rpeKgPerPoint': file.rpe.kgPerPoint,
    'rpeRepsPerPoint': file.rpe.repsPerPoint,
    'deloadEnabled': file.deload.enabled,
    'deloadAfter': file.deload.after,
    'deloadPercent': file.deload.percent,
    'anchorMonday': file.anchorMonday,
    if (file.weekStart != DateTime.monday) 'weekStart': file.weekStart,
    if (file.customExercises.isNotEmpty)
      'customExercises': [
        for (final exercise in file.customExercises)
          {
            'key': exercise.storageKey,
            'name': exercise.label,
            'muscleGroup': exercise.muscleGroup.name,
            'equipment': exercise.equipment.name,
            'kind': exercise.kind.name,
          },
      ],
    'startWeightsKg': {
      for (final entry in file.startWeightsKg.entries)
        entry.key.storageKey: entry.value,
    },
    'weekdays': [
      for (final day in file.weekdays)
        {
          'weekday': day.weekday,
          'isRest': day.isRest,
          'workout': day.workoutName,
        },
    ],
    'slots': file.slots,
    if (file.kind == RoutineKind.customPattern)
      'patternStart': file.patternStart,
    if (file.kind == RoutineKind.customPattern)
      'pattern': [
        for (final day in file.pattern)
          {
            'position': day.position,
            'isRest': day.isRest,
            'workout': day.workoutName,
          },
      ],
    'workouts': [
      for (final workout in file.workouts)
        {
          'name': workout.name,
          'setRestSeconds': ?workout.setRestSeconds,
          'exerciseRestSeconds': ?workout.exerciseRestSeconds,
          'exercises': [
            for (final exercise in workout.exercises)
              {
                'exercise': exercise.exercise.storageKey,
                'sets': exercise.sets,
                'reps': exercise.reps,
                'repsMax': ?exercise.repsMax,
                'timed': ?exercise.exercise.timedOverride,
                'note': ?exercise.note,
                'group': ?exercise.groupId,
                'groupRestSeconds': ?exercise.groupRestSeconds,
                if (exercise.customSets.isNotEmpty)
                  'customSets': [
                    for (final set in exercise.customSets)
                      {
                        'reps': set.reps,
                        'repsMax': ?set.repsMax,
                        'weightKg': ?set.weightKg,
                        'warmup': set.warmup,
                        if (set.drop) 'drop': true,
                        'dropPercent': ?set.dropPercent,
                      },
                  ],
                'targetWeightKg': exercise.targetWeightKg,
                'targetMinutes': exercise.targetDurationSeconds == null
                    ? null
                    : exercise.targetDurationSeconds! ~/ 60,
                'targetDurationSeconds': exercise.targetDurationSeconds,
                'targetSpeedKmh': exercise.targetSpeedKmh,
                'restSeconds': exercise.restSeconds,
                'incrementAmount': exercise.increment?.amount,
                'incrementUnit': exercise.increment?.unit.storageKey,
                'intervals': [
                  for (final interval in exercise.intervals)
                    {
                      'speedKmh': interval.speedKmh,
                      'durationSeconds': interval.durationSeconds,
                      'unit': interval.unit.storageKey,
                    },
                ],
              },
          ],
        },
    ],
    if (file.history != null) 'history': _historyToMap(file.history!),
  };
}

Map<String, Object?> _historyToMap(TemplateHistory history) {
  return {
    'sessions': [
      for (final session in history.sessions)
        {
          'day': session.day,
          'workout': session.workoutName,
          'slot': ?session.slotIndex,
          'startedAt': ?session.startedAt?.toIso8601String(),
          'finishedAt': ?session.finishedAt?.toIso8601String(),
          'gymCrowd': ?session.gymCrowd,
          'lifts': [
            for (final lift in session.lifts)
              {
                'exercise': lift.exercise.storageKey,
                'weightKg': lift.weightKg,
                'targetReps': ?lift.targetReps,
                'sets': [
                  for (final set in lift.sets)
                    {
                      'index': set.setIndex,
                      'reps': set.reps,
                      'weightKg': ?set.weightKg,
                      'speedKmh': ?set.speedKmh,
                      'durationSeconds': ?set.durationSeconds,
                      'durationUnit': ?set.durationUnit,
                      if (set.warmup) 'warmup': true,
                      if (set.drop) 'drop': true,
                      if (set.timed) 'timed': true,
                      'rpe': ?set.rpe,
                      'completedAt': ?set.completedAt?.toIso8601String(),
                    },
                ],
              },
          ],
        },
    ],
    'scheduleAdjustments': [
      for (final adjustment in history.scheduleAdjustments)
        {
          'fromDay': adjustment.fromDay,
          'shiftDays': adjustment.shiftDays,
          'kind': adjustment.kind,
        },
    ],
    'dayPicks': [
      for (final pick in history.dayPicks)
        if (pick.isRest)
          {'day': pick.day, 'rest': true}
        else
          {
            'day': pick.day,
            'workout': pick.workoutName,
            'movedFrom': ?pick.movedFrom,
          },
    ],
    'notes': [
      for (final note in history.notes)
        {
          'day': note.day,
          'exercise': ?note.exercise?.storageKey,
          'body': note.body,
        },
    ],
    'nextAdjustments': [
      for (final adjustment in history.nextAdjustments)
        {
          'workout': adjustment.workoutName,
          'exercise': adjustment.exercise.storageKey,
          'afterDay': adjustment.afterDay,
          'instances': adjustment.instances,
          'deltaKg': adjustment.deltaKg,
          'deltaSets': adjustment.deltaSets,
          'deltaReps': adjustment.deltaReps,
        },
    ],
  };
}

List<Map<String, Object?>> _maps(Object? value) {
  return [
    if (value is List)
      for (final item in value)
        if (item is Map) Map<String, Object?>.from(item),
  ];
}

double? _double(Object? value) => value is num ? value.toDouble() : null;

DateTime? _time(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

TemplateHistory _history(Map<String, Object?> map) {
  return TemplateHistory(
    sessions: [
      for (final session in _maps(map['sessions']))
        if (session['day'] is String && session['workout'] is String)
          TemplateSession(
            day: session['day']! as String,
            workoutName: session['workout']! as String,
            slotIndex: session['slot'] is int ? session['slot']! as int : null,
            startedAt: _time(session['startedAt']),
            finishedAt: _time(session['finishedAt']),
            gymCrowd: session['gymCrowd'] is int
                ? session['gymCrowd']! as int
                : null,
            lifts: [
              for (final lift in _maps(session['lifts']))
                if (lift['exercise'] is String)
                  TemplateLift(
                    exercise: Exercise.fromStorage(lift['exercise']! as String),
                    weightKg: _double(lift['weightKg']) ?? 0,
                    targetReps: lift['targetReps'] is int
                        ? lift['targetReps']! as int
                        : null,
                    sets: [
                      for (final set in _maps(lift['sets']))
                        TemplateLoggedSet(
                          setIndex: set['index'] is int
                              ? set['index']! as int
                              : 0,
                          reps: set['reps'] is int ? set['reps']! as int : 0,
                          weightKg: _double(set['weightKg']),
                          speedKmh: _double(set['speedKmh']),
                          durationSeconds: set['durationSeconds'] is int
                              ? set['durationSeconds']! as int
                              : null,
                          durationUnit: set['durationUnit'] as String?,
                          warmup: set['warmup'] == true,
                          drop: set['drop'] == true,
                          timed: set['timed'] == true,
                          rpe: _double(set['rpe']),
                          completedAt: _time(set['completedAt']),
                        ),
                    ],
                  ),
            ],
          ),
    ],
    scheduleAdjustments: [
      for (final adjustment in _maps(map['scheduleAdjustments']))
        if (adjustment['fromDay'] is String &&
            adjustment['shiftDays'] is int &&
            adjustment['kind'] is String)
          TemplateScheduleAdjustment(
            fromDay: adjustment['fromDay']! as String,
            shiftDays: adjustment['shiftDays']! as int,
            kind: adjustment['kind']! as String,
          ),
    ],
    dayPicks: [
      for (final pick in _maps(map['dayPicks']))
        if (pick['day'] is String && pick['workout'] is String)
          TemplateDayPick(
            day: pick['day']! as String,
            workoutName: pick['workout']! as String,
            movedFrom: pick['movedFrom'] is String
                ? pick['movedFrom']! as String
                : null,
          )
        else if (pick['day'] is String && pick['rest'] == true)
          TemplateDayPick(day: pick['day']! as String, workoutName: null),
    ],
    nextAdjustments: [
      for (final adjustment in _maps(map['nextAdjustments']))
        if (adjustment['workout'] is String &&
            adjustment['exercise'] is String &&
            adjustment['afterDay'] is String &&
            adjustment['instances'] is int)
          TemplateNextAdjustment(
            workoutName: adjustment['workout']! as String,
            exercise: Exercise.fromStorage(adjustment['exercise']! as String),
            afterDay: adjustment['afterDay']! as String,
            instances: adjustment['instances']! as int,
            deltaKg: _double(adjustment['deltaKg']) ?? 0,
            deltaSets: adjustment['deltaSets'] is int
                ? adjustment['deltaSets']! as int
                : 0,
            deltaReps: adjustment['deltaReps'] is int
                ? adjustment['deltaReps']! as int
                : 0,
          ),
    ],
    notes: [
      for (final note in _maps(map['notes']))
        if (note['day'] is String && note['body'] is String)
          TemplateNote(
            day: note['day']! as String,
            body: note['body']! as String,
            exercise: note['exercise'] is String
                ? Exercise.fromStorage(note['exercise']! as String)
                : null,
          ),
    ],
  );
}

List<Exercise> _customExercises(Object? value) {
  if (value is! List) {
    return const [];
  }
  final exercises = <Exercise>[];
  for (final item in value) {
    if (item is! Map) {
      continue;
    }
    final map = Map<String, Object?>.from(item);
    final key = map['key'];
    final name = map['name'];
    final muscle = map['muscleGroup'];
    final equipment = map['equipment'];
    if (key is! String ||
        name is! String ||
        name.trim().isEmpty ||
        muscle is! String ||
        equipment is! String) {
      throw ArgumentError('That file is not a template.');
    }
    final registered = Exercise.register(
      Exercise(
        storageKey: key,
        label: name.trim(),
        muscleGroup: MuscleGroup.fromStorage(muscle),
        equipment: Equipment.fromStorage(equipment),
        kind: ExerciseKind.fromStorage(map['kind'] as String?),
        custom: true,
      ),
    );
    if (registered.custom) {
      exercises.add(registered);
    }
  }
  return exercises;
}

Map<Exercise, double> _weights(Object? value) {
  if (value is! Map) {
    return const {};
  }
  final weights = <Exercise, double>{};
  for (final entry in value.entries) {
    final weight = entry.value;
    if (entry.key is String && weight is num) {
      weights[Exercise.fromStorage(entry.key as String)] = weight.toDouble();
    }
  }
  return weights;
}

TemplateWeekday _weekday(Map<String, Object?> day) {
  return TemplateWeekday(
    weekday: day['weekday'] is int ? day['weekday']! as int : DateTime.monday,
    isRest: day['isRest'] == true,
    workoutName: day['workout'] as String?,
  );
}

TemplatePatternDay _patternDay(Map<String, Object?> day) {
  return TemplatePatternDay(
    position: day['position'] is int ? day['position']! as int : 1,
    isRest: day['isRest'] == true,
    workoutName: day['workout'] as String?,
  );
}

TemplateWorkout _workout(Map<String, Object?> workout) {
  final exercises = workout['exercises'];
  return TemplateWorkout(
    name: workout['name'] is String ? workout['name']! as String : 'Workout',
    setRestSeconds: workout['setRestSeconds'] is int
        ? workout['setRestSeconds']! as int
        : null,
    exerciseRestSeconds: workout['exerciseRestSeconds'] is int
        ? workout['exerciseRestSeconds']! as int
        : null,
    exercises: [
      if (exercises is List)
        for (final exercise in exercises)
          if (exercise is Map) _exercise(Map<String, Object?>.from(exercise)),
    ],
  );
}

WeightIncrement _routineIncrement(Map<String, Object?> map) {
  final amount = map['incrementAmount'];
  final unit = map['incrementUnit'];
  if (amount is num && unit is String) {
    return WeightIncrement(
      unit: IncrementUnit.fromStorage(unit),
      amount: amount.toDouble(),
    );
  }
  if (map['increments'] == false) {
    return const WeightIncrement(unit: IncrementUnit.kilograms, amount: 0);
  }
  return standardIncrement;
}

WeightIncrement? _incrementOverride(Map<String, Object?> exercise) {
  final amount = exercise['incrementAmount'];
  final unit = exercise['incrementUnit'];
  if (amount is! num || unit is! String) {
    return null;
  }
  return WeightIncrement(
    unit: IncrementUnit.fromStorage(unit),
    amount: amount.toDouble(),
  );
}

int? _joggingSeconds(Map<String, Object?> exercise) {
  final exact = exercise['targetDurationSeconds'];
  if (exact is int) {
    return exact;
  }
  final minutes = exercise['targetMinutes'];
  if (minutes is int) {
    return minutes * 60;
  }
  return null;
}

TemplateExercise _exercise(Map<String, Object?> exercise) {
  final intervals = exercise['intervals'];
  final customSets = exercise['customSets'];
  final base = Exercise.fromStorage(exercise['exercise'] as String? ?? '');
  return TemplateExercise(
    exercise: exercise['timed'] is bool
        ? base.asTimed(exercise['timed']! as bool)
        : base,
    sets: exercise['sets'] is int ? exercise['sets']! as int : 1,
    reps: exercise['reps'] is int ? exercise['reps']! as int : 1,
    repsMax: exercise['repsMax'] is int ? exercise['repsMax']! as int : null,
    note: exercise['note'] is String ? exercise['note']! as String : null,
    groupId: exercise['group'] is int ? exercise['group']! as int : null,
    groupRestSeconds: exercise['groupRestSeconds'] is int
        ? exercise['groupRestSeconds']! as int
        : null,
    customSets: [
      if (customSets is List)
        for (final set in customSets)
          if (set is Map) _plannedSet(Map<String, Object?>.from(set)),
    ],
    targetWeightKg: exercise['targetWeightKg'] is num
        ? (exercise['targetWeightKg'] as num).toDouble()
        : null,
    targetDurationSeconds: _joggingSeconds(exercise),
    targetSpeedKmh: exercise['targetSpeedKmh'] is num
        ? (exercise['targetSpeedKmh'] as num).toDouble()
        : null,
    restSeconds: exercise['restSeconds'] is int
        ? exercise['restSeconds'] as int
        : null,
    increment: _incrementOverride(exercise),
    intervals: [
      if (intervals is List)
        for (final interval in intervals)
          if (interval is Map) _interval(Map<String, Object?>.from(interval)),
    ],
  );
}

PlannedSet _plannedSet(Map<String, Object?> set) {
  return PlannedSet(
    reps: set['reps'] is int ? set['reps']! as int : 1,
    repsMax: set['repsMax'] is int ? set['repsMax']! as int : null,
    weightKg: set['weightKg'] is num
        ? (set['weightKg']! as num).toDouble()
        : null,
    warmup: set['warmup'] == true,
    drop: set['drop'] == true && set['warmup'] != true,
    dropPercent: set['dropPercent'] is num
        ? (set['dropPercent']! as num).toDouble()
        : null,
  );
}

TemplateInterval _interval(Map<String, Object?> interval) {
  return TemplateInterval(
    speedKmh: interval['speedKmh'] is num
        ? (interval['speedKmh'] as num).toDouble()
        : 0,
    durationSeconds: interval['durationSeconds'] is int
        ? interval['durationSeconds']! as int
        : 0,
    unit: DurationUnit.fromStorage(interval['unit'] as String?),
  );
}
