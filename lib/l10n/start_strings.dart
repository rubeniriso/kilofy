import 'package:gym_app/l10n/app_strings.dart';

/// Copy for the first routine: empty Home, the three steps and the tips.
extension StartStrings on AppStrings {
  String _pick(String en, String spanish) => es ? spanish : en;

  // Empty Home.
  String firstRoutineTitle() =>
      _pick('Create your first routine', 'Crea tu primera rutina');
  String firstRoutineBody() => _pick(
    'It is the plan of what you train each day and with how much weight. '
        'Once you create it, today\'s workout shows up here.',
    'Es el plan de qué entrenas cada día y con qué peso. '
        'Al crearla, aquí verás lo que toca hoy.',
  );
  String noCurrentRoutineTitle() =>
      _pick('Choose your routine', 'Elige tu rutina');
  String noCurrentRoutineBody() => _pick(
    'You have routines, but none is the current one. '
        'Tap the star of the one you follow.',
    'Tienes rutinas, pero ninguna es la actual. '
        'Toca la estrella de la que sigues.',
  );
  String seeRoutines() => _pick('See my routines', 'Ver mis rutinas');
  String example() => _pick('Example', 'Ejemplo');
  String exampleWorkout() => _pick('Lower A', 'Pierna A');
  String howItWorks() => _pick('How to create it', 'Cómo se crea');
  List<(String, String)> creationSteps() => es
      ? const [
          (
            'Elige cuántos días entrenas',
            'Te proponemos plantillas que encajan.',
          ),
          ('Pon tus pesos', 'Solo de los ejercicios principales.'),
          ('Revisa tu semana', 'Cambia los días si no te van bien.'),
        ]
      : const [
          ('Choose how many days you train', 'We suggest templates that fit.'),
          ('Enter your weights', 'Only for the main exercises.'),
          ('Check your week', 'Change the days if they don\'t suit you.'),
        ];
  String createRoutine() => _pick('Create routine', 'Crear rutina');
  String importRoutine() => _pick('Import routine', 'Importar rutina');
  String restoreBackup() => _pick('Restore backup', 'Restaurar copia');

  // The three steps.
  String stepOf(int step, int total) =>
      _pick('Step $step of $total', 'Paso $step de $total');
  String howManyDays() =>
      _pick('How many days can you train?', '¿Cuántos días puedes entrenar?');
  String howManyDaysHint() => _pick(
    'Choose what you can keep up almost every week.',
    'Elige los que puedas cumplir casi siempre.',
  );
  String templatesFor(int days) =>
      _pick('Templates for $days days', 'Plantillas de $days días');
  String goodStart() => _pick('Good start', 'Para empezar');
  String fromScratch() => _pick('Start from scratch', 'Empezar desde cero');
  String fromScratchHint() => _pick(
    'Build your own workouts, exercise by exercise.',
    'Monta tus propios entrenos, ejercicio a ejercicio.',
  );
  String continueWith(String name) =>
      _pick('Continue with $name', 'Seguir con $name');
  String keepGoing() => _pick('Continue', 'Seguir');
  String howMuchWeight() =>
      _pick('How much do you lift?', '¿Con cuánto peso entrenas?');
  String workingWeightHint() => _pick(
    'Enter what you lift for 5 or 6 reps. '
        'The other exercises start from these.',
    'Pon lo que mueves en unas 5 o 6 repeticiones. '
        'El resto de ejercicios se calcula a partir de estos.',
  );
  String oneRepMaxHint() => _pick(
    'Enter the most you can lift once. '
        'The plan works out every set from it.',
    'Pon lo máximo que levantas una sola vez. '
        'El plan calcula cada serie a partir de ahí.',
  );
  String unknownWeights() =>
      _pick('I don\'t know my weights', 'No sé mis pesos');
  String unknownWeightsHint(String bar) => _pick(
    'Start with the empty bar, $bar, and build up.',
    'Empieza con la barra vacía, $bar, y ve subiendo.',
  );
  String useBar() => _pick('Use the bar', 'Usar barra');
  String noNeedToBeExact() => _pick(
    'You don\'t have to be exact: you can change any weight as you train.',
    'No hace falta acertar: podrás cambiar cualquier peso mientras entrenas.',
  );
  String lighter(String exercise) =>
      _pick('Lower $exercise', 'Bajar $exercise');
  String heavier(String exercise) =>
      _pick('Raise $exercise', 'Subir $exercise');
  String weekLooksLike() => _pick('This is your week', 'Así queda tu semana');
  String dragToMove() => _pick(
    'Drag a workout to change its day.',
    'Arrastra un entreno para cambiarlo de día.',
  );
  String routineNameLabel() => _pick('Routine name', 'Nombre de la rutina');
  String youStartToday(String workout) =>
      _pick('You start today with $workout.', 'Empiezas hoy con $workout.');
  String youStartOn(int weekday, String workout) => _pick(
    'You start on ${this.weekday(weekday)} with $workout.',
    'Empiezas el ${this.weekday(weekday).toLowerCase()} con $workout.',
  );

