import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';

/// Rounds to the nearest hundredth of a kilogram.
double roundKg(double kilograms) => (kilograms * 100).round() / 100;

String formatKg(double kilograms) {
  final rounded = roundKg(kilograms);
  if (rounded == rounded.roundToDouble()) {
    return rounded.toStringAsFixed(0);
  }
  final text = rounded.toStringAsFixed(2);
  if (text.endsWith('0')) {
    return rounded.toStringAsFixed(1);
  }
  return text;
}

String formatIncrement(WeightIncrement increment) {
  final amount = formatKg(increment.amount);
  return switch (increment.unit) {
    IncrementUnit.kilograms => '$amount kg',
    IncrementUnit.percent => '$amount%',
  };
}

/// Accepts a comma as the decimal mark.
double? tryParseKg(String text) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  if (value == null || value < 0 || value.isNaN || value.isInfinite) {
    return null;
  }
  return roundKg(value);
}

/// Next weight for one lift in one routine.
///
/// The previous logged session of that lift is the only input. More than 24
/// reps adds [increment]. Kilograms are added. A percent is that share of the
/// previous weight. An amount of zero leaves the weight where it is. A
/// finished 5×5 is 25 reps, so the increase requires every rep. Deloads are
/// added by [LinearWeightProgression]. With no previous session, the
/// starting weight is used.
double? prescribe({
  required double? previousWeightKg,
  required int? previousReps,
  required double? startWeightKg,
  WeightIncrement increment = standardIncrement,
}) {
  if (previousWeightKg == null) {
    return startWeightKg == null ? null : roundKg(startWeightKg);
  }
  if (previousReps != null && previousReps > 24 && increment.amount > 0) {
    final next = switch (increment.unit) {
      IncrementUnit.kilograms => previousWeightKg + increment.amount,
      IncrementUnit.percent => previousWeightKg * (1 + increment.amount / 100),
    };
    return roundKg(next);
  }
  return roundKg(previousWeightKg);
}

/// A change the user asked for on the next instances of one exercise.
class NextChange {
  const NextChange({this.deltaKg = 0, this.deltaSets = 0, this.deltaReps = 0});

  final double deltaKg;
  final int deltaSets;
  final int deltaReps;

  bool get isEmpty => deltaKg == 0 && deltaSets == 0 && deltaReps == 0;

  NextChange operator +(NextChange other) => NextChange(
    deltaKg: deltaKg + other.deltaKg,
    deltaSets: deltaSets + other.deltaSets,
    deltaReps: deltaReps + other.deltaReps,
  );

  /// Applies the change on top of what progression suggested.
  Prescription apply(Prescription base) {
    final weight = base.weightKg;
    final sets = base.sets + deltaSets;
    final reps = base.reps + deltaReps;
    return Prescription(
      weightKg: weight == null
          ? null
          : roundKg(weight + deltaKg < 0 ? 0 : weight + deltaKg),
      sets: sets < 1 ? 1 : sets,
      reps: reps < 1 ? 1 : reps,
    );
  }
}

/// True when a set the user entered differs from what progression suggested.
///
/// Suggestions are only a proposal. The user may log any weight or reps,
/// and the next session progresses from what was logged.
bool isOverride({
  required double kg,
  required int reps,
  required double suggestedKg,
  required int suggestedReps,
  RepRange? range,
}) {
  return roundKg(kg) != roundKg(suggestedKg) ||
      (range == null ? reps != suggestedReps : !range.contains(reps));
}

/// How a routine moves its lifts forward from one session to the next.
///
/// It is separate from [RoutineKind], which only decides the calendar.
enum ProgressionMode {
  /// Repeats the last logged values. The user changes them by hand.
  none('none', 'Manual'),

  /// Adds weight after a finished session. This is the original behaviour.
  linearWeight('linear_weight', 'Linear weight'),

  /// Adds reps or sets instead of weight. See [LinearVolumeProgression].
  linearVolume('linear_volume', 'Linear volume'),

