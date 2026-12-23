import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/progression.dart';
import 'package:gym_app/domain/routine_kind.dart';
import 'package:gym_app/domain/schedule.dart';
import 'package:gym_app/domain/skipped.dart';

/// Rest between strength sets when an exercise does not override it.
const defaultRestSeconds = 90;

/// Rest after the last set of an exercise, before the next exercise.
const defaultExerciseRestSeconds = 120;

/// `8` for a fixed count, `8–12` for a range.
String repsLabel(int reps, int? repsMax) {
  if (repsMax == null || repsMax <= reps) {
    return '$reps';
  }
  return '$reps–$repsMax';
}

/// One planned strength set. Warm-ups come before the working sets and do
/// not count for progression or volume. A drop set follows the set it drops
/// from with no rest; it counts for volume but not for progression.
class PlannedSet {
  const PlannedSet({
    required this.reps,
    this.repsMax,
    this.weightKg,
    this.warmup = false,
    this.drop = false,
    this.dropPercent,
  });

  /// Bottom of the rep range, or the fixed rep count.
  final int reps;

  /// Top of the rep range. Null is a fixed rep count.
  final int? repsMax;
  final double? weightKg;
  final bool warmup;

  /// Dropped from the set before it, straight after it.
  final bool drop;

  /// For a drop: its weight as a share (in %) of the set it drops from.
  /// Null uses [weightKg].
  final double? dropPercent;

  int get topReps => repsMax != null && repsMax! > reps ? repsMax! : reps;
  bool get isRange => repsMax != null && repsMax! > reps;

  /// A working set: neither a warm-up nor a drop.
  bool get isWork => !warmup && !drop;

