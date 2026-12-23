import 'package:flutter/material.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/progression.dart';
import 'package:gym_app/domain/routine_kind.dart';
import 'package:gym_app/domain/sprint.dart';
import 'package:gym_app/domain/units.dart';

/// English and Spanish copy for the app. English strings stay the source
/// text so the existing screens can keep their wording.
class AppStrings {
  const AppStrings(this.locale, {this.unit = WeightUnit.kg});

  final Locale locale;

  /// kg or lb. Weights are stored in kg and shown in this unit.
  final WeightUnit unit;

  /// A weight in the user's unit, without the unit: "72.5" ("72,5" in
  /// Spanish), "160".
  String weight(double kg) => _decimalMark(formatWeight(kg, unit));

  /// A figure with up to two decimals: "8.5", or "8,5" in Spanish.
  String number(double value) => _decimalMark(formatKg(value));

  String _decimalMark(String figure) =>
      es ? figure.replaceFirst('.', ',') : figure;

  /// A weight with its unit: "72.5 kg", "160 lb".
  String weightWithUnit(double kg) => '${weight(kg)} ${unit.label}';

  /// A weight rounded to whole units: "112 kg", "247 lb".
  String weightWhole(double kg) =>
      '${kgToUnit(kg, unit).round()} ${unit.label}';

  /// "2.5 kg", "5 lb" or "2.5%".
  String increment(WeightIncrement increment) =>
      increment.unit == IncrementUnit.kilograms
      ? weightWithUnit(increment.amount)
      : '${number(increment.amount)}%';

  String deloadTitle(String exercise) =>
      es ? 'Descarga en $exercise' : 'Deload on $exercise';

  String deloadBody(double fromKg, double toKg) => es
      ? 'Llevas varias sesiones sin completar ${weightWithUnit(fromKg)}. '
            'La próxima baja a ${weightWithUnit(toKg)} y vuelve a subir desde ahí.'
      : "You've missed ${weightWithUnit(fromKg)} several sessions in a row. "
            'Next time drops to ${weightWithUnit(toKg)} and climbs back up.';

  String deloadKeep(double kg) =>
      es ? 'Mantener ${weight(kg)}' : 'Keep ${weight(kg)}';

  /// "deload (was 72.5)".
  String deloadFrom(double kg) =>
      es ? 'descarga (antes ${weight(kg)})' : 'deload (was ${weight(kg)})';

  /// "Weight (kg)" or "Peso (lb)".
  String get weightFieldLabel =>
      es ? 'Peso (${unit.label})' : 'Weight (${unit.label})';

  /// "Ballast (kg)" or "Asistencia (lb)".
  String loadFieldLabel(String english) => '${text(english)} (${unit.label})';

  /// How a bodyweight lift is loaded: "+10 kg", "−20 kg", or "" for
  /// bodyweight only.
  String load(double kg) =>
      kg == 0 ? '' : '${kg > 0 ? '+' : '−'}${weightWithUnit(kg.abs())}';

  /// "3 × 8 · +10 kg", "3 × 45 s" or "5 × 5 · 100 kg" for [exercise].
  String volumeLine(Exercise exercise, int sets, String reps, double? kg) {
    final volume = exercise.timed ? '$sets × $reps s' : '$sets × $reps';
    if (kg == null) {
      return volume;
    }
    if (exercise.isBodyweight) {
      final added = load(kg);
      return added.isEmpty ? volume : '$volume · $added';
    }
    return '$volume · ${weightWithUnit(kg)}';
  }

  String holdStart(int seconds) =>
      es ? 'Empezar · $seconds s' : 'Start · $seconds s';

  String holdLeft(int seconds) =>
      es ? 'Quedan $seconds s · Parar' : '$seconds s left · Stop';

  /// "−1.2 kg in 30 days".
  String bodyWeightChange(double kg) {
    final sign = kg > 0 ? '+' : (kg < 0 ? '−' : '±');
    final amount = '$sign${weightWithUnit(kg.abs())}';
    return es ? '$amount en 30 días' : '$amount in 30 days';
  }

  String supersetRound(String letter, int round, int rounds) => es
      ? 'Superserie $letter · ronda $round de $rounds'
      : 'Superset $letter · round $round of $rounds';

  String doneGoTo(String tag) => es ? 'Hecha · ir a $tag' : 'Done · go to $tag';

  /// "Superset A · 3 rounds" or "Circuit B · 3 rounds".
  String groupTitle(String letter, int members, int rounds) {
    final kind = members > 2
        ? (es ? 'Circuito' : 'Circuit')
        : (es ? 'Superserie' : 'Superset');
    final count = es
        ? '$rounds ${rounds == 1 ? 'ronda' : 'rondas'}'
        : '$rounds ${rounds == 1 ? 'round' : 'rounds'}';
    return '$kind $letter · $count';
  }

  /// "kg" or "lb".
  String get weightLabel => unit.label;

  /// A weight typed in the user's unit, in kilograms.
  double? parseWeightText(String text) => parseWeight(text, unit);

  bool get es => locale.languageCode.toLowerCase() == 'es';

  String text(String english) {
    if (!es) {
      return english;
    }
    return _es[english] ?? english;
  }

  String exerciseName(Exercise exercise) {
    if (!es || exercise.custom) {
      return exercise.label;
    }
    return _exerciseEs[exercise.storageKey] ?? exercise.label;
  }

  String exerciseDetail(Exercise exercise) {
    return '${equipment(exercise.equipment)} · ${muscleGroup(exercise.muscleGroup)}';
  }

  String muscleGroup(MuscleGroup group) => text(group.label);

  String equipment(Equipment equipment) => text(equipment.label);

  String routineKind(RoutineKind kind) => text(kind.label);

  String progressionMode(ProgressionMode mode) => text(mode.label);

  String suggestedValue(String value) =>
      es ? 'Sugerido: $value' : 'Suggested: $value';

  /// Short label such as "RPE 8 · ±2.5 kg".
  String rpeSummary(RpeSettings rpe) {
    final per = rpe.adjust == RpeAdjust.weight
        ? weightWithUnit(rpe.kgPerPoint)
        : '${rpe.repsPerPoint} ${es ? 'reps' : 'reps'}';
    return 'RPE ${number(rpe.target)} · ±$per';
  }

  /// Short label such as "+1 reps · max 12".
  String volumeSummary(VolumeSettings volume) {
    final what = volume.target == VolumeTarget.reps
        ? (es ? 'reps' : 'reps')
        : (es ? 'series' : 'sets');
    final top = volume.maxReps;
    final base = '+${volume.step} $what';
    if (top == null || volume.target != VolumeTarget.reps) {
      return base;
    }
    return '$base · ${es ? 'máx.' : 'max'} $top';
  }

  /// Default template names and the generated "Workout" / "Workout 2" labels.
  /// Names the user typed stay as they were saved.
  String workoutName(String name) {
    if (!es) {
      return name;
    }
    if (name == 'Workout') {
      return text('Workout');
    }
    final letter = RegExp(r'^Workout ([A-Z])$').firstMatch(name);
    if (letter != null) {
      return 'Entrenamiento ${letter.group(1)}';
    }
    final number = RegExp(r'^Workout (\d+)$').firstMatch(name);
    if (number != null) {
      return 'Entrenamiento ${number.group(1)}';
    }
    return name;
  }

  String defaultWorkoutName(int existingCount) {
    if (existingCount <= 0) {
      return text('Workout');
    }
    final number = existingCount + 1;
    return es ? 'Entrenamiento $number' : 'Workout $number';
  }

  String weekday(int weekday) {
    if (!es) {
      return weekdayLabel(weekday);
    }
    final name = _weekdaysEs[weekday - 1];
    return name[0].toUpperCase() + name.substring(1);
  }

  List<String> get weekdayInitials =>
      es ? _weekdayInitialsEs : _weekdayInitialsEn;

  String longDate(DateTime value) {
    if (!es) {
      return formatLongDate(value);
    }
    final day = dateOnly(value);
    final weekday = _weekdaysEs[day.weekday - 1];
    final month = _monthsEs[day.month - 1];
    return '$weekday, ${day.day} de $month de ${day.year}';
  }

  String monthYear(DateTime value) {
    final months = es ? _monthsEs : _monthsEn;
    final name = months[value.month - 1];
    return '${name[0].toUpperCase()}${name.substring(1)} ${value.year}';
  }

