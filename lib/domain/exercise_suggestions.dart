import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/program_templates.dart';

/// Workouts of the ready-made programs, as the exercises they put together.
final List<List<Exercise>> _knownWorkouts = [
  const [Exercise.squat, Exercise.benchPress, Exercise.barbellRow],
  const [Exercise.squat, Exercise.overheadPress, Exercise.deadlift],
  for (final program in ProgramTemplate.values)
    for (final workout
        in program.preview(program.daysPerWeek.first, _same).workouts)
      [for (final lift in workout.exercises) lift.exercise],
];

String _same(String english) => english;

/// Exercises that usually go with the ones a workout already has, best
/// first. An empty workout gets the main lifts. Empty when nothing is known
/// about [used], such as custom exercises alone.
List<Exercise> suggestExercises(Set<Exercise> used, {int limit = 3}) {
  if (used.isEmpty) {
    return Exercise.strongLifts.take(limit).toList();
  }
  final scores = <Exercise, int>{};
  for (final workout in _knownWorkouts) {
    final shared = workout.where(used.contains).length;
    if (shared == 0) {
      continue;
    }
    for (final exercise in workout) {
      if (!used.contains(exercise)) {
        // Two exercises in common say much more than one.
        scores.update(
          exercise,
          (score) => score + shared * shared,
          ifAbsent: () => shared * shared,
        );
      }
    }
  }
  // Ties keep the order of the programs, which put the big lifts first.
  final order = scores.keys.toList();
  final ranked = [...order]
    ..sort((a, b) {
      final byScore = scores[b]!.compareTo(scores[a]!);
      return byScore != 0
          ? byScore
          : order.indexOf(a).compareTo(order.indexOf(b));
    });
  return ranked.take(limit).toList();
}
