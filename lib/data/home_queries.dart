import 'package:drift/drift.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/data/stats_queries.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/session_score.dart';
import 'package:gym_app/domain/stats.dart';

/// What the Home summary reads: scores of sessions and of the week.
extension HomeQueries on GymRepository {
  /// How the session of [routineId] on [day] went against its plan. Null
  /// when nothing was logged that day.
  Future<ScoredSession?> sessionScore(
    int routineId,
    DateTime day,
    DateTime now,
  ) async {
    final form = await loadLogForm(now, routineId: routineId, day: day);
    if (form == null || !form.updating) {
      return null;
    }
    return ScoredSession(
      day: dateOnly(day),
      workoutId: form.workoutId,
      workoutName: form.workoutName,
      score: scoreLogForm(form),
    );
  }

  /// The last day before [before] with a logged session of [routineId].
  Future<DateTime?> lastSessionDay(int routineId, DateTime before) async {
    final row = await database
        .customSelect(
          'SELECT MAX(logged_on) AS day FROM sessions '
          'WHERE routine_id = ? AND logged_on < ?',
          variables: [
            Variable.withInt(routineId),
            Variable.withString(formatIsoDate(dateOnly(before))),
          ],
        )
        .getSingleOrNull();
    final day = row?.readNullable<String>('day');
    return day == null ? null : parseIsoDate(day);
  }

  /// Monday to Sunday around [now] for [routineId].
  Future<WeekSummary> weekSummary(int routineId, DateTime now) async {
    final today = dateOnly(now);
    final monday = addCalendarDays(today, DateTime.monday - today.weekday);
    final plan = await planWeek(routineId, monday, now);
    final rows = [
      for (final row in await loggedSets())
        if (row.routineId == routineId) row,
    ];
    double volumeOn(DateTime day) => volumeOf([
      for (final row in rows)
        if (row.set.day == day) row.set,
    ]);
    final days = <WeekSummaryDay>[];
    var reps = 0;
    var target = 0;
    for (var index = 0; index < 7; index++) {
      final date = addCalendarDays(monday, index);
      final planned = plan.where((day) => day.date == date).firstOrNull;
      final logged = planned?.logged ?? false;
      days.add(
        WeekSummaryDay(
          date: date,
          volumeKg: volumeOn(date),
          planned:
              planned != null &&
              !planned.isRest &&
              (planned.workoutName != null || planned.needsWorkout),
          logged: logged,
          isToday: date == today,
        ),
      );
      if (logged) {
        final scored = await sessionScore(routineId, date, now);
        if (scored != null) {
          reps += scored.score.reps;
          target += scored.score.targetReps;
        }
      }
    }
    var previous = 0.0;
    for (var index = 1; index <= 7; index++) {
      previous += volumeOn(addCalendarDays(monday, -index));
    }
    return WeekSummary(
      days: days,
      previousVolumeKg: previous,
      reps: reps,
      targetReps: target,
    );
  }
}