  String chartDay(DateTime day) {
    final months = es ? _shortMonthsEs : _shortMonthsEn;
    return '${day.day} ${months[day.month - 1]}';
  }

  String startsOn(DateTime value) {
    final date = longDate(value);
    return es ? 'Empieza el $date' : 'Starts $date';
  }

  String weekOneStarts(DateTime value) {
    final date = longDate(value);
    return es ? 'La semana 1 empieza el $date' : 'Week 1 starts $date';
  }

  String setOf(int number, int total) =>
      es ? 'Serie $number de $total' : 'Set $number of $total';

  String intervalLabel(int number) =>
      es ? 'Intervalo $number' : 'Interval $number';

  String nextUp(String name) => es ? 'Siguiente: $name' : 'Next: $name';

  String fewer(String label) =>
      es ? 'Menos ${label.toLowerCase()}' : 'Fewer ${label.toLowerCase()}';

  String more(String label) =>
      es ? 'Más ${label.toLowerCase()}' : 'More ${label.toLowerCase()}';

  String exerciseWithReps(Exercise exercise, int reps) {
    final name = exerciseName(exercise);
    return es ? '$name · $reps repeticiones' : '$name · $reps reps';
  }

  String progressTitle({
    required Exercise exercise,
    required String title,
    int? targetReps,
  }) {
    if (!es) {
      return title;
    }
    final name = exerciseName(exercise);
    if (title == exercise.label) {
      return name;
    }
    const marker = ' · ';
    const suffix = ' reps';
    if (title.startsWith(exercise.label) && title.endsWith(suffix)) {
      final middle = title.substring(exercise.label.length);
      if (middle.startsWith(marker) && middle.endsWith(suffix)) {
        final reps = middle.substring(
          marker.length,
          middle.length - suffix.length,
        );
        return '$name$marker$reps repeticiones';
      }
    }
    if (targetReps != null &&
        title == '${exercise.label}$marker$targetReps$suffix') {
      return exerciseWithReps(exercise, targetReps);
    }
    return title.replaceFirst(exercise.label, name);
  }

  String seriesLabel(String label) => text(label);

  /// Short label for a change to next sessions, such as "+2.5 kg · −1 sets".
  String nextChange(NextChange change) {
    String signed(num value) =>
        '${value > 0 ? '+' : '−'}${number(value.abs().toDouble())}';
    return [
      if (change.deltaKg != 0)
        '${change.deltaKg > 0 ? '+' : '−'}${weightWithUnit(change.deltaKg.abs())}',
      if (change.deltaSets != 0)
        '${signed(change.deltaSets)} ${es ? 'series' : 'sets'}',
      if (change.deltaReps != 0) '${signed(change.deltaReps)} reps',
    ].join(' · ');
  }

  String sessionsLeft(int count) => es
      ? (count == 1 ? 'Próxima sesión' : 'Próximas $count sesiones')
      : (count == 1 ? 'Next session' : 'Next $count sessions');

  String prescription(PrescribedExercise exercise) {
    if (exercise.exercise.kind == ExerciseKind.strength) {
      return _strengthPrescription(exercise);
    }
    if (!es) {
      return describePrescription(exercise);
    }
    switch (exercise.exercise.kind) {
      case ExerciseKind.jogging:
        final duration = exercise.targetDurationSeconds;
        final speed = exercise.targetSpeedKmh;
        if (duration != null && speed != null) {
          return '${formatDuration(duration)} · ${number(speed)} km/h';
        }
        return text('Duration · km/h');
      case ExerciseKind.sprinting:
        final count = exercise.intervals.isEmpty
            ? exercise.sets
            : exercise.intervals.length;
        return count == 1 ? '1 intervalo' : '$count intervalos';
      case ExerciseKind.strength:
        return describePrescription(exercise);
    }
  }

  /// "5 × 5 · 72.5 kg" in the user's unit.
  String _strengthPrescription(PrescribedExercise exercise) => volumeLine(
    exercise.exercise,
    exercise.sets,
    '${exercise.reps}',
    exercise.weightKg,
  );

  String exerciseCount(int count) => es
      ? '$count ${count == 1 ? 'ejercicio' : 'ejercicios'}'
      : '$count ${count == 1 ? 'exercise' : 'exercises'}';

  String setCount(int count) => es
      ? '$count ${count == 1 ? 'serie' : 'series'}'
      : '$count ${count == 1 ? 'set' : 'sets'}';

  String setNumber(int number) => es ? 'Serie $number' : 'Set $number';

  /// "Keep 5 work sets".
  String keepWorkSets(int count) => es
      ? 'Mantener $count ${count == 1 ? 'serie efectiva' : 'series efectivas'}'
      : 'Keep $count work ${count == 1 ? 'set' : 'sets'}';

  /// "Stay with 4 work sets".
  String stayWithWorkSets(int count) => es
      ? 'Quedarme con $count ${count == 1 ? 'serie efectiva' : 'series efectivas'}'
      : 'Stay with $count work ${count == 1 ? 'set' : 'sets'}';

  /// `Set 2 of 5`, or `Warm-up 1` for a warm-up.
  String plannedSetOf({
    required bool warmup,
    required int number,
    required int total,
  }) => warmup ? warmupNumber(number) : setOf(number, total);

  String warmupNumber(int number) =>
      es ? 'Calentamiento $number' : 'Warm-up $number';

  /// One letter for a warm-up badge.
  String get warmupLetter => es ? 'C' : 'W';

  /// "Drop 1".
  String dropNumber(int number) => 'Drop $number';

  /// One letter for a drop badge.
  String get dropLetter => 'D';

  String warmupCount(int count) => es
      ? '$count ${count == 1 ? 'calentamiento' : 'calentamientos'}'
      : '$count ${count == 1 ? 'warm-up' : 'warm-ups'}';

  String repsText(int reps, int? repsMax) {
    final label = repsLabel(reps, repsMax);
    return es ? '$label reps' : '$label reps';
  }

  /// "range 4–6", under the rep ruler.
  String repRange(RepRange range) => es
      ? 'rango ${range.min}–${range.max}'
      : 'range ${range.min}–${range.max}';

  String restAfter(String clock) => es ? 'Descanso $clock' : 'Rest $clock';

  String setsDone(int done, int total) =>
      es ? '$done / $total series' : '$done / $total sets';

  String dayCount(int count) => es
      ? '$count ${count == 1 ? 'día' : 'días'}'
      : '$count ${count == 1 ? 'day' : 'days'}';

  String _nextName(MissedWorkout next) => next.workoutName == null
      ? text('Workout')
      : workoutName(next.workoutName!);

  /// "Next: Workout B · Thu 10".
  /// Switch in the set editor, e.g. "Same weight and reps for the next 3
  /// sets".
  String applyWeightToFollowing(int sets) => es
      ? (sets == 1
            ? 'Mismo peso y repeticiones en la siguiente serie'
            : 'Mismo peso y repeticiones en las $sets series siguientes')
      : (sets == 1
            ? 'Same weight and reps for the next set'
            : 'Same weight and reps for the next $sets sets');

  /// Button that goes back to rest, e.g. "Rest +30 s".
  String extraRest(int seconds) =>
      es ? 'Descansar +$seconds s' : 'Rest +$seconds s';

  String nextWorkoutLine(MissedWorkout next) => es
      ? 'Siguiente: ${_nextName(next)} · ${shortDay(next.date)}'
      : 'Next: ${_nextName(next)} · ${shortDay(next.date)}';

  /// Snack after moving today's workout, e.g. "Moved to Thu 10".
  /// "+2 days" or "−1 day": how far a calendar offset moves the plan.
  String signedDays(int days) {
    final sign = days > 0 ? '+' : '−';
    return '$sign${dayCount(days.abs())}';
  }

  /// "From Mon 14" for where a calendar offset starts.
  String offsetFrom(DateTime day) =>
      es ? 'Desde el ${shortDay(day)}' : 'From ${shortDay(day)}';

  String movedTo(DateTime day) =>
      es ? 'Movido al ${shortDay(day)}' : 'Moved to ${shortDay(day)}';

  /// Button in weekly routines, e.g. "Do Thursday's today".
  String doTodayFrom(DateTime day) => es
      ? 'Hacer hoy el del ${_weekdaysEs[dateOnly(day).weekday - 1]}'
      : "Do ${weekdayLabel(dateOnly(day).weekday)}'s today";

