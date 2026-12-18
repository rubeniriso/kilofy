import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/l10n/app_strings.dart';

/// What the home screen widgets show for one day.
class WidgetDay {
  const WidgetDay({
    required this.date,
    required this.title,
    required this.detail,
    required this.canTrain,
  });

  /// ISO date the values are for.
  final String date;
  final String title;
  final String detail;

  /// Shows the «Train» button.
  final bool canTrain;
}

/// Everything the widgets need. Tomorrow is stored too, so the widget can
/// switch at midnight without the app running.
class WidgetSnapshot {
  const WidgetSnapshot({
    required this.header,
    required this.today,
    required this.tomorrow,
    required this.trainLabel,
    required this.weekLabel,
    required this.weekValue,
    required this.weekDone,
    required this.weekPlanned,
    required this.streakLabel,
    required this.streakValue,
  });

  final String header;
  final WidgetDay today;
  final WidgetDay tomorrow;
  final String trainLabel;
  final String weekLabel;
  final String weekValue;
  final int weekDone;
  final int weekPlanned;
  final String streakLabel;
  final String streakValue;

  /// Keys read by the Android widget providers.
  Map<String, Object> toData() => {
    'header': header,
    'today_date': today.date,
    'today_title': today.title,
    'today_detail': today.detail,
    'today_train': today.canTrain,
    'next_date': tomorrow.date,
    'next_title': tomorrow.title,
    'next_detail': tomorrow.detail,
    'next_train': tomorrow.canTrain,
    'train_label': trainLabel,
    'week_label': weekLabel,
    'week_value': weekValue,
    'week_done': weekDone,
    'week_planned': weekPlanned,
    'streak_label': streakLabel,
    'streak_value': streakValue,
  };
}

/// The widget's line for one day, from what Home shows.
WidgetDay widgetDay(HomeData home, AppStrings s) {
  final date =
      '${home.day.year.toString().padLeft(4, '0')}-'
      '${home.day.month.toString().padLeft(2, '0')}-'
      '${home.day.day.toString().padLeft(2, '0')}';
  switch (home.today) {
    case TodayWorkout(:final workoutName, :final exercises, :final logged):
      final lifts = [
        for (final lift in exercises)
          if (lift.exercise.kind == ExerciseKind.strength)
            lift.weightKg == null || lift.exercise.isBodyweight
                ? s.exerciseName(lift.exercise)
                : '${s.exerciseName(lift.exercise)} '
                      '${s.weightWithUnit(lift.weightKg!)}'
          else
            s.exerciseName(lift.exercise),
      ];
      return WidgetDay(
        date: date,
        title: workoutName,
        detail: logged ? s.text('Done for today') : lifts.join(' · '),
        canTrain: !logged,
      );
    case TodayRest():
      return WidgetDay(
        date: date,
        title: s.text('Rest'),
        detail: s.text('No workout today'),
        canTrain: false,
      );
    case TodayNeedsWorkout():
      return WidgetDay(
        date: date,
        title: s.text('Pick a workout'),
        detail: home.routineName ?? '',
        canTrain: true,
      );
    case TodayNoSession():
    case TodayNone():
      return WidgetDay(
        date: date,
        title: home.routineName ?? 'Kilofy',
        detail: s.text('Choose a routine in the app'),
        canTrain: false,
      );
  }
}

WidgetSnapshot buildWidgetSnapshot({
  required HomeData today,
  required HomeData tomorrow,
  required WeekProgress week,
  required AppStrings s,
}) {
  final planned = week.planned ?? 0;
  return WidgetSnapshot(
    header: s.es ? 'Kilofy · hoy' : 'Kilofy · today',
    today: widgetDay(today, s),
    tomorrow: widgetDay(tomorrow, s),
    trainLabel: s.text('Train'),
    weekLabel: s.text('This week'),
    weekValue: week.planned == null
        ? '${week.done}'
        : '${week.done} / $planned',
    weekDone: week.done,
    weekPlanned: planned,
    streakLabel: s.text('Streak'),
    streakValue: s.es
        ? '${week.streakWeeks} ${week.streakWeeks == 1 ? 'semana' : 'semanas'}'
        : '${week.streakWeeks} ${week.streakWeeks == 1 ? 'week' : 'weeks'}',
  );
}
