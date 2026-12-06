import 'package:gym_app/domain/dates.dart';

/// How the user wants the routine to react to workouts they skipped.
enum SkippedChoice {
  /// Push the rest of the calendar forward, so today is the first missed day.
  shift('shift'),

  /// Drop the missed workouts and keep the calendar as it was.
  skip('skip');

  const SkippedChoice(this.storage);

  final String storage;

  static SkippedChoice fromStorage(String value) {
    return SkippedChoice.values.firstWhere(
      (choice) => choice.storage == value,
      orElse: () => SkippedChoice.skip,
    );
  }
}

/// One answer to a run of skipped workouts.
///
/// From [from] on, the calendar reads [days] earlier than the real date. A
/// skip stores zero days: it only marks the earlier misses as handled.
class ScheduleShift {
  const ScheduleShift({required this.from, required this.days});

  final DateTime from;
  final int days;
}

/// Calendar date whose plan applies on the real [day], after [shifts].
///
/// Each shift that started on or before [day] moves the plan back by its
/// days, so the workouts after a gap keep their order.
DateTime scheduleDate(DateTime day, Iterable<ScheduleShift> shifts) {
  final real = dateOnly(day);
  var total = 0;
  for (final shift in shifts) {
    if (!dateOnly(shift.from).isAfter(real)) {
      total += shift.days;
    }
  }
  return addCalendarDays(real, -total);
}

/// First day that can count as missed.
///
/// Nothing is missed before the first logged session. After that, the day
/// after the latest session or the day of the latest answer, whichever is
/// later.
DateTime? missedWindowStart({
  required DateTime? lastLogged,
  required DateTime? lastAnswer,
}) {
  if (lastLogged == null) {
    return null;
  }
  final afterLog = addCalendarDays(lastLogged, 1);
  if (lastAnswer == null) {
    return afterLog;
  }
  final answer = dateOnly(lastAnswer);
  return answer.isAfter(afterLog) ? answer : afterLog;
}

/// Real days from [from] up to, not including, [today] that had a workout
/// planned and nothing logged.
///
/// [isTraining] receives the calendar date after [shifts].
List<DateTime> missedDays({
  required DateTime? from,
  required DateTime today,
  required bool Function(DateTime scheduleDay) isTraining,
  required Set<String> loggedIso,
  Iterable<ScheduleShift> shifts = const [],
  int maxDays = 366,
}) {
  if (from == null) {
    return const [];
  }
  final end = dateOnly(today);
  var day = dateOnly(from);
  final earliest = addCalendarDays(end, -maxDays);
  if (day.isBefore(earliest)) {
    day = earliest;
  }
  final missed = <DateTime>[];
  for (; day.isBefore(end); day = addCalendarDays(day, 1)) {
    if (loggedIso.contains(formatIsoDate(day))) {
      continue;
    }
    if (isTraining(scheduleDate(day, shifts))) {
      missed.add(day);
    }
  }
  return missed;
}

/// Days to push the calendar so that [today] takes the plan of the first
/// missed day.
int shiftDaysFor(List<DateTime> missed, DateTime today) {
  if (missed.isEmpty) {
    return 0;
  }
  return calendarDaysBetween(missed.first, today);
}