  String pullDayHint(MissedWorkout next) => es
      ? 'Hoy haces ${_nextName(next)} (${shortDay(next.date)}) y ese día queda de descanso. El de hoy se salta.'
      : 'Do ${_nextName(next)} (${shortDay(next.date)}) today and that day '
            "becomes rest. Today's workout is dropped.";

  /// "From Thursday", on a day that got another day's workout.
  String fromDay(DateTime day) => es
      ? 'Del ${_weekdaysEs[dateOnly(day).weekday - 1]} ${dateOnly(day).day}'
      : 'From ${weekdayLabel(dateOnly(day).weekday)} ${dateOnly(day).day}';

  /// "Moved to Wednesday", on a day whose workout went elsewhere.
  String movedToDay(DateTime day) => es
      ? 'Pasó al ${_weekdaysEs[dateOnly(day).weekday - 1]} ${dateOnly(day).day}'
      : 'Moved to ${weekdayLabel(dateOnly(day).weekday)} ${dateOnly(day).day}';

  /// "Skip Workout B" in dynamic routines.
  String skipWorkout(String name) =>
      es ? 'Saltar ${workoutName(name)}' : 'Skip ${workoutName(name)}';

  String pullNextHint(MissedWorkout next) => es
      ? 'Hoy haces ${_nextName(next)} (${shortDay(next.date)}) y el de hoy se salta. El resto de la rutina se adelanta.'
      : 'Do ${_nextName(next)} (${shortDay(next.date)}) today and drop '
            "today's workout. The rest of the plan comes closer.";

  String weekStartsOn(int weekday) => es
      ? 'Empieza el ${_weekdaysEs[weekday - 1]}'
      : 'Starts on ${weekdayLabel(weekday)}';

  String missedCount(int count) => es
      ? (count == 1
            ? 'Te saltaste 1 entrenamiento'
            : 'Te saltaste $count entrenamientos')
      : (count == 1 ? 'You skipped 1 workout' : 'You skipped $count workouts');

  /// "Mon 1" or "lun 1", for short lists of dates.
  String shortDay(DateTime value) {
    final day = dateOnly(value);
    final name = es
        ? _weekdaysEs[day.weekday - 1].substring(0, 3)
        : weekdayLabel(day.weekday).substring(0, 3);
    return '$name ${day.day}';
  }

  /// "Tue, Dec 22" or "mar 22 dic".
  String dayAndMonth(DateTime value) {
    final day = dateOnly(value);
    return es
        ? '${shortDay(day)} ${_monthsEs[day.month - 1].substring(0, 3)}'
        : '${weekdayLabel(day.weekday).substring(0, 3)}, '
              '${_monthsEn[day.month - 1].substring(0, 3)} ${day.day}';
  }

  String weekNumber(int week) => es ? 'Semana $week' : 'Week $week';

  String weekOf(int week, int total) =>
      es ? 'Semana $week de $total' : 'Week $week of $total';

  String sessionsOf(int done, int total) =>
      es ? '$done de $total sesiones' : '$done of $total sessions';

  String lastTime(double kg, int reps) => es
      ? 'La última vez ${weightWithUnit(kg)} · $reps reps'
      : 'Last time ${weightWithUnit(kg)} · $reps reps';

  String workoutOverview(int exercises, int sets) => es
      ? '$exercises ${exercises == 1 ? 'ejercicio' : 'ejercicios'} · $sets ${sets == 1 ? 'serie' : 'series'}'
      : '$exercises ${exercises == 1 ? 'exercise' : 'exercises'} · $sets ${sets == 1 ? 'set' : 'sets'}';

  String restOf(String clock) => es ? 'de $clock' : 'of $clock';

  String justDone(String name, int set, int total) => es
      ? 'Hecha · $name · serie $set de $total'
      : 'Just done · $name · set $set of $total';

  /// "3 days ago", "Today", for the last backup.
  String daysAgo(DateTime then, DateTime now) {
    final days = dateOnly(now).difference(dateOnly(then)).inDays;
    if (days <= 0) {
      return es ? 'Hoy' : 'Today';
    }
    if (days == 1) {
      return es ? 'Ayer' : 'Yesterday';
    }
    return es ? 'Hace $days días' : '$days days ago';
  }

  /// "9 Dec, 20:14".
  String dayAndTime(DateTime value) {
    final clock =
        '${value.hour.toString().padLeft(2, '0')}:'
        '${value.minute.toString().padLeft(2, '0')}';
    return '${chartDay(value)}, $clock';
  }

  /// "4 routines · 212 sessions · 3,480 sets".
  String backupTotals(int routines, int sessions, int sets) {
    String n(int value) {
      final digits = value.toString();
      final out = StringBuffer();
      for (var i = 0; i < digits.length; i++) {
        if (i > 0 && (digits.length - i) % 3 == 0) {
          out.write(es ? '.' : ',');
        }
        out.write(digits[i]);
      }
      return out.toString();
    }

    return es
        ? '${n(routines)} ${routines == 1 ? 'rutina' : 'rutinas'} · ${n(sessions)} ${sessions == 1 ? 'sesión' : 'sesiones'} · ${n(sets)} ${sets == 1 ? 'serie' : 'series'}'
        : '${n(routines)} ${routines == 1 ? 'routine' : 'routines'} · ${n(sessions)} ${sessions == 1 ? 'session' : 'sessions'} · ${n(sets)} ${sets == 1 ? 'set' : 'sets'}';
  }

  String restoreQuestion(String name) =>
      es ? '¿Restaurar $name?' : 'Restore $name?';

  String restoreWarning(int routines, int sessions) {
    final what = es
        ? '$routines ${routines == 1 ? 'rutina' : 'rutinas'} y $sessions ${sessions == 1 ? 'sesión' : 'sesiones'}'
        : '$routines ${routines == 1 ? 'routine' : 'routines'} and $sessions ${sessions == 1 ? 'session' : 'sessions'}';
    return es
        ? 'Sustituye todos tus datos por los de la copia: $what. Antes se guarda una copia de lo actual.'
        : 'Replaces all your data with the backup: $what. A copy of what you have now is saved first.';
  }

  String keepsLast(String folder, int count) => es
      ? '$folder · guarda las $count últimas'
      : '$folder · keeps the last $count';

  /// Title of the rest notification, e.g. "Rest until 16:42".
  String holdUntil(DateTime endsAt) {
    final clock =
        '${endsAt.hour.toString().padLeft(2, '0')}:'
        '${endsAt.minute.toString().padLeft(2, '0')}:'
        '${endsAt.second.toString().padLeft(2, '0')}';
    return es ? 'hasta las $clock' : 'until $clock';
  }

  String deleteEquipmentTitle(String name) =>
      es ? '¿Borrar $name?' : 'Delete $name?';

  /// "Get ready · 3".
  String holdPrep(int seconds) =>
      es ? 'Prepárate · $seconds' : 'Get ready · $seconds';

  String restUntil(DateTime endsAt) {
    final clock =
        '${endsAt.hour.toString().padLeft(2, '0')}:'
        '${endsAt.minute.toString().padLeft(2, '0')}';
    return es ? 'Descanso hasta las $clock' : 'Rest until $clock';
  }

  String upNext(String name, int set, String label) =>
      es ? '$name · serie $set · $label' : '$name · set $set · $label';

  String sprintLine(LoggedInterval interval, int index) {
    final name = index == 0 ? text('Warm-up') : intervalLabel(index + 1);
    return '$name · ${number(interval.speedKmh)} km/h · ${formatSprintDuration(interval)}';
  }

  String jogLine({int? durationSeconds, double? speedKmh}) {
    if (durationSeconds != null && speedKmh != null) {
      return '${formatDuration(durationSeconds)} · ${number(speedKmh)} km/h';
    }
    return text('Duration · km/h');
  }

  String todayMessage(TodayView? today) {
    return switch (today) {
      null || TodayNone() => text('No current routine.'),
      TodayRest() => text('Rest'),
      TodayNoSession() => text('This plan has no session today.'),
      TodayNeedsWorkout() => text('Choose a workout for today.'),
      TodayWorkout() => text('Log session'),
    };
  }

