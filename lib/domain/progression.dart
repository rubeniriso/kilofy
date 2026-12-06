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

double? tryParseKg(String text) {
  final value = double.tryParse(text.trim());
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
/// finished 5×5 is 25 reps, so the increase requires every rep. There is no
/// deload. With no previous session, the starting weight is used.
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

/// True when a set the user entered differs from what progression suggested.
///
/// Suggestions are only a proposal. The user may log any weight or reps,
/// and the next session progresses from what was logged.
bool isOverride({
  required double kg,
  required int reps,
  required double suggestedKg,
  required int suggestedReps,
}) {
  return roundKg(kg) != roundKg(suggestedKg) || reps != suggestedReps;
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
  linearVolume('linear_volume', 'Linear volume');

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
  const PreviousPerformance({required this.weightKg, required this.reps});

  final double weightKg;

  /// Reps of each logged set, in order.
  final List<int> reps;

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
  });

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
}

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

/// The values a strategy suggests for the next session of one lift.
class Prescription {
  const Prescription({
    required this.weightKg,
    required this.sets,
    required this.reps,
  });

  final double? weightKg;
  final int sets;
  final int reps;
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
/// See [prescribe].
class LinearWeightProgression extends ProgressionStrategy {
  const LinearWeightProgression();

  @override
  Prescription next(ProgressionInput input) {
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

ProgressionStrategy progressionStrategy(ProgressionMode mode) {
  return switch (mode) {
    ProgressionMode.none => const ManualProgression(),
    ProgressionMode.linearWeight => const LinearWeightProgression(),
    ProgressionMode.linearVolume => const LinearVolumeProgression(),
  };
}
