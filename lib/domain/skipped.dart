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

/// A gap in the calendar that pushes the rest of the plan forward.
///
/// The real days from [from] for [days] days are rest. Each later day takes
/// the plan of the day [days] earlier, so the workouts keep their order.
class ScheduleShift {
  const ScheduleShift({required this.from, required this.days});

  /// First real day of the gap.
  final DateTime from;
  final int days;

  /// First real day after the gap.
  DateTime get end => addCalendarDays(from, days);
}

/// Calendar date whose plan applies on the real [day], after [shifts].
///
/// Every gap that ended on or before [day] moves the plan back by its days.
/// Days inside a gap also come back moved; check [inScheduleGap] first.
DateTime scheduleDate(DateTime day, Iterable<ScheduleShift> shifts) {
  final real = dateOnly(day);
  var total = 0;
  for (final shift in shifts) {
    if (!shift.end.isAfter(real)) {
      total += shift.days;
    }
  }
  return addCalendarDays(real, -total);
}

/// Whether the real [day] falls in a gap, so it is a rest day.
bool inScheduleGap(DateTime day, Iterable<ScheduleShift> shifts) {
  final real = dateOnly(day);
  for (final shift in shifts) {
    if (shift.days > 0 &&
        !real.isBefore(dateOnly(shift.from)) &&
        real.isBefore(shift.end)) {
      return true;
    }
  }
  return false;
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
    if (loggedIso.contains(formatIsoDate(day)) || inScheduleGap(day, shifts)) {
      continue;
    }
    if (isTraining(scheduleDate(day, shifts))) {
      missed.add(day);
    }
  }
  return missed;
}

/// Days to push the calendar from the first missed day so that [today]
/// takes its plan.
int shiftDaysFor(List<DateTime> missed, DateTime today) {
  if (missed.isEmpty) {
    return 0;
  }
  return calendarDaysBetween(missed.first, today);
}
