import 'package:gym_app/l10n/app_strings.dart';

/// Copy for the activity calendar in Progress.
extension CalendarStrings on AppStrings {
  /// "3 workouts logged" for the month on screen.
  String monthLogged(int count) => es
      ? '$count ${count == 1 ? 'entreno registrado' : 'entrenos registrados'}'
      : '$count ${count == 1 ? 'workout' : 'workouts'} logged';

  String calendarPlanned() => es ? 'Planificado' : 'Planned';

  String calendarLoggedPill() => es ? 'Registrado' : 'Logged';

  String calendarMissed() => es ? 'Sin registrar' : 'Not logged';

  String exerciseCount(int count) => es
      ? '$count ${count == 1 ? 'ejercicio' : 'ejercicios'}'
      : '$count ${count == 1 ? 'exercise' : 'exercises'}';

  String openDay() => es ? 'Ver día' : 'View day';

  String restDayTitle() => es ? 'Día de descanso' : 'Rest day';

  String noPlanTitle() => es ? 'Sin entreno' : 'No workout';

  /// Three-letter weekday for the date badge: "MAR" or "TUE".
  String weekdayShort(int weekday) => (es ? _es : _en)[weekday - 1];
}

const _en = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
const _es = ['LUN', 'MAR', 'MIÉ', 'JUE', 'VIE', 'SÁB', 'DOM'];
