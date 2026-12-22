import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/progression.dart';
import 'package:gym_app/domain/routine_kind.dart';
import 'package:gym_app/domain/template_file.dart';

/// Ready-made programs offered on the «Nueva rutina» screen. The 12-week
/// A/B template is separate: see `GymRepository.createFromTemplate`.
enum ProgramTemplate {
  fiveThreeOne(
    key: 'five_three_one',
    name: '5/3/1',
    summary: '4 days · 4-week cycles with a deload · intermediate',
    inputs: [
      Exercise.squat,
      Exercise.benchPress,
      Exercise.deadlift,
      Exercise.overheadPress,
    ],
    asksOneRepMax: true,
  ),
  pushPullLegs(
    key: 'push_pull_legs',
    name: 'Push / Pull / Legs',
    summary: '6 days (or 3) · hypertrophy · 8–12 rep ranges',
    inputs: [
      Exercise.benchPress,
      Exercise.overheadPress,
      Exercise.barbellRow,
      Exercise.squat,
    ],
    dayOptions: [6, 3],
  ),
  fullBody(
    key: 'full_body',
    name: 'Full body 3 days',
    summary: '3 days · whole body · volume progression',
    inputs: [
      Exercise.squat,
      Exercise.benchPress,
      Exercise.deadlift,
      Exercise.barbellRow,
      Exercise.overheadPress,
    ],
  ),
  upperLower(
    key: 'upper_lower',
    name: 'Upper / Lower',
    summary: '4 days · strength and hypertrophy',
    inputs: [
      Exercise.benchPress,
      Exercise.barbellRow,
      Exercise.overheadPress,
      Exercise.squat,
      Exercise.deadlift,
    ],
  );

  const ProgramTemplate({
    required this.key,
    required this.name,
    required this.summary,
    required this.inputs,
    this.asksOneRepMax = false,
    this.dayOptions = const [],
  });

  final String key;

  /// English name and summary; the screen translates them.
  final String name;
  final String summary;

  /// Lifts the user gives a weight for. Every other lift is derived.
  final List<Exercise> inputs;

  /// True: [inputs] are one-rep maxes. False: working weights.
  final bool asksOneRepMax;

  /// Days per week to choose from, first is the default. Empty: fixed.
  final List<int> dayOptions;

  /// Every number of training days this program can run on.
  List<int> get daysPerWeek => switch (this) {
    fiveThreeOne || upperLower => const [4],
    fullBody => const [3],
    pushPullLegs => dayOptions,
  };

  /// What to prefill from an estimated one-rep max.
  double prefillFrom(double estimatedMaxKg) {
    return asksOneRepMax
        ? roundToStep(estimatedMaxKg, 2.5)
        : roundToStep(estimatedMaxKg * 0.75, 2.5);
  }

  /// The program for [days] without real weights, to preview its week.
  TemplateFile preview(int days, String Function(String english) translate) {
    return build(
      name: name,
      weightsKg: {for (final lift in inputs) lift: 0},
      days: days,
      translate: translate,
    );
  }

  /// Builds the routine. [weightsKg] holds a weight for every input;
  /// [translate] localizes workout names.
  TemplateFile build({
    required String name,
    required Map<Exercise, double> weightsKg,
    int? days,
    String Function(String english) translate = _same,
  }) {
    for (final input in inputs) {
      final weight = weightsKg[input];
      if (weight == null || weight < 0 || weight.isNaN || weight.isInfinite) {
        throw ArgumentError('Enter a weight for every exercise.');
      }
    }
    final t = translate;
    return switch (this) {
      fiveThreeOne => _fiveThreeOne(name, weightsKg, t),
      pushPullLegs => _pushPullLegs(name, weightsKg, t, days == 3 ? 3 : 6),
      fullBody => _fullBody(name, weightsKg, t),
      upperLower => _upperLower(name, weightsKg, t),
    };
  }
}

String _same(String english) => english;

const _upperStep = WeightIncrement(unit: IncrementUnit.kilograms, amount: 2.5);
const _lowerStep = WeightIncrement(unit: IncrementUnit.kilograms, amount: 5);

/// A lift whose start weight is [factor] × the weight of [from].
({Exercise exercise, Exercise from, double factor}) _derived(
  Exercise exercise,
  Exercise from,
  double factor,
) => (exercise: exercise, from: from, factor: factor);