  PlannedSet copyWith({
    int? reps,
    int? Function()? repsMax,
    double? Function()? weightKg,
    bool? warmup,
    bool? drop,
    double? Function()? dropPercent,
  }) {
    return PlannedSet(
      reps: reps ?? this.reps,
      repsMax: repsMax == null ? this.repsMax : repsMax(),
      weightKg: weightKg == null ? this.weightKg : weightKg(),
      warmup: warmup ?? this.warmup,
      drop: drop ?? this.drop,
      dropPercent: dropPercent == null ? this.dropPercent : dropPercent(),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PlannedSet &&
      other.reps == reps &&
      other.repsMax == repsMax &&
      other.weightKg == weightKg &&
      other.warmup == warmup &&
      other.drop == drop &&
      other.dropPercent == dropPercent;

  @override
  int get hashCode =>
      Object.hash(reps, repsMax, weightKg, warmup, drop, dropPercent);
}

/// Weight of a drop at [percent] of [motherKg], to the nearest half kilo.
double dropWeight(double motherKg, double percent) =>
    ((motherKg * percent / 100) / 0.5).round() * 0.5;

/// Added after a finished session when an exercise does not override it.
const standardIncrement = WeightIncrement(
  unit: IncrementUnit.kilograms,
  amount: 2.5,
);

enum IncrementUnit {
  kilograms('kg'),
  percent('percent');

  const IncrementUnit(this.storageKey);

  final String storageKey;

  String get label => this == IncrementUnit.kilograms ? 'kg' : '%';

  static IncrementUnit fromStorage(String? key) {
    return IncrementUnit.values.firstWhere(
      (unit) => unit.storageKey == key,
      orElse: () => IncrementUnit.kilograms,
    );
  }
}

class WeightIncrement {
  const WeightIncrement({required this.unit, required this.amount});

  final IncrementUnit unit;
  final double amount;
}

class RoutineListItem {
  const RoutineListItem({
    required this.id,
    required this.name,
    required this.isCurrent,
    required this.isTemplate,
    required this.kind,
  });

  final int id;
  final String name;
  final bool isCurrent;
  final bool isTemplate;
  final RoutineKind kind;
}

class WeekdayRow {
  const WeekdayRow({
    required this.weekday,
    required this.isRest,
    required this.workoutId,
    required this.workoutName,
  });

  final int weekday;
  final bool isRest;
  final int? workoutId;
  final String? workoutName;
}

/// One numbered day in a custom pattern. [position] starts at 1.
class PatternDayRow {
  const PatternDayRow({
    required this.position,
    required this.isRest,
    required this.workoutId,
    required this.workoutName,
  });

  final int position;
  final bool isRest;
  final int? workoutId;
  final String? workoutName;
}

class WorkoutSummary {
  const WorkoutSummary({
    required this.id,
    required this.name,
    required this.position,
  });

  final int id;
  final String name;
  final int position;
}

class PlanDay {
  const PlanDay({
    required this.date,
    required this.isToday,
    required this.isRest,
    required this.needsWorkout,
    required this.workoutName,
    required this.shortLabel,
    required this.logged,
    required this.canLog,
    this.swapped = false,
    this.movedFrom,
    this.movedTo,
  });

  /// The day whose workout was moved here ("From Thursday").
  final DateTime? movedFrom;

  /// The day this one's workout was moved to ("Moved to Wednesday").
  final DateTime? movedTo;

  final DateTime date;
  final bool isToday;
  final bool isRest;
  final bool needsWorkout;
  final String? workoutName;
  final String shortLabel;
  final bool logged;
  final bool canLog;

  /// The day was swapped to another workout or to rest, off the plan.
  final bool swapped;
}

/// What the swap control of one day offers. See `GymRepository.daySwap`.
class DaySwap {
  const DaySwap({
    required this.routineId,
    required this.day,
    required this.workouts,
    required this.workoutId,
    required this.isRest,
    required this.swapped,
    required this.logged,
  });

  final int routineId;
  final DateTime day;
  final List<WorkoutSummary> workouts;

  /// The workout the day has now, if any.
  final int? workoutId;
  final bool isRest;

  /// The day differs from the plan because of a swap.
  final bool swapped;

  /// The day has logs, so it can't be swapped.
  final bool logged;
}

String planShortLabel({
  required bool isRest,
  required bool needsWorkout,
  String? workoutName,
}) {
  if (isRest) {
    return '–';
  }
  if (needsWorkout || workoutName == null || workoutName.trim().isEmpty) {
    return '?';
  }
  final letter = RegExp(r'^Workout ([A-Z])$').firstMatch(workoutName.trim());
  if (letter != null) {
    return letter.group(1)!;
  }
  final trimmed = workoutName.trim();
  if (trimmed.length <= 3) {
    return trimmed;
  }
  return trimmed.substring(0, 1).toUpperCase();
}

/// Calendar label for a custom-pattern day. Short names stay whole.
String patternCalendarLabel({
  required bool isRest,
  required bool needsWorkout,
  String? workoutName,
}) {
  if (isRest) {
    return '–';
  }
  if (needsWorkout || workoutName == null || workoutName.trim().isEmpty) {
    return '?';
  }
  final trimmed = workoutName.trim();
  if (trimmed.length <= 4) {
    return trimmed;
  }
  return trimmed.substring(0, 3);
}

class RoutineDetails {
  const RoutineDetails({
    required this.id,
    required this.name,
    required this.isCurrent,
    required this.anchorMonday,
    required this.kind,
    this.increment = standardIncrement,
    this.restSeconds = defaultRestSeconds,
    this.exerciseRestSeconds = defaultExerciseRestSeconds,
    this.progressionMode = ProgressionMode.linearWeight,
    this.volume = const VolumeSettings(),
    this.rpe = const RpeSettings(),
    this.deload = const DeloadSettings(),
    required this.days,
    required this.workouts,
    required this.startWeightsKg,
    this.patternStart,
    this.pattern = const [],
    this.shifts = const [],
    this.weekStart = DateTime.monday,
  });

  final int id;
  final String name;
  final bool isCurrent;
  final DateTime? anchorMonday;
  final RoutineKind kind;
  final WeightIncrement increment;

  /// Rest between sets of one exercise.
  final int restSeconds;

  /// Rest between one exercise and the next.
  final int exerciseRestSeconds;

  /// How lifts move forward. Independent of [kind].
  final ProgressionMode progressionMode;

  /// Used when [progressionMode] is linear volume.
  final VolumeSettings volume;

  /// Used when [progressionMode] is RPE.
  final RpeSettings rpe;

  /// Used when [progressionMode] is linear weight.
  final DeloadSettings deload;
  final List<WeekdayRow> days;
  final List<WorkoutSummary> workouts;
  final Map<Exercise, double> startWeightsKg;

  /// First calendar day of a custom pattern. Null for other routines.
  final DateTime? patternStart;
  final List<PatternDayRow> pattern;

  /// Weekday the week starts on. Days are listed from it. A 12-week
  /// template always starts on Monday.
  final int weekStart;

  /// Answers to skipped workouts that moved the calendar forward.
  final List<ScheduleShift> shifts;

  /// Calendar date whose plan applies on the real [day], or null when [day]
  /// falls in a gap and is a rest day.
  DateTime? scheduleDay(DateTime day) =>
      inScheduleGap(day, shifts) ? null : scheduleDate(day, shifts);

  bool get isTemplate => anchorMonday != null;
  bool get isStatic => kind == RoutineKind.staticWeek;
  bool get isDynamic => kind == RoutineKind.dynamicDay;
  bool get isPattern => kind == RoutineKind.customPattern;

  /// Pattern entry that falls on [day], or null when this is not a pattern
  /// or the sequence is empty.
  PatternDayRow? stepOn(DateTime day) {
    if (patternStart == null || pattern.isEmpty) {
      return null;
    }
    return pattern[patternIndex(
      start: patternStart!,
      day: day,
      length: pattern.length,
    )];
  }
}

class WorkoutExerciseDetails {
  const WorkoutExerciseDetails({
    required this.id,
    required this.exercise,
    required this.sets,
    required this.reps,
    required this.position,
    this.repsMax,
    this.targetWeightKg,
    this.targetDurationSeconds,
    this.targetSpeedKmh,
    this.restSeconds,
    this.increment,
    this.volumeStep,
    this.intervals = const [],
    this.customSets = const [],
    this.note,
    this.groupId,
    this.groupRestSeconds,
    this.equipmentId,
  });

  final int id;
  final Exercise exercise;

  /// The user's equipment item used by default. See `EquipmentItems`.
  final int? equipmentId;

  /// Superset or circuit. See `WorkoutExercises.groupId`.
  final int? groupId;
  final int? groupRestSeconds;

  /// Fixed note shown every session of the workout.
  final String? note;

  /// Working sets. Warm-ups are not counted.
  final int sets;

  /// Reps of the working sets, or the bottom of their range.
  final int reps;

  /// Top of the rep range. Null is a fixed rep count.
  final int? repsMax;
  final int position;

  /// Weight of the last working set. Progression moves it.
  final double? targetWeightKg;

  /// Sets planned one by one. Empty repeats [sets] × [reps] at
  /// [targetWeightKg] with no warm-ups.
  final List<PlannedSet> customSets;

  /// Jogging length in seconds.
  final int? targetDurationSeconds;
  final double? targetSpeedKmh;

  /// Null uses the routine rest.
  final int? restSeconds;

  /// Null uses the routine increment.
  final WeightIncrement? increment;

  /// Null uses the routine volume step.
  final int? volumeStep;
  final List<LoggedInterval> intervals;

  bool get hasCustomSets => customSets.isNotEmpty;

  /// Every strength set in order, warm-ups first.
  List<PlannedSet> get plannedSets {
    if (customSets.isNotEmpty) {
      return customSets;
    }
    return [
      for (var index = 0; index < sets; index++)
        PlannedSet(reps: reps, repsMax: repsMax, weightKg: targetWeightKg),
    ];
  }

  int get warmupCount => customSets.where((set) => set.warmup).length;
}

class WorkoutDetails {
  const WorkoutDetails({
    required this.id,
    required this.routineId,
    required this.name,
    required this.exercises,
    this.setRestSeconds,
    this.exerciseRestSeconds,
  });

  final int id;
  final int routineId;
  final String name;
  final List<WorkoutExerciseDetails> exercises;

  /// Override the routine rests. Null uses the routine.
  final int? setRestSeconds;
  final int? exerciseRestSeconds;
}

class PrescribedExercise {
  const PrescribedExercise({
    required this.exercise,
    required this.sets,
    required this.reps,
    required this.weightKg,
    this.repsMax,
    this.targetDurationSeconds,
    this.targetSpeedKmh,
    this.restSeconds = defaultRestSeconds,
    this.exerciseRestSeconds = defaultExerciseRestSeconds,
    this.intervals = const [],
    this.previousKg,
    this.previousReps,
    this.plannedSets = const [],
    this.adjusted = false,
    this.deloadFromKg,
    this.groupId,
    this.groupRestSeconds,
    this.equipmentId,
    int? planReps,
  }) : planReps = planReps ?? reps;

  final Exercise exercise;

  /// Default equipment item of the workout exercise.
  final int? equipmentId;

  /// Working sets. Warm-ups are not counted.
  final int sets;

  /// Reps to do this session. Progression may move them off the plan.
  final int reps;
  final int? repsMax;

  /// Weight of the last working set for today, after progression.

  /// A change set after a previous session moved today's values.
  final bool adjusted;

  /// The stalled weight when progression deloads today. See `deloadWeight`.
  final double? deloadFromKg;

  /// Superset or circuit, and the rest after each round (null uses the
  /// rest between exercises).
  final int? groupId;
  final int? groupRestSeconds;

  /// Reps written in the workout. Logs are keyed by these, so a 4-rep and an
  /// 8-rep stream of one lift stay apart even when progression adds reps.
  final int planReps;
  final double? weightKg;

  /// Every strength set for today, warm-ups first, with today's weights.
  /// Empty for cardio.
  final List<PlannedSet> plannedSets;

  /// Weight and rep total of the previous logged session of this lift.
  /// Null when there is none or the exercise is cardio.
  final double? previousKg;
  final int? previousReps;

  /// Jogging length in seconds.
  final int? targetDurationSeconds;
  final double? targetSpeedKmh;

  /// Rest after a set of this exercise. Already resolved from the routine.
  final int restSeconds;

  /// Rest after the last set, before the next exercise. Already resolved.
  final int exerciseRestSeconds;
  final List<LoggedInterval> intervals;

  int get warmupCount => plannedSets.where((set) => set.warmup).length;
}

/// A saved change to the next instances of one exercise.
class NextAdjustmentItem {
  const NextAdjustmentItem({
    required this.id,
    required this.workoutId,
    required this.workoutName,
    required this.exercise,
    required this.change,
    required this.instances,
    required this.remaining,
    required this.afterDay,
  });

  final int id;
  final int workoutId;
  final String workoutName;
  final Exercise exercise;
  final NextChange change;
  final int instances;

  /// Instances not yet logged.
  final int remaining;
  final DateTime afterDay;
}

class ProgressPoint {
  const ProgressPoint({
    required this.day,
    required this.value,
    this.equipmentId,
  });

  final DateTime day;
  final double value;

  /// The user's equipment item the point was lifted with. Null for none.
  final int? equipmentId;
}

class ProgressSeries {
  const ProgressSeries({
    required this.label,
    required this.unit,
    required this.points,
  });

  final String label;
  final String unit;
  final List<ProgressPoint> points;
}

class ExerciseProgress {
  const ExerciseProgress({required this.exercise, required this.series});

  final Exercise exercise;
  final List<ProgressSeries> series;
}

class RoutineExerciseProgress {
  const RoutineExerciseProgress({
    required this.exercise,
    required this.title,
    required this.sessions,
    required this.latestLabel,
    this.latestValue,
    this.latestUnit,
    this.targetReps,
    this.points = const [],
  });

  /// The sessions behind the trend, oldest first.
  final List<ProgressPoint> points;

  final Exercise exercise;
  final String title;
  final int? targetReps;
  final int sessions;
  final String? latestLabel;

  /// The figure behind [latestLabel], so screens can show it in lb.
  final double? latestValue;
  final String? latestUnit;
}

class ActivityDay {
  const ActivityDay({
    required this.date,
    required this.logged,
    required this.isToday,
    this.workoutName,
    this.planName,
    this.planRest = false,
    this.planNeedsWorkout = false,
  });

  final DateTime date;
  final bool logged;
  final bool isToday;
  final String? workoutName;

  /// Workout a custom pattern assigns to this date. Null for other routines.
  final String? planName;
  final bool planRest;
  final bool planNeedsWorkout;

  bool get showsPlan => planRest || planNeedsWorkout || planName != null;
}

sealed class TodayView {
  const TodayView();
}

class TodayNone extends TodayView {
  const TodayNone();
}

class TodayRest extends TodayView {
  const TodayRest();
}

class TodayNoSession extends TodayView {
  const TodayNoSession();
}

class TodayNeedsWorkout extends TodayView {
  const TodayNeedsWorkout();
}

class TodayWorkout extends TodayView {
  const TodayWorkout({
    required this.workoutId,
    required this.workoutName,
    required this.trainingSlotId,
    required this.logged,
    required this.exercises,
    this.choices = const [],
  });

  final int workoutId;
  final String workoutName;
  final int? trainingSlotId;
  final bool logged;
  final List<PrescribedExercise> exercises;

  /// Other workouts the user can do today. Empty on a static routine.
  final List<WorkoutSummary> choices;

  bool get hasStrength => exercises.any(
    (exercise) => exercise.exercise.kind == ExerciseKind.strength,
  );
}

class HomeData {
  const HomeData({
    required this.day,
    required this.routineId,
    required this.routineName,
    required this.today,
    this.kind,
    this.missed = const [],
    this.skippedToday = false,
    this.nextWorkout,
  });

  final DateTime day;
  final int? routineId;
  final String? routineName;
  final TodayView today;
  final RoutineKind? kind;

  /// Planned workouts since the last session that were never logged.
  final List<MissedWorkout> missed;

  /// The user chose to skip today's workout and keep the calendar.
  final bool skippedToday;

  /// First planned workout after today, when the calendar has one soon.
  final MissedWorkout? nextWorkout;
}

/// A planned workout on a real day: one that passed without a session, or
/// the next one coming.
class MissedWorkout {
  const MissedWorkout({required this.date, this.workoutName});

  final DateTime date;
  final String? workoutName;
}

class LoggedInterval {
  const LoggedInterval({
    required this.speedKmh,
    required this.durationSeconds,
    required this.unit,
  });

  final double speedKmh;
  final int durationSeconds;
  final DurationUnit unit;
}

/// A planned rep range, such as 4–6. [max] is always above [min].
class RepRange {
  const RepRange(this.min, this.max) : assert(max > min);

  /// The range from [reps] to [repsMax], or null for a fixed rep count.
  static RepRange? of(int reps, int? repsMax) =>
      repsMax != null && repsMax > reps ? RepRange(reps, repsMax) : null;

  final int min;
  final int max;

  bool contains(int reps) => reps >= min && reps <= max;

  @override
  bool operator ==(Object other) =>
      other is RepRange && other.min == min && other.max == max;

  @override
  int get hashCode => Object.hash(min, max);

  @override
  String toString() => '$min–$max';
}

class LoggedLift {
  const LoggedLift({
    required this.exercise,
    required this.weightKg,
    required this.reps,
    this.targetReps,
    this.setWeights,
    this.setRpe,
    this.setIndexes,
    this.setRanges,
    this.warmupCount = 0,
    this.speedKmh,
    this.durationSeconds,
    this.intervals = const [],
    this.setEquipment,
  });

  final Exercise exercise;

  /// Equipment item of each set, as logged. Null entries had none.
  final List<int?>? setEquipment;

  /// Equipment item of the last set logged with one.
  int? get equipmentId =>
      setEquipment?.lastWhere((id) => id != null, orElse: () => null);

  /// Weight of the last working set.
  final double weightKg;

  /// Reps of every set, warm-ups first.
  final List<int> reps;

  /// How many of the first [reps] are warm-ups.
  final int warmupCount;

  /// One weight per set. Null entries fall back to [weightKg].
  final List<double?>? setWeights;

  /// One RPE per set, when entered.
  final List<double?>? setRpe;

  /// The place of each set in the session, as logged. Sets can be logged
  /// out of order, so a set left open leaves a gap. Null means 0, 1, 2…
  final List<int>? setIndexes;

  /// The rep range each set aimed at when it was logged. Null entries had
  /// a fixed rep count.
  final List<RepRange?>? setRanges;

  /// Rep target of the planned slot, so 4-rep and 8-rep logs stay apart.
  final int? targetReps;
  final double? speedKmh;
  final int? durationSeconds;
  final List<LoggedInterval> intervals;
}

class LogExerciseSeed {
  const LogExerciseSeed({
    required this.exercise,
    required this.sets,
    required this.targetReps,
    this.substitute,
    required this.weightKg,
    required this.reps,
    this.speedKmh,
    this.durationSeconds,
    this.plan = const [],
    this.completed,
    this.strengthSets = const [],
    this.restSeconds = defaultRestSeconds,
    this.exerciseRestSeconds = defaultExerciseRestSeconds,
    this.repsMax,
    this.previousKg,
    this.previousReps,
    this.groupId,
    this.groupRestSeconds,
    String? origin,
    this.added = false,
    this.equipmentId,
  }) : _origin = origin;

  /// Equipment item the sets are done with: as logged, else the workout's
  /// default. Null for none.
  final int? equipmentId;

  final Exercise exercise;

  final String? _origin;

  /// Storage key of the workout's exercise this one stands for. Null for an
  /// exercise added to the day.
  String? get origin => added ? null : (_origin ?? exercise.storageKey);

  /// Added to this day only; the workout does not have it.
  final bool added;

  /// The exercise actually done: [substitute] when there is one.
  Exercise get current => substitute ?? exercise;

  /// Superset or circuit, as on [PrescribedExercise].
  final int? groupId;
  final int? groupRestSeconds;

  /// Previous logged session of this lift, as on [PrescribedExercise].
  final double? previousKg;
  final int? previousReps;

  /// Logged in place of [exercise] for this session only.
  final Exercise? substitute;

  /// Working sets. Warm-ups are not counted.
  final int sets;
  final int targetReps;

  /// Top of the rep range. Null is a fixed rep count.
  final int? repsMax;
  final double? weightKg;
  final List<int> reps;
  final double? speedKmh;
  final int? durationSeconds;

  /// Sprint targets for the timer. The first interval is the warm-up.
  final List<LoggedInterval> plan;

  /// A sprint already logged today. Null until the timer has been run.
  final List<LoggedInterval>? completed;

  /// Planned strength sets, warm-ups first. Empty for cardio.
  final List<StrengthSet> strengthSets;
  final int restSeconds;

  /// Rest after the last set, before the next exercise.
  final int exerciseRestSeconds;

  int get warmupCount => strengthSets.where((set) => set.warmup).length;
}

class StrengthSet {
  const StrengthSet({
    required this.placeholderKg,
    required this.placeholderReps,
    this.placeholderRepsMax,
    this.warmup = false,
    this.drop = false,
    this.loggedKg,
    this.loggedReps,
    this.loggedRpe,
    this.loggedRange,
    this.loggedEquipmentId,
  });

  /// Equipment item the set was logged with.
  final int? loggedEquipmentId;
  final double placeholderKg;
  final int placeholderReps;

  /// The range the set aimed at when it was logged. Wins over the plan.
  final RepRange? loggedRange;

  /// The rep range of this set, as logged or else as planned. Null for a
  /// fixed rep count and for warm-ups.
  RepRange? get range => warmup || drop
      ? null
      : loggedRange ?? RepRange.of(placeholderReps, placeholderRepsMax);

  /// Top of the planned rep range. Null is a fixed rep count.
  final int? placeholderRepsMax;
  final bool warmup;

  /// A drop from the set before it. See [PlannedSet.drop].
  final bool drop;
  final double? loggedKg;
  final int? loggedReps;
  final double? loggedRpe;

  bool get done => loggedReps != null;

  double get displayKg => loggedKg ?? placeholderKg;
  int get displayReps => loggedReps ?? placeholderReps;
}

class LogFormData {
  const LogFormData({
    required this.routineId,
    required this.workoutId,
    required this.trainingSlotId,
    required this.day,
    required this.workoutName,
    required this.updating,
    required this.exercises,
  });

  final int routineId;
  final int workoutId;
  final int? trainingSlotId;
  final DateTime day;
  final String workoutName;
  final bool updating;
  final List<LogExerciseSeed> exercises;
}

/// A lift whose next session will be lighter after a stall.
class DeloadNotice {
  const DeloadNotice({
    required this.workoutId,
    required this.exercise,
    required this.fromKg,
    required this.toKg,
  });

  final int workoutId;
  final Exercise exercise;
  final double fromKg;
  final double toKg;
}

/// One day's body weight.
const bodyWeightManual = 'manual';
const bodyWeightHealth = 'health';

class BodyWeightEntry {
  const BodyWeightEntry({
    required this.day,
    required this.weightKg,
    this.fromHealth = false,
  });

  final DateTime day;
  final double weightKg;

  /// Read from Health Connect, not typed in the app.
  final bool fromHealth;
}

/// A workout with a start and an end, as Health Connect stores it.
class FinishedSession {
  const FinishedSession({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    required this.running,
  });

  final int id;
  final String title;
  final DateTime start;
  final DateTime end;

  /// Only jogging or sprints: a run, not strength training.
  final bool running;
}

/// Workouts this week for the home widget. [planned] is null when the
/// routine has no fixed days this week.
class WeekProgress {
  const WeekProgress({
    required this.done,
    required this.planned,
    required this.streakWeeks,
  });

  final int done;
  final int? planned;
  final int streakWeeks;
}
