import 'package:gym_app/domain/records.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/l10n/stats_strings.dart';

/// Copy for the summary on Home.
extension HomeStrings on AppStrings {
  /// "98,9 %" or "98.9%".
  String percent(double value) {
    final rounded = (value * 10).round() / 10;
    final text = rounded == rounded.roundToDouble()
        ? rounded.toStringAsFixed(0)
        : rounded.toStringAsFixed(1);
    return es ? '${text.replaceAll('.', ',')} %' : '$text%';
  }

  /// "+4 %" or "−6 %".
  String signedPercent(double value) {
    final sign = value < 0 ? '−' : '+';
    return '$sign${percent(value.abs())}';
  }

  String lastSession() => es ? 'Última sesión' : 'Last session';

  /// "Anterior · 8×50 · 8×50 · 7×50".
  String previousSets(List<LiftSet> sets) {
    final parts = [
      for (final set in sets) '${set.reps}×${weight(set.weightKg)}',
    ];
    return '${es ? 'Anterior' : 'Last time'} · ${parts.join(' · ')}';
  }

  String goingUp(int count) => es
      ? '$count ${count == 1 ? 'sube' : 'suben'} de peso'
      : '$count going up';

  String aboutMinutes(int minutes) => '≈ $minutes min';

  String plannedVolume(double? percent) => percent == null
      ? (es ? 'sin carga prevista' : 'no load planned')
      : es
      ? '${this.percent(percent)} previsto'
      : '${this.percent(percent)} of plan';

  String sessionDetail() => es ? 'Ver detalle de la sesión' : 'Session details';

  String repsTile() => 'Reps';
  String volumeTile() => es ? 'Volumen' : 'Volume';
  String onTargetTile() => es ? 'En objetivo' : 'On target';
  String setsWord() => es ? 'series' : 'sets';

  // Session in progress.
  String inProgress(Duration elapsed) => es
      ? 'En curso · ${minutes(elapsed)}'
      : 'In progress · ${minutes(elapsed)}';
  String nowUp() => es ? 'Ahora toca' : 'Up now';
  String setsDoneOf(int done, int total) =>
      es ? '$done de $total series' : '$done of $total sets';
  String restLeft(String clock) => es ? 'Descanso $clock' : 'Rest $clock';
  String resume() => es ? 'Reanudar' : 'Resume';
  String soFar() => es ? 'Hasta ahora' : 'So far';
  String allSetsDone() => es ? 'Todas las series hechas' : 'All sets done';

  // Logged.
  String targetVsActual() => es ? 'Objetivo vs. real' : 'Target vs. actual';
  String setHeader() => es ? 'Serie' : 'Set';
  String targetHeader() => es ? 'Objetivo' : 'Target';
  String actualHeader() => es ? 'Real' : 'Actual';
  String diffHeader() => es ? 'Dif.' : 'Diff.';
  String exact() => es ? 'Exacto' : 'Exact';
  String notDone() => es ? 'Sin hacer' : 'Not done';
  String repsDiff(int reps) => es ? '$reps rep' : '$reps rep';
  String onTargetOf(int done, int total) =>
      es ? '$done/$total en objetivo' : '$done/$total on target';
  String suggested(double kg) => es
      ? 'Progresión sugerida · ${weightWithUnit(kg)}'
      : 'Suggested · ${weightWithUnit(kg)}';
  String keepWeight() => es ? 'Se mantiene el peso' : 'The weight stays';
  String autoProgression() =>
      es ? 'La rutina ajusta el peso sola' : 'The routine sets the next weight';
  String apply() => es ? 'Aplicar' : 'Apply';
  String applied() => es ? 'Aplicado' : 'Applied';
  String appliedNext(String exercise) => es
      ? '$exercise sube en la próxima sesión'
      : '$exercise goes up next session';
  String applyNote() => es
      ? 'Aplicar cambia solo la próxima sesión de este entreno. '
            'La rutina no cambia.'
      : 'Apply changes only the next session of this workout. '
            'The routine stays as it is.';
  String vsLast(double change) => es
      ? '${signedPercent(change)} vs. anterior'
      : '${signedPercent(change)} vs. last';

  // Rest day.
  String thisWeek() => es ? 'Esta semana' : 'This week';
  String sessionsTile() => es ? 'Sesiones' : 'Sessions';
  String repsDoneTile() => es ? 'Reps hechas' : 'Reps done';
  String nextWorkout() => es ? 'Próximo entreno' : 'Next workout';
}