Map<Exercise, double> _startWeights(
  Map<Exercise, double> inputs,
  List<TemplateWorkout> workouts,
  List<({Exercise exercise, Exercise from, double factor})> derived,
) {
  final starts = <Exercise, double>{};
  final used = {
    for (final workout in workouts)
      for (final exercise in workout.exercises) exercise.exercise,
  };
  for (final exercise in used) {
    if (inputs[exercise] case final weight?) {
      starts[exercise] = weight;
    }
  }
  for (final rule in derived) {
    if (!used.contains(rule.exercise) || starts.containsKey(rule.exercise)) {
      continue;
    }
    final base = inputs[rule.from] ?? 0;
    starts[rule.exercise] = roundToStep(base * rule.factor, 2.5);
  }
  for (final exercise in used) {
    if (exercise.isBodyweight) {
      starts.putIfAbsent(exercise, () => 0);
    }
  }
  return starts;
}

List<TemplateWorkout> _withTargets(
  List<TemplateWorkout> workouts,
  Map<Exercise, double> starts,
) {
  return [
    for (final workout in workouts)
      TemplateWorkout(
        name: workout.name,
        exercises: [
          for (final lift in workout.exercises)
            TemplateExercise(
              exercise: lift.exercise,
              sets: lift.sets,
              reps: lift.reps,
              repsMax: lift.repsMax,
              increment: lift.increment,
              targetWeightKg: starts[lift.exercise] ?? 0,
            ),
        ],
      ),
  ];
}

TemplateExercise _lift(
  Exercise exercise,
  int sets,
  int reps, [
  int? repsMax,
  WeightIncrement? increment,
]) {
  return TemplateExercise(
    exercise: exercise,
    sets: sets,
    reps: reps,
    repsMax: repsMax,
    increment: increment,
  );
}

List<TemplateWeekday> _week(Map<int, String> workouts) {
  return [
    for (var weekday = DateTime.monday; weekday <= DateTime.sunday; weekday++)
      TemplateWeekday(
        weekday: weekday,
        isRest: !workouts.containsKey(weekday),
        workoutName: workouts[weekday],
      ),
  ];
}

TemplateFile _fiveThreeOne(
  String name,
  Map<Exercise, double> oneRepMaxes,
  String Function(String) t,
) {
  final press = t('Press day');
  final deadlift = t('Deadlift day');
  final bench = t('Bench day');
  final squat = t('Squat day');
  final workouts = [
    TemplateWorkout(
      name: press,
      exercises: [
        _lift(Exercise.overheadPress, 3, 5, null, _upperStep),
        _lift(Exercise.dip, 5, 8, 12),
        _lift(Exercise.chinUp, 5, 6, 10),
      ],
    ),
    TemplateWorkout(
      name: deadlift,
      exercises: [
        _lift(Exercise.deadlift, 3, 5, null, _lowerStep),
        _lift(Exercise.pullUp, 5, 5, 10),
        _lift(Exercise.legRaise, 5, 10, 15),
      ],
    ),
    TemplateWorkout(
      name: bench,
      exercises: [
        _lift(Exercise.benchPress, 3, 5, null, _upperStep),
        _lift(Exercise.pushUp, 5, 10, 20),
        _lift(Exercise.invertedRow, 5, 8, 12),
      ],
    ),
    TemplateWorkout(
      name: squat,
      exercises: [
        _lift(Exercise.squat, 3, 5, null, _lowerStep),
        _lift(Exercise.lunge, 5, 10, 15),
        _lift(Exercise.plank, 3, 30),
      ],
    ),
  ];
  final starts = {
    ..._startWeights(const {}, workouts, const []),
    for (final lift in ProgramTemplate.fiveThreeOne.inputs)
      lift: trainingMaxOf(oneRepMaxes[lift]!),
  };
  return TemplateFile(
    name: name,
    kind: RoutineKind.staticWeek,
    increment: _upperStep,
    progressionMode: ProgressionMode.wave,
    restSeconds: 180,
    workouts: _withTargets(workouts, starts),
    weekdays: _week({
      DateTime.monday: press,
      DateTime.tuesday: deadlift,
      DateTime.thursday: bench,
      DateTime.friday: squat,
    }),
    startWeightsKg: starts,
  );
}

