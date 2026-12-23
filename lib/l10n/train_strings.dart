import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/duration_estimate.dart';
import 'package:gym_app/domain/records.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/l10n/stats_strings.dart';

/// Copy for plates, notes, "last time" and the exercise history.
extension TrainStrings on AppStrings {
  String barWeight(double kg) =>
      es ? 'barra ${weightWithUnit(kg)}' : '${weightWithUnit(kg)} bar';

  /// "6 intervals".
  String intervalCount(int count) =>
      es ? '$count intervalos' : '$count intervals';

  /// "105 kg × 6, 6, 5", or the weight of each set when they differ.
  String doneSetsLine(Exercise exercise, List<({double kg, int reps})> sets) {
    final same = sets.every((set) => set.kg == sets.first.kg);
    final unit = exercise.timed ? ' s' : '';
    final reps = '${sets.map((set) => set.reps).join(', ')}$unit';
    final kg = sets.first.kg;
    if (same && (exercise.timed || exercise.isBodyweight) && kg == 0) {
      return reps;
    }
    final label = exercise.isBodyweight ? load(kg) : weightWithUnit(kg);
    if (same) {
      return '$label × $reps';
    }
    return sets
        .map((set) => '${weight(set.kg)} × ${set.reps}$unit')
        .join(' · ');
  }

  /// "25 + 15 per side".
  String perSide(String plates) => es ? '$plates por lado' : '$plates per side';

  /// "−10 s", on the buttons that change the rest.
  String restStep(int seconds) =>
      '${seconds < 0 ? '−' : '+'}${seconds.abs()} s';

  /// "Rest −30 s".
  String restChange(int seconds) => '${text('Rest')} ${restStep(seconds)}';

  /// "target 5–6", beside the reps done.
  String targetReps(String reps) => es ? 'objetivo $reps' : 'target $reps';

  String closestLoad(double kg) => es
      ? 'No se puede exacto: lo más cercano es ${weightWithUnit(kg)}'
      : "Can't load it exactly: closest is ${weightWithUnit(kg)}";

  String lastTimeOn(DateTime day) =>
      es ? 'Última vez · ${chartDay(day)}' : 'Last time · ${chartDay(day)}';

  /// "97.5 kg × 5, 5, 4", or "100 kg × 5, 97.5 kg × 4" when weights change.
  String setsLine(List<LiftSet> sets) {
    if (sets.isEmpty) {
      return '';
    }
    final same = sets.every((set) => set.weightKg == sets.first.weightKg);
    if (same) {
      return '${weightWithUnit(sets.first.weightKg)} × '
          '${sets.map((set) => set.reps).join(', ')}';
    }
    return sets
        .map((set) => '${weightWithUnit(set.weightKg)} × ${set.reps}')
        .join(', ');
  }

  String warmupLine(List<LiftSet> sets) {
    final line = sets
        .map((set) => '${weight(set.weightKg)} × ${set.reps}')
        .join(', ');
    return es ? 'Calentamiento: $line' : 'Warm-up: $line';
  }

  String onlyReps(int reps) => es ? 'Solo $reps reps' : 'Only $reps reps';

  String sinceStart(DateTime day) => es
      ? 'Desde ${chartDay(day).split(' ').last}.'
      : 'Since ${chartDay(day).split(' ').last}';

  String historyHeading(DateTime day, DateTime today, String workout) {
    final when = day == today ? (es ? 'Hoy' : 'Today') : chartDay(day);
    return '$when · $workout';
  }

  String otherRoutine(String name) =>
      es ? '$name (otra rutina)' : '$name (other routine)';

  /// "Done ~19:02 · 25 min left".
  String expectedEnd(DateTime end, Duration left) => es
      ? 'Acabas ~${clockTime(end)} · quedan ${minutes(_atLeastMinute(left))}'
      : 'Done ~${clockTime(end)} · ${minutes(_atLeastMinute(left))} left';

  /// "Usually takes ~55 min".
  String usuallyTakes(Duration duration) => es
      ? 'Suele durar ~${minutes(_atLeastMinute(duration))}'
      : 'Usually takes ~${minutes(_atLeastMinute(duration))}';

  Duration _atLeastMinute(Duration value) =>
      value < const Duration(minutes: 1) ? const Duration(minutes: 1) : value;

  String get gymCrowdQuestion =>
      es ? '¿Cómo de lleno estaba el gimnasio?' : 'How full was the gym?';

  String gymCrowd(GymCrowd crowd) => switch (crowd) {
    GymCrowd.empty => es ? 'Vacío' : 'Empty',
    GymCrowd.quiet => es ? 'Poca gente' : 'Quiet',
    GymCrowd.normal => es ? 'Normal' : 'Normal',
    GymCrowd.busy => es ? 'Lleno' : 'Busy',
    GymCrowd.packed => es ? 'A tope' : 'Packed',
  };

  String gymCrowdLine(GymCrowd crowd) => es
      ? 'Gimnasio: ${gymCrowd(crowd).toLowerCase()}'
      : 'Gym: ${gymCrowd(crowd).toLowerCase()}';
}
