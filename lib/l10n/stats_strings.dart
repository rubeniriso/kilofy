import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/records.dart';
import 'package:gym_app/domain/stats.dart';
import 'package:gym_app/domain/units.dart';
import 'package:gym_app/l10n/app_strings.dart';

/// Copy for the workout summary, records and volume screens.
extension StatsStrings on AppStrings {
  /// "52 min" or "1 h 05 min".
  String minutes(Duration duration) {
    final total = duration.inMinutes;
    if (total < 60) {
      return '$total min';
    }
    return '${total ~/ 60} h ${(total % 60).toString().padLeft(2, '0')} min';
  }

  String clockTime(DateTime value) =>
      '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';

  /// "2:10".
  String restClock(Duration duration) {
    final seconds = duration.inSeconds;
    return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  /// "4,320 kg" or "4.320 kg".
  String kgTotal(double kg) =>
      '${groupDigits(kgToUnit(kg, unit).round())} $weightLabel';

  /// "12.9 t".
  String tonnes(double kg) {
    final value = (kgToUnit(kg, unit) / 100).round() / 10;
    final text = value.toStringAsFixed(1);
    final suffix = unit == WeightUnit.lb ? 'k lb' : ' t';
    return '${es ? text.replaceAll('.', ',') : text}$suffix';
  }

  /// "Deleted: 78.6 kg · Tue, Dec 22".
  String bodyWeightDeleted(double kg, DateTime day) => es
      ? 'Borrado: ${weightWithUnit(kg)} · ${shortDay(day)}'
      : 'Deleted: ${weightWithUnit(kg)} · ${shortDay(day)}';

  String groupDigits(int value) {
    final digits = value.abs().toString();
    final out = StringBuffer(value < 0 ? '-' : '');
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        out.write(es ? '.' : ',');
      }
      out.write(digits[i]);
    }
    return out.toString();
  }

  String volumeVsLast(double percent) {
    final rounded = percent.round();
    final sign = rounded > 0 ? '+' : '';
    return es
        ? '$sign$rounded % vs. la última'
        : '$sign$rounded% vs. last time';
  }

  String plusWarmups(int count) => es
      ? '+ $count de calentamiento'
      : '+ $count warm-up${count == 1 ? '' : 's'}';

  String restTarget(Duration target) =>
      es ? 'objetivo ${restClock(target)}' : 'target ${restClock(target)}';

  String newRecords(int count) => es
      ? (count == 1 ? '1 récord nuevo' : '$count récords nuevos')
      : (count == 1 ? '1 new record' : '$count new records');

  /// "Squat · 100 kg × 5 (was 97.5 kg)".
  String recordLine(Exercise exercise, RecordBreak broken) {
    final name = exerciseName(exercise);
    final before = broken.before;
    String was(String value) => es ? '(antes $value)' : '(was $value)';
    return switch (broken.kind) {
      RecordKind.heaviest =>
        '$name · ${es ? 'más peso' : 'heaviest'} ${weightWithUnit(broken.value)}'
            '${before == null ? '' : ' ${was('${weightWithUnit(before)}')}'}',
      RecordKind.repMax =>
        '$name · ${weightWithUnit(broken.value)} × ${broken.reps}'
            '${before == null ? '' : ' ${was('${weightWithUnit(before)}')}'}',
      RecordKind.estimatedMax =>
        '$name · ${es ? '1RM estimado' : 'estimated 1RM'} '
            '${weightWhole(broken.value)}'
            '${before == null ? '' : ' ${was(weightWhole(before))}'}',
      RecordKind.bestSet =>
        '$name · ${es ? 'mejor serie' : 'best set'} '
            '${weightWhole(broken.value)}'
            '${before == null ? '' : ' ${was(weightWhole(before))}'}',
      RecordKind.longestHold =>
        '$name · ${es ? 'más tiempo' : 'longest hold'} ${broken.value.round()} s'
            '${before == null ? '' : ' ${was('${before.round()} s')}'}',
    };
  }

  /// "+2.5 kg", "+1 rep", "same", "new".
  String trend(ExerciseComparison comparison) {
    switch (comparison.trend) {
      case Trend.first:
        return es ? 'nuevo' : 'new';
      case Trend.same:
        return es ? 'igual' : 'same';
      case Trend.up:
      case Trend.down:
        if (comparison.deltaKg != 0) {
          final sign = comparison.deltaKg > 0 ? '+' : '−';
          return '$sign${weightWithUnit(comparison.deltaKg.abs())}';
        }
        final reps = comparison.deltaReps;
        final sign = reps > 0 ? '+' : '−';
        final count = reps.abs();
        return '$sign$count ${count == 1 ? 'rep' : 'reps'}';
    }
  }

  /// "4 lifts with a record", this week.
  String weekRecords(int count) => es
      ? (count == 1
            ? '1 ejercicio con récord esta semana'
            : '$count ejercicios con récord esta semana')
      : (count == 1
            ? '1 exercise with a record this week'
            : '$count exercises with a record this week');

  /// "+12.5 kg since Nov".
  String gainSince(double kg, DateTime day) {
    final month = chartDay(day).split(' ').last;
    final amount = '${kg < 0 ? '−' : '+'}${weightWithUnit(kg.abs())}';
    return es ? '$amount desde $month' : '$amount since $month';
  }

  String sessionCount(int count) => es
      ? '$count ${count == 1 ? 'sesión' : 'sesiones'}'
      : '$count ${count == 1 ? 'session' : 'sessions'}';

  String repsChip(int reps, double kg) =>
      '$reps ${reps == 1 ? 'rep' : 'reps'} · ${weightWithUnit(kg)}';

  /// "8 – 14 Dec · 3 workouts".
  String weekRange(DateTime start, DateTime end, int sessions) {
    final range = start.month == end.month
        ? '${start.day} – ${chartDay(end)}'
        : '${chartDay(start)} – ${chartDay(end)}';
    final count = es
        ? '$sessions ${sessions == 1 ? 'entreno' : 'entrenos'}'
        : '$sessions ${sessions == 1 ? 'workout' : 'workouts'}';
    return '$range · $count';
  }

  String weekLabel(int weeksAgo) {
    if (weeksAgo == 0) {
      return es ? 'Esta semana' : 'This week';
    }
    if (weeksAgo == 1) {
      return es ? 'La semana pasada' : 'Last week';
    }
    return es ? 'Hace $weeksAgo semanas' : '$weeksAgo weeks ago';
  }

  String lowSets(int sets) => es ? '$sets · bajo' : '$sets · low';

  String setsGoal(int low, int high) =>
      es ? 'meta $low–$high' : 'goal $low–$high';

  String thisWeekTonnes(String tonnes) =>
      es ? 'Esta semana · $tonnes' : 'This week · $tonnes';
}