  // Guide of a routine made from scratch.
  String finishRoutine() => _pick('Finish your routine', 'Termina tu rutina');
  String guideTitle(int steps) =>
      _pick('$steps steps and it\'s ready', '$steps pasos y la tienes lista');

  /// Title, detail and button of each step.
  List<(String, String, String)> guideSteps({required bool pattern}) => es
      ? [
          (
            'Crea un entreno',
            'Por ejemplo, Torso o Pierna.',
            'Crear el primer entreno',
          ),
          (
            'Añade ejercicios',
            'Con sus series, repeticiones y peso.',
            'Añadir ejercicios',
          ),
          if (pattern)
            (
              'Ordena los días',
              'Di qué toca cada día del patrón.',
              'Ordenar los días',
            )
          else
            (
              'Repártelos en la semana',
              'Elige qué días haces cada entreno.',
              'Elegir los días',
            ),
        ]
      : [
          (
            'Create a workout',
            'For example, Upper or Lower.',
            'Create the first workout',
          ),
          (
            'Add exercises',
            'With their sets, reps and weight.',
            'Add exercises',
          ),
          if (pattern)
            (
              'Order the days',
              'Set what each day of the pattern holds.',
              'Order the days',
            )
          else
            (
              'Spread them over the week',
              'Choose the days of each workout.',
              'Choose the days',
            ),
        ];
  String whichDays(String workout) =>
      _pick('Which days do you do $workout?', '¿Qué días haces $workout?');
  String nextChooseDays() =>
      _pick('Next: choose its days', 'Seguir: elegir sus días');
  String goWellTogether() =>
      _pick('These go well with it', 'Suelen ir bien con estos');
  String goodFirstExercises() =>
      _pick('Good ones to start with', 'Buenos para empezar');

  // Tips on Home.
  String tipOf(int tip, int total) => _pick('$tip of $total', '$tip de $total');
  String tipSkip() => _pick('Skip', 'Saltar');
  String tipNext() => _pick('Next', 'Siguiente');
  String tipDone() => _pick('Got it', 'Entendido');
  List<(String, String)> homeTips() => es
      ? const [
          (
            'Tu rutina está lista',
            'El día que toque, pulsa Entrenar. La app te lleva serie a serie '
                'y cuenta los descansos.',
          ),
          (
            'Tu semana, de un vistazo',
            'Toca un día para ver qué entreno tiene. Mantenlo pulsado y '
                'arrástralo para moverlo a otro día.',
          ),
          (
            'Cámbiala cuando quieras',
            'En Plan mueves o cambias entrenos. En Progreso ves cómo suben '
                'tus pesos.',
          ),
        ]
      : const [
          (
            'Your routine is ready',
            'On a training day, tap Train. The app takes you set by set and '
                'times your rests.',
          ),
          (
            'Your week at a glance',
            'Tap a day to see its workout. Press and hold it, then drag, to '
                'move it to another day.',
          ),
          (
            'Change it any time',
            'In Plan you move or change workouts. In Progress you see your '
                'weights go up.',
          ),
        ];
}
