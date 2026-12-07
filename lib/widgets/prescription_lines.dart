import 'package:flutter/material.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/l10n/app_strings.dart';

class PrescriptionLines extends StatelessWidget {
  const PrescriptionLines({super.key, required this.exercise});

  final PrescribedExercise exercise;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    if (exercise.exercise.kind == ExerciseKind.sprinting &&
        exercise.intervals.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var index = 0; index < exercise.intervals.length; index++)
            Text(s.sprintLine(exercise.intervals[index], index)),
        ],
      );
    }
    if (!exercise.adjusted) {
      return Text(s.prescription(exercise));
    }
    final color = Theme.of(context).colorScheme.tertiary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: Text(s.prescription(exercise))),
        const SizedBox(width: 6),
        Tooltip(
          message: s.text('Adjusted'),
          child: Icon(Icons.tune, size: 16, color: color),
        ),
      ],
    );
  }
}