TemplateFile _pushPullLegs(
  String name,
  Map<Exercise, double> weights,
  String Function(String) t,
  int days,
) {
  final push = t('Push');
  final pull = t('Pull');
  final legs = t('Legs');
  final workouts = [
    TemplateWorkout(
      name: push,
      exercises: [
        _lift(Exercise.benchPress, 4, 6, 8),
        _lift(Exercise.overheadPress, 3, 8, 10),
        _lift(Exercise.inclineDumbbellPress, 3, 10, 12),
        _lift(Exercise.lateralRaise, 3, 12, 15),
        _lift(Exercise.tricepsPushdown, 3, 10, 12),
      ],
    ),
    TemplateWorkout(
      name: pull,
      exercises: [
        _lift(Exercise.barbellRow, 4, 6, 8),
        _lift(Exercise.latPulldown, 3, 8, 10),
        _lift(Exercise.seatedCableRow, 3, 10, 12),
        _lift(Exercise.facePull, 3, 12, 15),
        _lift(Exercise.dumbbellCurl, 3, 10, 12),
      ],
    ),
    TemplateWorkout(
      name: legs,
      exercises: [
        _lift(Exercise.squat, 4, 6, 8, _lowerStep),
        _lift(Exercise.romanianDeadlift, 3, 8, 10),
        _lift(Exercise.bulgarianSplitSquat, 3, 10, 12),
        _lift(Exercise.dumbbellCalfRaise, 3, 12, 15),
        _lift(Exercise.legRaise, 3, 10, 15),
      ],
    ),
  ];
  final starts = _startWeights(weights, workouts, [
    _derived(Exercise.inclineDumbbellPress, Exercise.benchPress, 0.3),
    _derived(Exercise.lateralRaise, Exercise.overheadPress, 0.2),
    _derived(Exercise.tricepsPushdown, Exercise.benchPress, 0.3),
    _derived(Exercise.latPulldown, Exercise.barbellRow, 0.8),
    _derived(Exercise.seatedCableRow, Exercise.barbellRow, 0.7),
    _derived(Exercise.facePull, Exercise.barbellRow, 0.3),
    _derived(Exercise.dumbbellCurl, Exercise.barbellRow, 0.2),
    _derived(Exercise.romanianDeadlift, Exercise.squat, 0.8),
    _derived(Exercise.bulgarianSplitSquat, Exercise.squat, 0.2),
    _derived(Exercise.dumbbellCalfRaise, Exercise.squat, 0.25),
  ]);
  return TemplateFile(
    name: name,
    kind: RoutineKind.staticWeek,
    increment: _upperStep,
    progressionMode: ProgressionMode.linearVolume,
    restSeconds: 120,
    workouts: _withTargets(workouts, starts),
    weekdays: _week(
      days == 3
          ? {
              DateTime.monday: push,
              DateTime.wednesday: pull,
              DateTime.friday: legs,
            }
          : {
              DateTime.monday: push,
              DateTime.tuesday: pull,
              DateTime.wednesday: legs,
              DateTime.thursday: push,
              DateTime.friday: pull,
              DateTime.saturday: legs,
            },
    ),
    startWeightsKg: starts,
  );
}

TemplateFile _fullBody(
  String name,
  Map<Exercise, double> weights,
  String Function(String) t,
) {
  final day1 = t('Day 1');
  final day2 = t('Day 2');
  final day3 = t('Day 3');
  final workouts = [
    TemplateWorkout(
      name: day1,
      exercises: [
        _lift(Exercise.squat, 3, 6, 8, _lowerStep),
        _lift(Exercise.benchPress, 3, 6, 8),
        _lift(Exercise.barbellRow, 3, 8, 10),
        _lift(Exercise.lateralRaise, 2, 12, 15),
        _lift(Exercise.plank, 3, 30),
      ],
    ),
    TemplateWorkout(
      name: day2,
      exercises: [
        _lift(Exercise.deadlift, 3, 5, 6, _lowerStep),
        _lift(Exercise.overheadPress, 3, 6, 8),
        _lift(Exercise.latPulldown, 3, 8, 10),
        _lift(Exercise.bulgarianSplitSquat, 2, 10, 12),
        _lift(Exercise.hammerCurl, 2, 10, 12),
      ],
    ),
    TemplateWorkout(
      name: day3,
      exercises: [
        _lift(Exercise.frontSquat, 3, 6, 8),
        _lift(Exercise.inclineBenchPress, 3, 8, 10),
        _lift(Exercise.chinUp, 3, 6, 10),
        _lift(Exercise.romanianDeadlift, 3, 8, 10),
        _lift(Exercise.tricepsPushdown, 2, 10, 12),
      ],
    ),
  ];
  final starts = _startWeights(weights, workouts, [
    _derived(Exercise.lateralRaise, Exercise.overheadPress, 0.2),
    _derived(Exercise.latPulldown, Exercise.barbellRow, 0.8),
    _derived(Exercise.bulgarianSplitSquat, Exercise.squat, 0.2),
    _derived(Exercise.hammerCurl, Exercise.barbellRow, 0.2),
    _derived(Exercise.frontSquat, Exercise.squat, 0.75),
    _derived(Exercise.inclineBenchPress, Exercise.benchPress, 0.8),
    _derived(Exercise.romanianDeadlift, Exercise.deadlift, 0.6),
    _derived(Exercise.tricepsPushdown, Exercise.benchPress, 0.3),
  ]);
  return TemplateFile(
    name: name,
    kind: RoutineKind.staticWeek,
    increment: _upperStep,
    progressionMode: ProgressionMode.linearVolume,
    restSeconds: 150,
    workouts: _withTargets(workouts, starts),
    weekdays: _week({
      DateTime.monday: day1,
      DateTime.wednesday: day2,
      DateTime.friday: day3,
    }),
    startWeightsKg: starts,
  );
}