  String planCaption(PlanDay? today) {
    if (today == null) {
      return text('This plan has no session today.');
    }
    if (today.canLog) {
      final name = workoutName(today.workoutName ?? 'Workout');
      return es
          ? 'Hoy toca $name. Toca un día para ver el entrenamiento.'
          : 'Today is $name. Tap a day to see the workout.';
    }
    if (today.isRest) {
      return text('Today is rest. Tap a day to see the workout.');
    }
    if (today.needsWorkout) {
      return text('Choose a workout for today. Tap a day to see the workout.');
    }
    return text('This plan has no session today.');
  }

  String patternDay(int position, {required bool rest, String? workoutName}) {
    if (rest) {
      return '$position  ${text('Rest')}';
    }
    final name = workoutName == null
        ? text('Workout')
        : this.workoutName(workoutName);
    return '$position  $name';
  }

  String errorMessage(Object error, {String? fallback}) {
    if (error is ArgumentError && error.message is String) {
      return text(error.message! as String);
    }
    return text(fallback ?? 'Could not open the database.');
  }
}

class AppStringsScope extends InheritedWidget {
  const AppStringsScope({
    super.key,
    required this.strings,
    required super.child,
  });

  final AppStrings strings;

  static AppStrings of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStringsScope>();
    return scope?.strings ?? const AppStrings(Locale('en'));
  }

  /// The strings without depending on them, for initState.
  static AppStrings read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppStringsScope>();
    return scope?.strings ?? const AppStrings(Locale('en'));
  }

  @override
  bool updateShouldNotify(AppStringsScope oldWidget) =>
      oldWidget.strings.locale.languageCode != strings.locale.languageCode ||
      oldWidget.strings.unit != strings.unit;
}

extension AppStringsContext on BuildContext {
  AppStrings get s => AppStringsScope.of(this);
}

const _weekdaysEs = <String>[
  'lunes',
  'martes',
  'miércoles',
  'jueves',
  'viernes',
  'sábado',
  'domingo',
];