  /// Moves weight or reps by how hard the last session felt. Advanced mode.
  rpe('rpe', 'RPE'),

  /// 5/3/1: percentages of a training max in 4-week cycles. See
  /// [WaveProgression].
  wave('wave_531', '5/3/1');

  const ProgressionMode(this.storageKey, this.label);

  final String storageKey;
  final String label;

  static ProgressionMode fromStorage(String? value) {
    return ProgressionMode.values.firstWhere(
      (mode) => mode.storageKey == value,
      orElse: () => ProgressionMode.linearWeight,
    );
  }
}

/// What was logged the previous time this lift was done in this routine.
class PreviousPerformance {
  const PreviousPerformance({
    required this.weightKg,
    required this.reps,
    this.rpe = const [],
  });

  final double weightKg;

  /// Reps of each logged set, in order.
  final List<int> reps;

  /// RPE of each logged set, when the user entered it.
  final List<double?> rpe;

  /// Mean of the entered RPE values. Null when none was entered.
  double? get averageRpe {
    final values = [
      for (final value in rpe)
        if (value != null) value,
    ];
    if (values.isEmpty) {
      return null;
    }
    return values.reduce((a, b) => a + b) / values.length;
  }

  int get totalReps => reps.fold(0, (sum, value) => sum + value);
  int get sets => reps.length;
}

/// Everything a [ProgressionStrategy] may read to plan the next session.
class ProgressionInput {
  const ProgressionInput({
    required this.plannedSets,
    required this.plannedReps,
    required this.startWeightKg,
    this.previous,
    this.increment = standardIncrement,
    this.volume = const VolumeSettings(),
    this.rpe = const RpeSettings(),
    this.recent = const [],
    this.deload = const DeloadSettings(),
    this.sessionsBefore = 0,
  });

  /// Logged sessions of this lift in the routine before the day planned.
  /// Only read by [WaveProgression].
  final int sessionsBefore;

  /// Sets and reps written in the routine.
  final int plannedSets;
  final int plannedReps;

  /// Weight to use when the lift has never been logged.
  final double? startWeightKg;

  /// Null when the lift has never been logged in this routine.
  final PreviousPerformance? previous;
  final WeightIncrement increment;

  /// Only read by [LinearVolumeProgression].
  final VolumeSettings volume;

  /// Only read by [RpeProgression].
  final RpeSettings rpe;

  /// Recent sessions of this lift, newest first. The first one is
  /// [previous]. Only read for deloads, so it may hold fewer sessions.
  final List<PreviousPerformance> recent;

  /// Only read by [LinearWeightProgression].
  final DeloadSettings deload;

  /// Weights are rounded to multiples of this: the exercise increment in
  /// kilograms, or 2.5 kg when it is a percent or zero.
  double get stepKg =>
      increment.unit == IncrementUnit.kilograms && increment.amount > 0
      ? increment.amount
      : 2.5;
}

/// When linear weight progression takes weight off after a stall.
class DeloadSettings {
  const DeloadSettings({
    this.enabled = true,
    this.after = 3,
    this.percent = 10,
  });

  final bool enabled;

  /// Failed sessions in a row at the same weight that trigger a deload.
  final int after;

  /// Share of the weight taken off.
  final double percent;
}

/// Rounds [kilograms] to the nearest multiple of [stepKg] (1.25 kg with
/// micro plates, 2 kg for dumbbells, 5 lb, …).
double roundToStep(double kilograms, double stepKg) {
  if (stepKg <= 0 || stepKg.isNaN) {
    return roundKg(kilograms);
  }
  return roundKg((kilograms / stepKg).round() * stepKg);
}

