import 'package:gym_app/domain/progression.dart';
import 'package:gym_app/domain/records.dart';
import 'package:gym_app/l10n/app_strings.dart';

/// Copy for plates, notes, "last time" and the exercise history.
extension TrainStrings on AppStrings {
  String barWeight(double kg) =>
      es ? 'barra ${formatKg(kg)} kg' : '${formatKg(kg)} kg bar';

  String closestLoad(double kg) => es
      ? 'No se puede exacto: lo más cercano es ${formatKg(kg)} kg'
      : "Can't load it exactly: closest is ${formatKg(kg)} kg";

  String lastTimeOn(DateTime day) =>
      es ? 'Última vez · ${chartDay(day)}' : 'Last time · ${chartDay(day)}';

  /// "97.5 kg × 5, 5, 4", or "100 kg × 5, 97.5 kg × 4" when weights change.
  String setsLine(List<LiftSet> sets) {
    if (sets.isEmpty) {
      return '';
    }
    final same = sets.every((set) => set.weightKg == sets.first.weightKg);
    if (same) {
      return '${formatKg(sets.first.weightKg)} kg × '
          '${sets.map((set) => set.reps).join(', ')}';
    }
    return sets
        .map((set) => '${formatKg(set.weightKg)} kg × ${set.reps}')
        .join(', ');
  }

  String warmupLine(List<LiftSet> sets) {
    final line = sets
        .map((set) => '${formatKg(set.weightKg)} × ${set.reps}')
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
}
