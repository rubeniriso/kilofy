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

/// How a routine moves its lifts forward from one session to the next.
///
/// It is separate from [RoutineKind], which only decides the calendar.
enum ProgressionMode {
  /// Repeats the last logged values. The user changes them by hand.
  none('none', 'Manual'),

  /// Adds weight after a finished session. This is the original behaviour.
  linearWeight('linear_weight', 'Linear weight');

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
  });

  /// Sets and reps written in the routine.
  final int plannedSets;
  final int plannedReps;

  /// Weight to use when the lift has never been logged.
  final double? startWeightKg;

  /// Null when the lift has never been logged in this routine.
  final PreviousPerformance? previous;
  final WeightIncrement increment;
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

ProgressionStrategy progressionStrategy(ProgressionMode mode) {
  return switch (mode) {
    ProgressionMode.none => const ManualProgression(),
    ProgressionMode.linearWeight => const LinearWeightProgression(),
  };
}