/// The weight after a stall, or null when there is no deload.
///
/// A session fails when it has fewer reps than planned. The last
/// [DeloadSettings.after] sessions must all fail, all at the weight of the
/// last one. One success in between, or a changed weight, starts the count
/// again. The next weight is [DeloadSettings.percent] lighter, rounded to
/// the exercise step, and the lift climbs back up from there.
double? deloadWeight(ProgressionInput input) {
  final rules = input.deload;
  final previous = input.previous;
  if (!rules.enabled || previous == null || rules.after < 1) {
    return null;
  }
  final recent = input.recent.isEmpty ? [previous] : input.recent;
  if (recent.length < rules.after) {
    return null;
  }
  final planned = input.plannedSets * input.plannedReps;
  final weight = roundKg(previous.weightKg);
  for (final session in recent.take(rules.after)) {
    if (roundKg(session.weightKg) != weight || session.totalReps >= planned) {
      return null;
    }
  }
  final next = roundToStep(weight * (1 - rules.percent / 100), input.stepKg);
  return next < weight ? next : null;
}

/// What RPE progression changes.
enum RpeAdjust {
  weight('weight', 'Weight'),
  volume('volume', 'Reps');

  const RpeAdjust(this.storageKey, this.label);

  final String storageKey;
  final String label;

  static RpeAdjust fromStorage(String? value) {
    return RpeAdjust.values.firstWhere(
      (adjust) => adjust.storageKey == value,
      orElse: () => RpeAdjust.weight,
    );
  }
}

/// The user's rules for [RpeProgression].
class RpeSettings {
  const RpeSettings({
    this.target = 8,
    this.adjust = RpeAdjust.weight,
    this.kgPerPoint = 2.5,
    this.repsPerPoint = 1,
  });

  /// RPE the user wants the sets to feel like.
  final double target;
  final RpeAdjust adjust;

  /// Kilograms added for each RPE point under [target], and taken off for
  /// each point over it.
  final double kgPerPoint;

  /// Reps added or taken off for each RPE point, when [adjust] is volume.
  final int repsPerPoint;
}

bool isValidRpe(double? rpe) =>
    rpe != null && !rpe.isNaN && rpe >= 1 && rpe <= 10;

/// Rounds to the nearest 2.5 kg, the smallest pair of plates.
double roundToPlates(double kilograms) => roundToStep(kilograms, 2.5);

/// What linear volume adds each time.
enum VolumeTarget {
  reps('reps', 'Reps'),
  sets('sets', 'Sets');

  const VolumeTarget(this.storageKey, this.label);

  final String storageKey;
  final String label;

  static VolumeTarget fromStorage(String? value) {
    return VolumeTarget.values.firstWhere(
      (target) => target.storageKey == value,
      orElse: () => VolumeTarget.reps,
    );
  }
}

/// Settings of [LinearVolumeProgression]. A routine sets them and an
/// exercise may override [step].
class VolumeSettings {
  const VolumeSettings({
    this.target = VolumeTarget.reps,
    this.step = 1,
    this.maxReps,
  });

  final VolumeTarget target;

  /// Reps or sets added after a successful session.
  final int step;

  /// Top of the rep range. Going past it adds the weight increment and
  /// drops the reps back to the planned ones. Null means no top.
  final int? maxReps;
}

/// How linear weight routines move bodyweight lifts: one more rep per
/// session up to [maxReps], then the weight increment as ballast. Timed
/// lifts add 5 seconds and have no top.
VolumeSettings bodyweightVolume(Exercise exercise, int? maxReps) {
  return exercise.timed
      ? const VolumeSettings(step: 5)
      : VolumeSettings(maxReps: maxReps);
}

/// The values a strategy suggests for the next session of one lift.
class Prescription {
  const Prescription({
    required this.weightKg,
    required this.sets,
    required this.reps,
    this.deloadFromKg,
    this.setPlan,
  });

  final double? weightKg;
  final int sets;
  final int reps;

  /// Every work set with its own weight and reps, when the strategy plans
  /// them one by one (5/3/1). Null keeps the workout's planned sets.
  final List<PlannedSet>? setPlan;

  /// The stalled weight when this is a deload, so the app can say so.
  final double? deloadFromKg;
}

