import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/records.dart';
import 'package:gym_app/domain/session_score.dart';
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

  // Title and week.
  String todayIs(String workout) => es ? 'Hoy toca $workout' : workout;
  String workoutRunning(String workout) =>
      es ? '$workout en curso' : '$workout in progress';
  String workoutDone(String workout) =>
      es ? '$workout, hecho' : '$workout, done';
  String restToday() => es ? 'Hoy descansas' : 'Rest day';

  /// "1 of 4 workouts this week".
  String weekDone(int done, int planned) => es
      ? '$done de $planned entrenos esta semana'
      : '$done of $planned workouts this week';

  /// For a dynamic routine, with no planned total.
  String weekDoneOpen(int done) => es
      ? '$done ${done == 1 ? 'entreno' : 'entrenos'} esta semana'
      : '$done ${done == 1 ? 'workout' : 'workouts'} this week';

  /// "4 × 5–6". Sets that differ from each other only count.
  String setsByReps(PrescribedExercise exercise) {
    final work = [
      for (final set in exercise.plannedSets)
        if (!set.warmup && !set.drop) set,
    ];
    final even = work.every(
      (set) => set.reps == work.first.reps && set.repsMax == work.first.repsMax,
    );
    if (!even) {
      return setCount(work.length);
    }
    final reps = work.isEmpty ? exercise.reps : work.first.reps;
    final max = work.isEmpty ? exercise.repsMax : work.first.repsMax;
    final unit = exercise.exercise.timed ? ' s' : '';
    return '${exercise.sets} × ${repsLabel(reps, max)}$unit';
  }

  /// "72.5 kg", or how a bodyweight lift is loaded.
  String loadText(PrescribedExercise exercise) {
    final kg = exercise.weightKg;
    if (exercise.exercise.isBodyweight) {
      final added = load(kg ?? 0);
      return added.isEmpty ? (es ? 'Corporal' : 'Bodyweight') : added;
    }
    return kg == null ? '—' : weightWithUnit(kg);
  }

  /// "5 exercises · 16 sets · ≈ 50 min".
  String workoutSize(List<PrescribedExercise> exercises) {
    final sets = exercises
        .where((e) => e.exercise.kind == ExerciseKind.strength)
        .fold<int>(0, (total, e) => total + e.sets);
    final minutes = estimateMinutes(exercises);
    return [
      exerciseCount(exercises.length),
      if (sets > 0) setCount(sets),
      if (minutes > 0) aboutMinutes(minutes),
    ].join(' · ');
  }

  String moreExercises(int count) => es ? 'Ver $count más' : 'Show $count more';

  /// "Tomorrow · Thu 24" or "Next · Thu 24".
  String nextOn(DateTime date, DateTime today) {
    final tomorrow = addCalendarDays(dateOnly(today), 1) == dateOnly(date);
    final when = tomorrow
        ? (es ? 'Mañana' : 'Tomorrow')
        : (es ? 'Próximo' : 'Next');
    return '$when · ${shortDay(date)}';
  }

  String logByHand() => es ? 'Registrar a mano' : 'Log session';
  String seeSummary() => es ? 'Ver resumen' : 'See summary';

  // Workouts that passed without a session.
  String notLogged(List<MissedWorkout> missed, DateTime today) {
    if (missed.length > 1) {
      return es
          ? 'Hay ${missed.length} entrenos sin registrar'
          : '${missed.length} workouts not logged';
    }
    final first = missed.first;
    final name = first.workoutName == null
        ? text('Workout')
        : workoutName(first.workoutName!);
    final yesterday =
        addCalendarDays(dateOnly(first.date), 1) == dateOnly(today);
    final when = yesterday ? (es ? 'Ayer' : 'Yesterday') : shortDay(first.date);
    return es ? '$name sin registrar · $when' : '$name not logged · $when';
  }

  String missedHint() => es
      ? 'Hazlo hoy y el plan se corre, o sáltalo y sigue igual.'
      : 'Do it today and the plan shifts, or skip it and nothing moves.';
  String doItToday() => es ? 'Hacerlo hoy' : 'Do it today';
  String skipIt(int count) => es
      ? (count == 1 ? 'Saltarlo' : 'Saltarlos')
      : (count == 1 ? 'Skip it' : 'Skip them');
  String moreOptions() => es ? 'Más opciones' : 'More options';
  String fewerOptions() => es ? 'Menos opciones' : 'Fewer options';
}