TemplateFile _upperLower(
  String name,
  Map<Exercise, double> weights,
  String Function(String) t,
) {
  final upperA = t('Upper A');
  final lowerA = t('Lower A');
  final upperB = t('Upper B');
  final lowerB = t('Lower B');
  final workouts = [
    TemplateWorkout(
      name: upperA,
      exercises: [
        _lift(Exercise.benchPress, 4, 5, 6),
        _lift(Exercise.barbellRow, 4, 6, 8),
        _lift(Exercise.overheadPress, 3, 8, 10),
        _lift(Exercise.latPulldown, 3, 10, 12),
        _lift(Exercise.skullCrusher, 3, 10, 12),
      ],
    ),
    TemplateWorkout(
      name: lowerA,
      exercises: [
        _lift(Exercise.squat, 4, 5, 6, _lowerStep),
        _lift(Exercise.romanianDeadlift, 3, 8, 10),
        _lift(Exercise.barbellLunge, 3, 10, 12),
        _lift(Exercise.dumbbellCalfRaise, 3, 12, 15),
        _lift(Exercise.legRaise, 3, 10, 15),
      ],
    ),
    TemplateWorkout(
      name: upperB,
      exercises: [
        _lift(Exercise.inclineBenchPress, 3, 8, 10),
        _lift(Exercise.pullUp, 4, 6, 10),
        _lift(Exercise.dumbbellShoulderPress, 3, 10, 12),
        _lift(Exercise.seatedCableRow, 3, 10, 12),
        _lift(Exercise.barbellCurl, 3, 10, 12),
      ],
    ),
    TemplateWorkout(
      name: lowerB,
      exercises: [
        _lift(Exercise.deadlift, 4, 4, 6, _lowerStep),
        _lift(Exercise.frontSquat, 3, 8, 10),
        _lift(Exercise.hipThrust, 3, 10, 12),
        _lift(Exercise.dumbbellCalfRaise, 3, 12, 15),
        _lift(Exercise.plank, 3, 30),
      ],
    ),
  ];
  final starts = _startWeights(weights, workouts, [
    _derived(Exercise.latPulldown, Exercise.barbellRow, 0.8),
    _derived(Exercise.skullCrusher, Exercise.benchPress, 0.3),
    _derived(Exercise.romanianDeadlift, Exercise.deadlift, 0.6),
    _derived(Exercise.barbellLunge, Exercise.squat, 0.4),
    _derived(Exercise.dumbbellCalfRaise, Exercise.squat, 0.25),
    _derived(Exercise.inclineBenchPress, Exercise.benchPress, 0.8),
    _derived(Exercise.dumbbellShoulderPress, Exercise.overheadPress, 0.35),
    _derived(Exercise.seatedCableRow, Exercise.barbellRow, 0.7),
    _derived(Exercise.barbellCurl, Exercise.barbellRow, 0.35),
    _derived(Exercise.frontSquat, Exercise.squat, 0.75),
    _derived(Exercise.hipThrust, Exercise.deadlift, 0.6),
  ]);
  return TemplateFile(
    name: name,
    kind: RoutineKind.staticWeek,
    increment: _upperStep,
    progressionMode: ProgressionMode.linearVolume,
    restSeconds: 150,
    workouts: _withTargets(workouts, starts),
    weekdays: _week({
      DateTime.monday: upperA,
      DateTime.tuesday: lowerA,
      DateTime.thursday: upperB,
      DateTime.friday: lowerB,
    }),
    startWeightsKg: starts,
  );
}