/// One way of planning the next session from the previous one.
///
/// Each [ProgressionMode] has one strategy. New modes add a strategy and an
/// entry in [progressionStrategy], and nothing else has to change.
abstract class ProgressionStrategy {
  const ProgressionStrategy();

  Prescription next(ProgressionInput input);
}

/// Keeps the last logged weight. Sets and reps stay as the routine says.
class ManualProgression extends ProgressionStrategy {
  const ManualProgression();

  @override
  Prescription next(ProgressionInput input) {
    final previous = input.previous;
    final start = input.startWeightKg;
    return Prescription(
      weightKg: previous != null
          ? roundKg(previous.weightKg)
          : (start == null ? null : roundKg(start)),
      sets: input.plannedSets,
      reps: input.plannedReps,
    );
  }
}

/// Adds the increment when the previous session had more than 24 reps.
/// See [prescribe]. After a stall it deloads, see [deloadWeight].
class LinearWeightProgression extends ProgressionStrategy {
  const LinearWeightProgression();

  @override
  Prescription next(ProgressionInput input) {
    final deload = deloadWeight(input);
    if (deload != null) {
      return Prescription(
        weightKg: deload,
        sets: input.plannedSets,
        reps: input.plannedReps,
        deloadFromKg: roundKg(input.previous!.weightKg),
      );
    }
    return Prescription(
      weightKg: prescribe(
        previousWeightKg: input.previous?.weightKg,
        previousReps: input.previous?.totalReps,
        startWeightKg: input.startWeightKg,
        increment: input.increment,
      ),
      sets: input.plannedSets,
      reps: input.plannedReps,
    );
  }
}

/// Adds reps or sets while the weight stays.
///
/// Reps: the next target is the weakest set of the previous session plus
/// the step, never below the planned reps. A missed set therefore repeats
/// what was achieved. With a rep range, passing its top adds the weight
/// increment and starts again from the planned reps (double progression).
///
/// Sets: when every set of the previous session reached the planned reps,
/// one more step of sets is added. Otherwise the set count stays.
class LinearVolumeProgression extends ProgressionStrategy {
  const LinearVolumeProgression();

  @override
  Prescription next(ProgressionInput input) {
    final previous = input.previous;
    final start = input.startWeightKg;
    if (previous == null || previous.reps.isEmpty) {
      return Prescription(
        weightKg: previous != null
            ? roundKg(previous.weightKg)
            : (start == null ? null : roundKg(start)),
        sets: input.plannedSets,
        reps: input.plannedReps,
      );
    }
    final settings = input.volume;
    final step = settings.step < 0 ? 0 : settings.step;
    final weakest = previous.reps.reduce((a, b) => a < b ? a : b);
    switch (settings.target) {
      case VolumeTarget.reps:
        var reps = weakest + step;
        if (reps < input.plannedReps) {
          reps = input.plannedReps;
        }
        final top = settings.maxReps;
        if (top != null && top >= input.plannedReps && reps > top) {
          return Prescription(
            weightKg: _addIncrement(previous.weightKg, input.increment),
            sets: input.plannedSets,
            reps: input.plannedReps,
          );
        }
        return Prescription(
          weightKg: roundKg(previous.weightKg),
          sets: input.plannedSets,
          reps: reps,
        );
      case VolumeTarget.sets:
        final done = previous.sets < input.plannedSets
            ? input.plannedSets
            : previous.sets;
        final success = weakest >= input.plannedReps;
        return Prescription(
          weightKg: roundKg(previous.weightKg),
          sets: success ? done + step : done,
          reps: input.plannedReps,
        );
    }
  }
}

double _addIncrement(double weightKg, WeightIncrement increment) {
  return roundKg(switch (increment.unit) {
    IncrementUnit.kilograms => weightKg + increment.amount,
    IncrementUnit.percent => weightKg * (1 + increment.amount / 100),
  });
}

/// Suggests the next session from the RPE of the previous one.
///
/// The average RPE of the logged sets is compared with the target. Each point
/// under it adds [RpeSettings.kgPerPoint] (or reps), each point over it
/// takes them off. Weights are rounded to the exercise step. With no RPE
/// logged, the previous values repeat.
class RpeProgression extends ProgressionStrategy {
  const RpeProgression();