const _monthsEs = <String>[
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

const _monthsEn = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const _shortMonthsEn = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const _shortMonthsEs = <String>[
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

const _weekdayInitialsEn = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

const _weekdayInitialsEs = ['Lu', 'Ma', 'Mi', 'Ju', 'Vi', 'Sá', 'Do'];

const _exerciseEs = <String, String>{
  'pull_up': 'Dominadas',
  'chin_up': 'Chin-ups',
  'inverted_row': 'Remo invertido',
  'dip': 'Fondos',
  'push_up': 'Flexiones',
  'lunge': 'Zancadas',
  'leg_raise': 'Elevación de piernas',
  'plank': 'Plancha',
  'bench_press': 'Press de banca',
  'incline_bench_press': 'Press de banca inclinado',
  'close_grip_bench_press': 'Press de banca agarre cerrado',
  'dumbbell_bench_press': 'Press de banca con mancuernas',
  'incline_dumbbell_press': 'Press inclinado con mancuernas',
  'dumbbell_fly': 'Aperturas con mancuernas',
  'cable_fly': 'Aperturas en polea',
  'cable_crossover': 'Cruces en polea',
  'deadlift': 'Peso muerto',
  'romanian_deadlift': 'Peso muerto rumano',
  'barbell_row': 'Remo con barra',
  'pendlay_row': 'Remo Pendlay',
  'dumbbell_row': 'Remo con mancuerna',
  'dumbbell_shrug': 'Encogimientos con mancuernas',
  'lat_pulldown': 'Jalón al pecho',
  'seated_cable_row': 'Remo en polea',
  'straight_arm_pulldown': 'Jalón de brazos rectos',
  'overhead_press': 'Press militar',
  'dumbbell_shoulder_press': 'Press de hombros con mancuernas',
  'lateral_raise': 'Elevaciones laterales',
  'rear_delt_fly': 'Pájaros',
  'arnold_press': 'Press Arnold',
  'face_pull': 'Tirón a la cara',
  'cable_lateral_raise': 'Elevaciones laterales en polea',
  'barbell_curl': 'Curl con barra',
  'skull_crusher': 'Rompecráneos',
  'dumbbell_curl': 'Curl con mancuernas',
  'hammer_curl': 'Curl martillo',
  'cable_curl': 'Curl en polea',
  'overhead_triceps_extension': 'Extensión de tríceps por encima de la cabeza',
  'triceps_pushdown': 'Jalón de tríceps',
  'overhead_cable_extension': 'Extensión de tríceps en polea',
  'squat': 'Sentadilla',
  'front_squat': 'Sentadilla frontal',
  'hip_thrust': 'Hip thrust',
  'barbell_lunge': 'Zancadas con barra',
  'good_morning': 'Buenos días',
  'goblet_squat': 'Sentadilla goblet',
  'dumbbell_lunge': 'Zancadas con mancuernas',
  'bulgarian_split_squat': 'Sentadilla búlgara',
  'dumbbell_romanian_deadlift': 'Peso muerto rumano con mancuernas',
  'dumbbell_calf_raise': 'Elevación de gemelos con mancuernas',
  'cable_pull_through': 'Pase entre las piernas en polea',
  'cable_kickback': 'Patada de glúteo en polea',
  'dumbbell_russian_twist': 'Giros rusos con mancuerna',
  'weighted_crunch': 'Encogimientos con peso',
  'dumbbell_side_bend': 'Flexión lateral con mancuerna',
  'cable_crunch': 'Encogimientos en polea',
  'cable_woodchop': 'Leñador en polea',
  'jogging': 'Trote',
  'sprinting': 'Sprint',
};

const _es = <String, String>{
  'Added drop': 'Drop añadido',
  'Drop set': 'Dropset',
  'Straight after the set, no rest.':
      'Justo después de la serie, sin descanso.',
  'Add drop': 'Añadir drop',
  '% of the set before': '% de la serie anterior',
  'Work set': 'Serie efectiva',
  'After the last set, like it.': 'Después de la última, igual que ella.',
  'Before the work sets.': 'Antes de las series efectivas.',
  'Save in the routine from now on':
      'Guardar en la rutina de ahora en adelante',
  'Swap': 'Cambiar',
  'At the end': 'Al final',
  'Remove this set?': '¿Quitar esta serie?',
  'Make it a warm-up': 'Convertir en calentamiento',
  'Make it a work set': 'Convertir en serie efectiva',
  'Adds a work set at the end.': 'Añade una serie efectiva al final.',
  'Changes today': 'Cambios de hoy',
  'Nothing to undo yet.': 'Aún no hay nada que deshacer.',
  'Tap a change to undo it and everything after it.':
      'Toca un cambio para deshacerlo junto con todo lo posterior.',
  'Undo last change': 'Deshacer el último cambio',
  'Logged set': 'Serie registrada',
  'Edited set': 'Serie editada',
  'Cleared set': 'Serie desmarcada',
  'Removed set': 'Serie quitada',
  'Moved set': 'Serie movida',
  'Added set': 'Serie añadida',
  'Added warm-up': 'Calentamiento añadido',
  'Added exercise': 'Ejercicio añadido',
  'Swapped exercise': 'Ejercicio cambiado',
  'Marked as warm-up': 'Marcada como calentamiento',
  'Marked as work set': 'Marcada como serie efectiva',
  'Reordered exercises': 'Ejercicios reordenados',
  'Undone.': 'Deshecho.',
  'Shift the plan': 'Desplazar la rutina',
  "Can't train today": 'Hoy no puedo entrenar',
  'The week starts on': 'La semana empieza el',
  'Skip to next workout': 'Adelantar el siguiente entrenamiento',
  'Do the next workout today': 'Hacer hoy el siguiente',
  'Next workout moved to today.': 'El siguiente entrenamiento pasa a hoy.',
  'Postpone': 'Desplazar',
  "Today's workout and the rest of the plan move later. The days in between are rest.": 'El entrenamiento de hoy y el resto de la rutina se mueven más adelante. Los días intermedios son de descanso.',
  'Skip today': 'Saltar hoy',
  'The calendar stays as it is. Weights follow your last logged session.': 'El calendario sigue igual. Los pesos siguen tu última sesión registrada.',
  'You skipped today.': 'Hoy lo has saltado.',
  'Skipped': 'Saltado',
  'Fewer days': 'Menos días',
  'More days': 'Más días',
  'Skip them': 'Saltarlos',
  'Shift moves the rest of the plan forward so today picks up the first missed workout. Skip keeps the calendar as it is. Weights follow your last logged session either way.': 'Desplazar mueve el resto de la rutina hacia delante para que hoy toque el primer entrenamiento saltado. Saltar mantiene el calendario igual. En ambos casos los pesos siguen tu última sesión registrada.',
  'Rest between sets': 'Descanso entre series',
  'Rest between exercises': 'Descanso entre ejercicios',
  'Add set': 'Añadir serie',
  'Add warm-up': 'Añadir calentamiento',
  'Remove set': 'Quitar serie',
  'Rep range': 'Rango de repeticiones',
  'Min reps': 'Reps mínimas',
  'Max reps': 'Reps máximas',
  'Warm-up set': 'Serie de calentamiento',
  'Add a working set.': 'Añade una serie efectiva.',
  'Max reps must be above min reps.':
      'Las reps máximas deben superar a las mínimas.',
  'Show sets': 'Ver series',
  'Hide sets': 'Ocultar series',
  'Home': 'Inicio',
  'Exercises': 'Ejercicios',
  'Routines': 'Rutinas',
  'Open menu': 'Abrir menú',
  'Theme': 'Tema',
  'System': 'Sistema',
  'Light': 'Claro',
  'Dark': 'Oscuro',
  'Language': 'Idioma',
  'Rest alerts': 'Avisos de descanso',
  'Rest timer': 'Temporizador de descanso',
  'Rest ends in {s} s': 'El descanso acaba en {s} s',
  'Heads-up before the end': 'Avisos antes del final',
  'Rest is over': 'Se acabó el descanso',
  'Sound': 'Sonido',
  'Vibration': 'Vibración',
  'English': 'Inglés',
  'Spanish': 'Español',
  'Log session': 'Registrar sesión',
  'Edit log': 'Editar registro',
  'Did you train that day? Tap it to log it.':
      '¿Entrenaste ese día? Tócalo para registrarlo.',
  'Past day. The next sessions follow what you log here, unless they are already logged.': 'Día pasado. Las siguientes sesiones se recalculan con lo que registres aquí, salvo las que ya estén registradas.',
  'Train': 'Entrenar',
  'Autopilot': 'Autopilot',
  'Day': 'Día',
  'Workout': 'Entrenamiento',
  'Progress': 'Progreso',
  'No current routine.': 'No hay una rutina actual.',
  'Rest': 'Descanso',
  'Swap workout': 'Cambiar entreno',
  'Only this day changes.': 'Solo cambia este día.',
  'Logged sets move to the new workout.':
      'Las series registradas pasan al nuevo entreno.',
  'Back to the plan': 'Volver al plan',
  'This day is already logged.': 'Este día ya está registrado.',
  'This day is already logged. Clear its sets to swap it.':
      'Este día ya está registrado. Desmarca sus series para cambiarlo.',
  'This plan has no session today.': 'Este plan no tiene sesión hoy.',
  'Choose a workout for today.': 'Elige un entrenamiento para hoy.',
  'Open routine': 'Abrir rutina',
  'Edit pattern': 'Editar patrón',
  'Edit week': 'Editar semana',
  'Choose a workout.': 'Elige un entrenamiento.',
  'No routines yet.': 'Todavía no hay rutinas.',
  '12-week plan': 'Plan de 12 semanas',
  'Dynamic': 'Dinámica',
  'Custom Pattern': 'Patrón personalizado',
  'Static': 'Estática',
  'Each workout has a fixed day of the week.':
      'Cada entrenamiento tiene un día fijo de la semana.',
  'You choose the workout each day you train.':
      'Eliges el entrenamiento cada día que entrenas.',
  'Delete routine': 'Borrar rutina',
  'Create routine': 'Crear rutina',
  'Create': 'Crear',
  'Empty routine': 'Rutina vacía',
  '12-week template': 'Plantilla de 12 semanas',
  'Import template': 'Importar plantilla',
  'Delete this routine?': '¿Borrar esta rutina?',
  'Cancel': 'Cancelar',
  'Delete': 'Borrar',
  'New routine': 'Nueva rutina',
  'Name': 'Nombre',
  'Type': 'Tipo',
  'Enter a name.': 'Escribe un nombre.',
  'Numbered days repeat on the calendar.':
      'Los días numerados se repiten en el calendario.',
  'Paste a template.': 'Pega una plantilla.',
  'That file is not a template.': 'Ese archivo no es una plantilla.',
  'That text is not a template.': 'Ese texto no es una plantilla.',
  "The file couldn't be opened.": 'No se ha podido abrir el archivo.',
  'Choose .json file': 'Elegir archivo .json',
  'Or paste the text': 'O pega el texto',
  'Template JSON': 'JSON de la plantilla',
  'Import': 'Importar',
  'Share': 'Compartir',
  'Make dynamic': 'Hacer dinámica',
  'Change type': 'Cambiar tipo',
  'Progression': 'Progresión',
  'Manual': 'Manual',
  'Linear weight': 'Lineal de peso',
  'Linear volume': 'Lineal de volumen',
  'Adds reps or sets. Weight goes up at the top of the rep range.':
      'Suma repeticiones o series. El peso sube al llegar al tope del rango.',
  'Volume progression': 'Progresión de volumen',
  'Step': 'Paso',
  'Top of the rep range': 'Tope del rango de repeticiones',
  'Optional': 'Opcional',
  'Enter a step.': 'Indica un paso.',
  'Enter the top of the rep range.':
      'Indica el tope del rango de repeticiones.',
  'Volume step': 'Paso de volumen',
  'Adjusted': 'Ajustado',
  'Advanced': 'Avanzado',
  'Advanced mode': 'Modo avanzado',
  'Adjust next time': 'Ajustar la próxima vez',
  'Changes the next sessions of this workout. The routine stays as it is.':
      'Cambia las próximas sesiones de este workout. La rutina no se toca.',
  'Not now': 'Ahora no',
  'Sessions': 'Sesiones',
  'Next session adjusted.': 'Próxima sesión ajustada.',
  'Next sessions': 'Próximas sesiones',
  'Undo': 'Deshacer',
  'Change workout': 'Cambiar entrenamiento',
  'Edit workout': 'Editar entrenamiento',
  'Remove day': 'Quitar día',
  'Move day': 'Mover día',
  'Day moved': 'Día movido',
  'Day removed': 'Día quitado',
  'Change the weight, sets or reps.':
      'Cambia el peso, las series o las repeticiones.',
  'Enter how many sessions.': 'Indica cuántas sesiones.',
  'RPE per set and RPE progression.': 'RPE por serie y progresión por RPE.',
  'Optional, 1 to 10': 'Opcional, de 1 a 10',
  'Enter an RPE from 1 to 10.': 'Indica un RPE de 1 a 10.',
  'Suggests weight or reps from the RPE you log.':
      'Sugiere peso o repeticiones según el RPE que registres.',
  'RPE progression': 'Progresión por RPE',
  'Target RPE': 'RPE objetivo',
  'Change per RPE point': 'Cambio por punto de RPE',
  'Kilograms per point': 'Kilos por punto',
  'Reps per point': 'Repeticiones por punto',
  'Under the target it goes up, over it goes down. Weights round to the exercise increment.': 'Por debajo del objetivo sube, por encima baja. El peso se redondea al incremento del ejercicio.',
  'Routine': 'Rutina',
  'Keeps the last weight. You change it by hand.':
      'Mantiene el último peso. Lo cambias tú a mano.',
  'Adds the increment after a full session.':
      'Suma el incremento tras una sesión completa.',
  'Charts': 'Gráficas',
  'Calendar': 'Calendario',
  'Summary': 'Resumen',
  'Plan': 'Plan',
  'Workouts': 'Entrenamientos',
  'Make this routine dynamic?': '¿Hacer dinámica esta rutina?',
  'The week will stop deciding the workout. You choose it each day.':
      'La semana dejará de decidir el entrenamiento. Lo eliges cada día.',
  'Template copied.': 'Plantilla copiada.',
  'Export': 'Exportar',
  'Routine only': 'Solo rutina',
  'The plan, without your logged workouts.':
      'El plan, sin tus entrenamientos registrados.',
  'Routine and logs': 'Rutina y registros',
  'The plan plus every logged workout, skip and adjustment.':
      'El plan y todos los entrenamientos registrados, saltos y ajustes.',
  'Routine and logs copied.': 'Rutina y registros copiados.',
  'Add a workout, then choose it for today.':
      'Añade un entrenamiento y elígelo para hoy.',
  'Choose any workout for today. The next one is only a suggestion.': 'Elige cualquier entrenamiento para hoy. El siguiente es solo una sugerencia.',
  'Add a workout in Workouts.': 'Añade un entrenamiento en Entrenamientos.',
  'Today': 'Hoy',
  'Back to today': 'Volver a hoy',
  'Open calendar': 'Abrir calendario',
  'Choose the workout on that day.': 'Elige el entrenamiento ese día.',
  'Previous month': 'Mes anterior',
  'Next month': 'Mes siguiente',
  'Do today': 'Hacer hoy',
  'Starting weights': 'Pesos iniciales',
  'This routine is dynamic. Pick the workout each day.':
      'Esta rutina es dinámica. Elige el entrenamiento cada día.',
  'New workout': 'Nuevo entrenamiento',
  'Assign these workouts to numbered days on Plan.':
      'Asigna estos entrenamientos a días numerados en Plan.',
  'Week': 'Semana',
  'Edit': 'Editar',
  'Change': 'Cambiar',
  'Choose a workout': 'Elegir un entrenamiento',
  'Pattern': 'Patrón',
  'Numbered days repeat from the start date. After the last day, the sequence starts again.': 'Los días numerados se repiten desde la fecha de inicio. Después del último día, la secuencia vuelve a empezar.',
  'Choose a start date': 'Elige una fecha de inicio',
  'Add a day to build the sequence.': 'Añade un día para crear la secuencia.',
  'Add day': 'Añadir día',
  'Remove': 'Quitar',
  'This week': 'Esta semana',
  'Today is rest. Tap a day to see the workout.':
      'Hoy es descanso. Toca un día para ver el entrenamiento.',
  'Choose a workout for today. Tap a day to see the workout.':
      'Elige un entrenamiento para hoy. Toca un día para ver el entrenamiento.',
  'View': 'Ver',
  'Logged workouts': 'Entrenamientos registrados',
  'No workout logged': 'Sin entrenamiento registrado',
  'Add exercise': 'Añadir ejercicio',
  'Add an exercise.': 'Añade un ejercicio.',
  'Remove exercise': 'Quitar ejercicio',
  'Done': 'Hecho',
  'Duration': 'Duración',
  'Gym': 'Gimnasio',
  'Speed (km/h)': 'Velocidad (km/h)',
  'Add the warm-up and each interval.':
      'Añade el calentamiento y cada intervalo.',
  'Add intervals': 'Añadir intervalos',
  'Edit intervals': 'Editar intervalos',
  'Sets': 'Series',
  'Reps': 'Repeticiones',
  'Weight (kg)': 'Peso (kg)',
  'Weight increments': 'Incrementos de peso',
  'Duration · km/h': 'Duración · km/h',
  'Warm-up': 'Calentamiento',
  'The first interval is the warm-up.':
      'El primer intervalo es el calentamiento.',
  'Set the target for this exercise.': 'Fija el objetivo de este ejercicio.',
  'Add interval': 'Añadir intervalo',
  'Remove interval': 'Quitar intervalo',
  'Add': 'Añadir',
  'Save': 'Guardar',
  'Slide to the reps you did.': 'Desliza hasta las reps que hiciste.',
  'Fewer reps': 'Menos reps',
  'More reps': 'Más reps',
  'Enter a weight.': 'Escribe un peso.',
  'Enter a duration.': 'Escribe una duración.',
  'Enter a speed.': 'Escribe una velocidad.',
  'Enter a duration for every interval.':
      'Escribe una duración para cada intervalo.',
  'Enter a speed for every interval.':
      'Escribe una velocidad para cada intervalo.',
  'Update session': 'Actualizar sesión',
  'Add sprint intervals in the workout.':
      'Añade los intervalos de sprint en el entrenamiento.',
  'Run the sprint timer.': 'Usa el cronómetro de sprint.',
  'Sprint complete.': 'Sprint completado.',
  'Run again': 'Correr otra vez',
  'Start': 'Empezar',
  'Get ready': 'Prepárate',
  'Sprint': 'Sprint',
  'Interval': 'Intervalo',
  'Stop': 'Parar',
  'Next': 'Siguiente',
  'Skip': 'Saltar',
  'Last set': 'Última serie',
  'Train mode is for strength sets. Intervals stay on the log.': 'El modo Entrenar es para las series de fuerza. Los intervalos se quedan en el registro.',
  'Edit set': 'Editar serie',
  'Enter reps for every set.': 'Escribe las repeticiones de cada serie.',
  'No sessions yet': 'Todavía no hay sesiones',
  'No sessions logged yet.': 'Todavía no hay sesiones registradas.',
  'Add an exercise to a workout to see progress.':
      'Añade un ejercicio a un entrenamiento para ver el progreso.',
  'Weight': 'Peso',
  'Speed': 'Velocidad',
  'Minutes': 'Minutos',
  'Peak speed': 'Velocidad máxima',
  'Week 1 Monday': 'Lunes de la semana 1',
  'Choose a Monday': 'Elige un lunes',
  'Choose a Monday.': 'Elige un lunes.',
  'Enter a weight for every exercise.': 'Escribe un peso para cada ejercicio.',
  'Workout A and Workout B alternate on Monday, Wednesday, and Friday for 12 weeks.': 'El entrenamiento A y el entrenamiento B se alternan los lunes, miércoles y viernes durante 12 semanas.',
  'Could not create the routine.': 'No se pudo crear la rutina.',
  'Could not open the database.': 'No se pudo abrir la base de datos.',
  'New exercise': 'Nuevo ejercicio',
  'Muscle group': 'Grupo muscular',
  'Equipment': 'Equipamiento',
  'That exercise already exists.': 'Ese ejercicio ya existe.',
  'Nothing left in this group.': 'No queda nada en este grupo.',
  'No exercises in this group.': 'No hay ejercicios en este grupo.',
  'No exercises match.': 'Ningún ejercicio coincide.',
  'Tap to set': 'Toca para fijar',
  'Use routine default': 'Usar el de la rutina',
  'Routine default': 'El de la rutina',
  'Amount': 'Cantidad',
  'Enter an amount.': 'Escribe una cantidad.',
  'Enter the rest.': 'Escribe el descanso.',
  'Enter sets.': 'Escribe las series.',
  'Enter reps.': 'Escribe las repeticiones.',
  'That exercise is already in this workout.':
      'Ese ejercicio ya está en este entrenamiento.',
  'That exercise is gone.': 'Ese ejercicio ya no está.',
  'That routine is gone.': 'Esa rutina ya no está.',
  'That workout is gone.': 'Ese entrenamiento ya no está.',
  'That workout is not in this routine.':
      'Ese entrenamiento no está en esta rutina.',
  'That day is gone.': 'Ese día ya no está.',
  'Choose a day of the week.': 'Elige un día de la semana.',
  'Choose a day.': 'Elige un día.',
  'This routine is not a custom pattern.':
      'Esta rutina no es un patrón personalizado.',
  'Each exercise is logged once.': 'Cada ejercicio se registra una vez.',
  'That training day is not in this routine.':
      'Ese día de entreno no está en esta rutina.',
  'That exercise is not a strength set.':
      'Ese ejercicio no es una serie de fuerza.',
  'Add a warm-up interval.': 'Añade un intervalo de calentamiento.',
  'Add a day to the pattern.': 'Añade un día al patrón.',
  'All': 'Todos',
  'Chest': 'Pecho',
  'Back': 'Espalda',
  'Shoulders': 'Hombros',
  'Biceps': 'Bíceps',
  'Triceps': 'Tríceps',
  'Legs': 'Piernas',
  'Core': 'Core',
  'Cardio': 'Cardio',
  'Barbell': 'Barra',
  'Cable': 'Polea',
  'Dumbbell': 'Mancuernas',
  'Bodyweight': 'Peso corporal',
  'Jogging': 'Trote',
  'Sprinting': 'Sprint',
  'Logged': 'Registrado',
  'Same': 'Igual',
  'Current': 'Actual',
  'Make current': 'Hacer actual',
  'Up next': 'A continuación',
  'End workout': 'Terminar entrenamiento',
  'End workout?': '¿Terminar el entrenamiento?',
  'Sets you logged stay saved.': 'Las series registradas se quedan guardadas.',
  'End': 'Terminar',
  'Back to training': 'Volver al entrenamiento',
  'Delete this set?': '¿Eliminar esta serie?',
  'It is removed from this session.': 'Se quita de esta sesión.',
  'Delete set': 'Eliminar serie',
  'Move': 'Mover',
  'Rest over': 'Descanso terminado',
  'Previous set': 'Serie anterior',
  'Back to the current set': 'Volver a la serie actual',
  'Completed': 'Completada',
  'Not done yet': 'Sin hacer',
  'Drag the exercises left to do them in another order today.':
      'Arrastra los ejercicios que quedan para hacerlos hoy en otro orden.',
  'That was the last set. The workout ends here.':
      'Era la última serie. Aquí termina el entrenamiento.',
  'Next set': 'Siguiente serie',
  'How hard was it? (RPE)': '¿Cuánto te ha costado? (RPE)',
  'Finish workout': 'Finalizar entrenamiento',
  'Swap exercise': 'Cambiar ejercicio',
  'Set done': 'Serie hecha',
  'Tap a set to mark it done. Long-press to edit it.':
      'Toca una serie para marcarla. Mantén pulsada para editarla.',
  'Tap the star to make a routine current.':
      'Toca la estrella para que una rutina sea la actual.',
  'Backup': 'Copia de seguridad',
  'Last backup': 'Última copia',
  'No backup yet': 'Aún no hay copias',
  'Back up now': 'Crear copia ahora',
  'Saves a file with all your routines, logs and settings. Keep it in Downloads, upload it to Drive or share it.': 'Guarda un archivo con todas las rutinas, registros y ajustes. Lo puedes dejar en Descargas, subir a Drive o compartirlo.',
  'Restore from file': 'Restaurar desde archivo',
  'Automatic backup': 'Copia automática',
  'Every week': 'Cada semana',
  'Once a week, if you have trained': 'Una vez por semana, si has entrenado',
  'Folder': 'Carpeta',
  'Choose a folder': 'Elige una carpeta',
  'Save to a file': 'Guardar en un archivo',
  'Backup saved': 'Copia guardada',
  'Restore': 'Restaurar',
  'Data restored': 'Datos restaurados',
  'This file is not a Kilofy backup, or it is damaged. Nothing was changed.': 'Este archivo no es una copia de Kilofy o está dañado. No se ha cambiado nada.',
  'This backup comes from a newer version of Kilofy. Update the app to restore it.': 'Esta copia es de una versión más nueva de Kilofy. Actualiza la app para restaurarla.',
  'The backup folder can no longer be used. Choose it again.':
      'La carpeta de copias ya no se puede usar. Elígela de nuevo.',
  'Choose': 'Elegir',
  'Could not save the backup.': 'No se ha podido guardar la copia.',
  'Volume': 'Volumen',
  'Average rest': 'Descanso medio',
  'Workout done': 'Entreno terminado',
  'Compared with last time': 'Frente a la última vez',
  'Record': 'Récord',
  'Records': 'Récords',
  'Estimated 1RM': '1RM estimado',
  'Heaviest': 'Más peso',
  'Longest hold': 'Más tiempo',
  'Best set': 'Mejor serie',
  'Best by reps': 'Mejor por repeticiones',
  'Arms': 'Brazos',
  'Previous week': 'Semana anterior',
  'Next week': 'Semana siguiente',
  'New record': 'Récord nuevo',
  'Log a workout to see your records.':
      'Registra un entreno para ver tus récords.',
  'Estimated 1RM uses the Epley formula on your best set of 10 reps or fewer. Best set = weight × reps.': '1RM estimado con la fórmula de Epley a partir de tu mejor serie de 10 repeticiones o menos. Mejor serie = peso × repeticiones.',
  'Work sets per muscle group': 'Series efectivas por grupo',
  'Tonnes per week': 'Toneladas por semana',
  'Counts the sets done without warm-ups. Each exercise adds to its main muscle group.': 'Cuenta las series hechas sin calentamiento. Un ejercicio suma a su grupo principal.',
  'History': 'Historial',
  'Empty bar': 'Barra vacía',
  'Plates per side': 'Discos por lado',
  'Lighter than the bar.': 'Pesa menos que la barra.',
  'Add a note': 'Añadir nota',
  'Edit note': 'Editar nota',
  'Every session': 'En todas las sesiones',
  'Rack on hole 12': 'Soporte en el agujero 12',
  'Only today': 'Solo hoy',
  'Slept badly': 'Dormí poco',
  'Workout note': 'Nota del entreno',
  'How did it feel?': '¿Cómo te has sentido?',
  'Current routine only': 'Solo la rutina actual',
  'Est. 1RM': '1RM est.',
  'OK': 'Vale',
  'default': 'por defecto',
  'Units': 'Unidades',
  'Deloads': 'Descargas',
  'My gym': 'Mi gimnasio',
  'Bar': 'Barra',
  'No exercises yet': 'Aún no hay ejercicios',
  'Weights and progression': 'Pesos y progresión',
  'Plates (pairs)': 'Discos (por parejas)',
  'How much lighter': 'Cuánto bajar',
  'Failed sessions in a row': 'Fallos seguidos',
  'Deload after a stall': 'Descarga al estancarse',
  'Increments per exercise': 'Incrementos por ejercicio',
  'If you miss the reps several sessions in a row at the same weight, the next one is lighter.': 'Si fallas varias sesiones seguidas con el mismo peso, la siguiente baja.',
  'Weights are saved in kg and shown in your unit.':
      'Los pesos se guardan en kg y se muestran en tu unidad.',
  'The plate calculator uses this bar and these plates.':
      'La calculadora de discos usa esta barra y estos discos.',
  'Enter how many failed sessions.': 'Indica cuántos fallos seguidos.',
  'Enter a percent.': 'Indica un porcentaje.',
  'Enter the bar weight.': 'Indica el peso de la barra.',
  'Latest': 'Último',
  '1 month': '1 mes',
  '3 months': '3 meses',
  '1 year': '1 año',
  'Body weight': 'Peso corporal',
  'Weighted': 'Lastre',
  'Bodyweight only': 'Solo cuerpo',
  'More': 'Más',
  'now': 'ahora',
  'next': 'después',
  'Then': 'Luego',
  'No rest': 'Sin descanso',
  'Superset with the previous one': 'Superserie con el anterior',
  'Superset with the next one': 'Superserie con el siguiente',
  'Made superset': 'Superserie creada',
  'Add to the circuit': 'Añadir al circuito',
  'Remove from the group': 'Quitar del grupo',
  'Move up': 'Subir',
  'Move down': 'Bajar',
  'Rest after each round': 'Descanso tras la ronda',
  'There is no exercise before this one.':
      'No hay ningún ejercicio antes de este.',
  'Only strength exercises can be grouped.':
      'Solo se pueden agrupar ejercicios de fuerza.',
  'Assisted': 'Asistencia',
  'Ballast': 'Lastre',
  'Assistance': 'Asistencia',
  'Seconds': 'Segundos',
  'Time': 'Tiempo',
  'Upcoming workouts': 'Próximos entrenos',
  'Drag to change the order. The next one is first.':
      'Arrastra para cambiar el orden. El primero es el siguiente.',
  'Order saved.': 'Orden guardado.',
  'Rotation moved on.': 'La rotación pasa al siguiente.',
  'Back to the rotation.': 'De vuelta a la rotación.',
  'Back to the rotation': 'Volver a la rotación',
  'Rest today': 'Hoy descanso',
  'Rest today. The workout waits for the next day.':
      'Hoy descansas. El entreno queda para el próximo día.',
  'All weeks': 'Todas las semanas',
  'Reset week': 'Restablecer semana',
  'Week reset.': 'Semana restablecida.',
  'Day moved.': 'Día movido.',
  'Drag a day to move it. Only these dates change.':
      'Arrastra un día para moverlo. Solo cambian estas fechas.',
  'Choose another day': 'Elegir otro día',
  'Its day becomes rest.': 'Su día queda de descanso.',
  'Move to another day': 'Mover a otro día',
  'Move this day': 'Mover este día',
  'Only this day and the one you pick change. The rest of the routine stays where it is.': 'Solo cambian este día y el que elijas. El resto de la rutina se queda donde está.',
  'No free days nearby.': 'No hay días libres cerca.',
  'From today': 'Desde hoy',
  'Earlier': 'Antes',
  'Later': 'Después',
  'Leave as rest': 'Dejar de descanso',
  'Day left as rest.': 'El día queda de descanso.',
  'Calendar offset': 'Desfase del calendario',
  'Moves the whole plan from a day on. Later puts rest days first; earlier brings the next workouts forward. Days you moved by hand go along; logged days stay on their dates.': 'Mueve todo el plan a partir de un día. Retrasar mete días de descanso; adelantar trae antes los próximos entrenos. Los días movidos a mano van con él; los registrados se quedan en su fecha.',
  'The plan has no offset.': 'El plan no tiene desfase.',
  'Added by hand': 'Añadido a mano',
  'Postponed': 'Pospuesto',
  'Brought forward': 'Adelantado',
  'Add offset': 'Añadir desfase',
  'The plan comes later: those days become rest.':
      'El plan llega más tarde: esos días quedan de descanso.',
  'The plan comes earlier: those plan days are dropped.':
      'El plan llega antes: esos días del plan se saltan.',
  'Apply offset': 'Aplicar desfase',
  'No free days in the next two weeks.':
      'No hay días libres en las próximas dos semanas.',
  'Push to the next rest day': 'Empujar hasta el próximo descanso',
  'Which workout today?': '¿Qué entreno haces hoy?',
  'Workouts pushed one day.': 'Entrenos desplazados un día.',
  'Today becomes rest. The rest of the week stays as it is.':
      'Hoy queda de descanso. El resto de la semana no cambia.',
  "Today's workout and the next ones move one day later, up to the first rest day.": 'El entreno de hoy y los siguientes se mueven un día, hasta el primer descanso.',
  'No specific equipment': 'Sin equipo concreto',
  'New equipment': 'Nuevo equipo',
  'No equipment': 'Sin equipo',
  'Manage equipment': 'Gestionar equipos',
  'Edit equipment': 'Editar equipo',
  'Inside cable': 'Polea de dentro',
  'My equipment': 'Mis equipos',
  'No equipment yet.': 'Aún no hay equipos.',
  'Sets logged with it keep their weights and lose the tag.':
      'Las series registradas con él conservan su peso y pierden la etiqueta.',
  'Enter a weight increment.': 'Escribe un incremento de peso.',
  'Equipment for this exercise': 'Equipos de este ejercicio',
  'Changed equipment': 'Equipo cambiado',
  'Machines that weigh differently, like the inside and the outside cable. Choose them per set in Train to follow each one apart.': 'Máquinas que pesan distinto, como la polea de dentro y la de fuera. Elígelas por serie en Entrenar para seguir cada una por separado.',
  'Notes': 'Notas',
  'Get ready before timed sets': 'Preparación antes de series por tiempo',
  'Timed set': 'Serie por tiempo',
  'Set ends in {s} s': 'La serie acaba en {s} s',
  'Time is up': 'Tiempo cumplido',
  'Finish': 'Terminar',
  'Pause': 'Pausar',
  'Resume': 'Reanudar',
  'Rest paused': 'Descanso en pausa',
  'Finish early': 'Terminar ya',
  'Paused': 'En pausa',
  'Enter your weight.': 'Indica tu peso.',
  'Log your weight a few days to see the chart.':
      'Registra tu peso unos días para ver la gráfica.',
  'Start from a template': 'Parte de una plantilla',
  '12-week 5×5': '5×5 de 12 semanas',
  '3 days · A/B · beginner · adds 2.5 kg per session':
      '3 días · A/B · principiante · sube 2,5 kg por sesión',
  'Choose a template': 'Elige una plantilla',
  'One-rep max of each lift': '1RM de cada básico',
  'Working weight of each lift': 'Peso de trabajo de cada básico',
  'Filled in from your records. You can change them.':
      'Rellenados con tus récords. Puedes cambiarlos.',
  'The other lifts start from these weights.':
      'El resto de ejercicios parte de estos pesos.',
  'From a template': 'Desde una plantilla',
  '5×5, 5/3/1, PPL, full body, upper/lower':
      '5×5, 5/3/1, PPL, full body, torso/pierna',
  '4 days · 4-week cycles with a deload · intermediate':
      '4 días · ciclos de 4 semanas con descarga · intermedio',
  'Push / Pull / Legs': 'Push / Pull / Legs',
  '6 days (or 3) · hypertrophy · 8–12 rep ranges':
      '6 días (o 3) · hipertrofia · rangos de 8–12',
  'Full body 3 days': 'Full body 3 días',
  '3 days · whole body · volume progression':
      '3 días · cuerpo completo · progresión de volumen',
  'Upper / Lower': 'Torso / Pierna',
  '4 days · strength and hypertrophy': '4 días · fuerza e hipertrofia',
  'Press day': 'Día de press militar',
  'Deadlift day': 'Día de peso muerto',
  'Bench day': 'Día de press banca',
  'Squat day': 'Día de sentadilla',
  'Push': 'Empuje',
  'Pull': 'Tirón',
  'Day 1': 'Día 1',
  'Day 2': 'Día 2',
  'Day 3': 'Día 3',
  'Upper A': 'Torso A',
  'Lower A': 'Pierna A',
  'Upper B': 'Torso B',
  'Lower B': 'Pierna B',
  'Percentages of a training max in 4-week cycles. The max goes up each cycle.': 'Porcentajes de un máximo de entrenamiento en ciclos de 4 semanas. El máximo sube en cada ciclo.',
  'Widget and Health Connect': 'Widget y Health Connect',
  'Health Connect': 'Health Connect',
  'Health Connect is not installed or needs an update.':
      'Health Connect no está instalado o necesita actualizarse.',
  'Health Connect is not available on this device.':
      'Health Connect no está disponible en este dispositivo.',
  'Install Health Connect': 'Instalar Health Connect',
  'Send workouts': 'Enviar entrenos',
  'Duration and type of each session': 'Duración y tipo de cada sesión',
  'Read body weight': 'Leer peso corporal',
  'From your scale or another app': 'De tu báscula o de otra app',
  'Kilofy has no permission to write workouts. Allow it in Health Connect.': 'Kilofy no tiene permiso para escribir entrenos. Permítelo en Health Connect.',
  'Kilofy has no permission to read weight. Allow it in Health Connect.':
      'Kilofy no tiene permiso para leer el peso. Permítelo en Health Connect.',
  'A day you typed in Kilofy keeps its weight. Only workouts finished in Train after turning this on are sent.': 'Un día que apuntaste en Kilofy conserva su peso. Solo se envían los entrenos terminados en Entrenar después de activarlo.',
  'Home screen widgets': 'Widgets de pantalla de inicio',
  'Touch and hold an empty spot on your home screen, tap Widgets and look for Kilofy. «Today» shows the workout with its weights and a Train button; «Week» shows workouts this week and your streak.': 'Mantén pulsado un hueco de la pantalla de inicio, toca Widgets y busca Kilofy. «Hoy» muestra el entreno con sus pesos y un botón Entrenar; «Semana» muestra los entrenos de esta semana y tu racha.',
  'Done for today': 'Hecho por hoy',
  'No workout today': 'Hoy no toca entreno',
  'Pick a workout': 'Elige un entreno',
  'Choose a routine in the app': 'Elige una rutina en la app',
  'Streak': 'Racha',
  'From Health Connect': 'De Health Connect',
  'Skip rest': 'Saltar descanso',
  'Reps done': 'Repeticiones hechas',
  'Set saved': 'Serie guardada',
  'Note': 'Nota',
  'Timed sets follow each other on their own.': 'Las series por tiempo se encadenan solas.',
  'Warm up': 'Calentar',
  'Gear': 'Equipo',
  'Training': 'Entrenamiento',
  'Catalog and history': 'Catálogo e historial',
  'Machines that weigh differently': 'Máquinas que pesan distinto',
  'Unit, bar, plates and increments': 'Unidad, barra, discos e incrementos',
  'Your data': 'Tus datos',
  'Preferences': 'Preferencias',
  'Sound, vibration and preparation': 'Sonido, vibración y preparación',
  'Change routine': 'Cambiar rutina',
  'Days': 'Días',
  'Set': 'Serie',
};
