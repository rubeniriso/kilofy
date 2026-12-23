import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/database_view.dart';
import 'package:gym_app/widgets/exercise_aids.dart';
import 'package:gym_app/widgets/exercise_creator.dart';
import 'package:gym_app/widgets/filter_menu.dart';
import 'package:gym_app/widgets/list_card.dart';
import 'package:gym_app/widgets/screen_bar.dart';

class ExercisesScreen extends ConsumerStatefulWidget {
  const ExercisesScreen({super.key});

  @override
  ConsumerState<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends ConsumerState<ExercisesScreen> {
  MuscleGroup? _group;
  Equipment? _equipment;

  bool _matches(Exercise exercise) {
    if (_group != null && exercise.muscleGroup != _group) {
      return false;
    }
    if (_equipment != null && exercise.equipment != _equipment) {
      return false;
    }
    return true;
  }

  Future<void> _create() async {
    final draft = await showExerciseCreator(
      context,
      initialGroup: _group,
      initialEquipment: _equipment,
    );
    if (draft == null || !mounted) {
      return;
    }
    try {
      await ref.mutate(
        (repository) => repository.createExercise(
          name: draft.name,
          muscleGroup: draft.muscleGroup,
          equipment: draft.equipment,
          kind: draft.kind,
        ),
      );
    } on ArgumentError catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.s.text(messageFor(error)))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(exerciseCatalogProvider);
    final list = DatabaseView(
      value: catalog,
      builder: (context, exercises) {
        final theme = Theme.of(context);
        final s = context.s;
        final filtered = [
          for (final exercise in exercises)
            if (_matches(exercise)) exercise,
        ];
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilterMenu<MuscleGroup?>(
                  key: const Key('filter-muscle'),
                  name: 'muscle',
                  options: [
                    (null, s.text('Muscle: all')),
                    for (final group in MuscleGroup.values)
                      (group, s.muscleGroup(group)),
                  ],
                  value: _group,
                  onChanged: (value) => setState(() => _group = value),
                ),
                FilterMenu<Equipment?>(
                  key: const Key('filter-equipment'),
                  name: 'equipment',
                  options: [
                    (null, s.text('Equipment: all')),
                    for (final equipment in Equipment.values)
                      (equipment, s.equipment(equipment)),
                  ],
                  value: _equipment,
                  onChanged: (value) => setState(() => _equipment = value),
                ),
              ],
            ),
            if (filtered.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 32),
                child: Text(
                  s.text(
                    _equipment == null
                        ? 'No exercises in this group.'
                        : 'No exercises match.',
                  ),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              ..._rows(filtered),
          ],
        );
      },
    );
    return Column(
      children: [
        ScreenBar(
          title: context.s.text('Exercises'),
          actions: [
            IconButton(
              key: const Key('catalog-create-exercise'),
              tooltip: context.s.text('Add exercise'),
              onPressed: _create,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        Expanded(child: list),
      ],
    );
  }

  List<Widget> _rows(List<Exercise> exercises) => [
    for (final group in MuscleGroup.values)
      if ([
            for (final exercise in exercises)
              if (exercise.muscleGroup == group) exercise,
          ]
          case final items when items.isNotEmpty) ...[
        SectionLabel(context.s.muscleGroup(group)),
        ListCard(
          children: [
            for (final exercise in items)
              ListRow(
                key: Key('exercise-${exercise.storageKey}'),
                title: context.s.exerciseName(exercise),
                value: context.s.equipment(exercise.equipment),
                detail: true,
                onTap: () => openExerciseHistory(context, exercise),
              ),
          ],
        ),
      ],
  ];
}