  @override
  Prescription next(ProgressionInput input) {
    final previous = input.previous;
    final start = input.startWeightKg;
    if (previous == null) {
      return Prescription(
        weightKg: start == null ? null : roundKg(start),
        sets: input.plannedSets,
        reps: input.plannedReps,
      );
    }
    final average = previous.averageRpe;
    final rules = input.rpe;
    final gap = average == null ? 0.0 : rules.target - average;
    switch (rules.adjust) {
      case RpeAdjust.weight:
        final next = previous.weightKg + gap * rules.kgPerPoint;
        return Prescription(
          weightKg: average == null
              ? roundKg(previous.weightKg)
              : roundToStep(next < 0 ? 0 : next, input.stepKg),
          sets: input.plannedSets,
          reps: input.plannedReps,
        );
      case RpeAdjust.volume:
        final base = previous.reps.isEmpty
            ? input.plannedReps
            : previous.reps.reduce((a, b) => a < b ? a : b);
        final reps = base + (gap * rules.repsPerPoint).round();
        return Prescription(
          weightKg: roundKg(previous.weightKg),
          sets: input.plannedSets,
          reps: reps < 1 ? 1 : reps,
        );
    }
  }
}

ProgressionStrategy progressionStrategy(ProgressionMode mode) {
  return switch (mode) {
    ProgressionMode.none => const ManualProgression(),
    ProgressionMode.linearWeight => const LinearWeightProgression(),
    ProgressionMode.linearVolume => const LinearVolumeProgression(),
    ProgressionMode.rpe => const RpeProgression(),
    ProgressionMode.wave => const WaveProgression(),
  };
}

/// One week of a 5/3/1 cycle: the share of the training max and the reps
/// of each set. The last set of the first three weeks is "as many reps as
/// you can"; the reps given are the minimum.
const waveWeeks = <List<({double percent, int reps})>>[
  [(percent: 65, reps: 5), (percent: 75, reps: 5), (percent: 85, reps: 5)],
  [(percent: 70, reps: 3), (percent: 80, reps: 3), (percent: 90, reps: 3)],
  [(percent: 75, reps: 5), (percent: 85, reps: 3), (percent: 95, reps: 1)],
  // Deload.
  [(percent: 40, reps: 5), (percent: 50, reps: 5), (percent: 60, reps: 5)],
];

/// The training max is 90 % of the one-rep max.
double trainingMaxOf(double oneRepMaxKg) => roundToStep(oneRepMaxKg * 0.9, 2.5);

/// 5/3/1. The start weight of the lift is its training max. Each logged
/// session moves one week through the 4-week cycle (5s, 3s, 5/3/1, deload);
/// each finished cycle adds the lift's increment to the max (2.5 kg for
/// upper body, 5 kg for legs in the template). Weights round to the step.
class WaveProgression extends ProgressionStrategy {
  const WaveProgression();

  @override
  Prescription next(ProgressionInput input) {
    final max = input.startWeightKg;
    if (max == null) {
      return Prescription(
        weightKg: input.previous?.weightKg,
        sets: input.plannedSets,
        reps: input.plannedReps,
      );
    }
    final done = input.sessionsBefore < 0 ? 0 : input.sessionsBefore;
    final cycle = done ~/ waveWeeks.length;
    final week = waveWeeks[done % waveWeeks.length];
    final step = input.increment.unit == IncrementUnit.kilograms
        ? input.increment.amount
        : 2.5;
    final trainingMax = max + cycle * step;
    final sets = [
      for (final set in week)
        PlannedSet(
          reps: set.reps,
          weightKg: roundToStep(trainingMax * set.percent / 100, 2.5),
        ),
    ];
    return Prescription(
      weightKg: sets.last.weightKg,
      sets: sets.length,
      reps: sets.last.reps,
      setPlan: sets,
    );
  }
}
