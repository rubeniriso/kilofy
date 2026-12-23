import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/progression.dart';
import 'package:gym_app/domain/units.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/exercise_picker.dart';
import 'package:gym_app/widgets/increment_picker.dart';
import 'package:gym_app/widgets/list_card.dart';

final _incrementsProvider =
    FutureProvider.family<
      List<({Exercise exercise, WeightIncrement? increment})>,
      int
    >((ref, routineId) async {
      ref.watch(dataRevisionProvider);
      final repository = await ref.watch(repositoryProvider.future);
      return repository.exerciseIncrements(routineId);
    });

final _currentRoutineIdProvider = FutureProvider<int?>((ref) async {
  ref.watch(dataRevisionProvider);
  final repository = await ref.watch(repositoryProvider.future);
  return repository.currentRoutineId();
});

/// Plates offered as chips in Mi gimnasio, in the user's unit.
const _plateChoicesKg = <double>[25, 20, 15, 10, 5, 2.5, 2, 1.25, 1, 0.5];
const _plateChoicesLb = <double>[55, 45, 35, 25, 10, 5, 2.5, 1.25];

/// More › Weights and progression: units, the bar and plates of the user's
/// gym, how much each lift goes up, and deloads.
class WeightsScreen extends ConsumerWidget {
  const WeightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final routineId = ref.watch(_currentRoutineIdProvider).value;
    final routine = routineId == null
        ? null
        : ref.watch(routineDetailsProvider(routineId)).value;
    final gym = ref.watch(gymSetupProvider).value;

    return ListView(
      key: const Key('weights-screen'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        SectionLabel(s.text('Units')),
        SegmentedButton<WeightUnit>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(
              value: WeightUnit.kg,
              label: Text('kg', key: Key('unit-kg')),
            ),
            ButtonSegment(
              value: WeightUnit.lb,
              label: Text('lb', key: Key('unit-lb')),
            ),
          ],
          selected: {s.unit},
          onSelectionChanged: (selection) =>
              _setUnit(ref, selection.first, gym),
        ),
        _Hint(s.text('Weights are saved in kg and shown in your unit.')),
        SectionLabel(s.text('My gym')),
        if (gym != null) _GymSection(gym: gym),
        if (routine != null) ...[
          SectionLabel(s.text('How much each exercise goes up')),
          _IncrementsSection(
            routineId: routine.id,
            fallback: routine.increment,
          ),
        ],
        if (routine != null &&
            routine.progressionMode == ProgressionMode.linearWeight) ...[
          SectionLabel(s.text('Deloads')),
          _DeloadSection(routineId: routine.id, settings: routine.deload),
        ],
      ],
    );
  }

  Future<void> _setUnit(WidgetRef ref, WeightUnit unit, GymSetup? gym) async {
    final controller = ref.read(weightUnitControllerProvider);
    final old = controller.unit;
    if (old == unit) {
      return;
    }
    controller.setUnit(unit);
    // Defaults of the old unit move to the new ones. Custom values stay.
    await ref.mutate((repository) async {
      await repository.switchDefaultIncrements(old, unit);
      if (gym != null && gym.sameAs(GymSetup.defaultsFor(old))) {
        await repository.setGymSetup(GymSetup.defaultsFor(unit));
      }
    });
  }
}

/// Small print under a card.
class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _DeloadSection extends ConsumerWidget {
  const _DeloadSection({required this.routineId, required this.settings});

  final int routineId;
  final DeloadSettings settings;

  Future<void> _save(WidgetRef ref, DeloadSettings next) {
    return ref.mutate(
      (repository) => repository.setDeloadSettings(routineId, next),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    return ListCard(
      children: [
        SwitchListTile(
          key: const Key('deload-enabled'),
          title: Text(s.text('Deload after a stall')),
          subtitle: Text(
            s.text(
              'If you miss the reps several sessions in a row at the same '
              'weight, the next one is lighter.',
            ),
          ),
          value: settings.enabled,
          onChanged: (value) => _save(
            ref,
            DeloadSettings(
              enabled: value,
              after: settings.after,
              percent: settings.percent,
            ),
          ),
        ),
        if (settings.enabled) ...[
          _StepperTile(
            keyName: 'deload-after',
            title: s.text('Failed sessions in a row'),
            value: '${settings.after}',
            onMinus: settings.after <= 1
                ? null
                : () => _save(
                    ref,
                    DeloadSettings(
                      after: settings.after - 1,
                      percent: settings.percent,
                    ),
                  ),
            onPlus: settings.after >= 10
                ? null
                : () => _save(
                    ref,
                    DeloadSettings(
                      after: settings.after + 1,
                      percent: settings.percent,
                    ),
                  ),
          ),
          _StepperTile(
            keyName: 'deload-percent',
            title: s.text('How much lighter'),
            value: '${s.number(settings.percent)} %',
            onMinus: settings.percent <= 5
                ? null
                : () => _save(
                    ref,
                    DeloadSettings(
                      after: settings.after,
                      percent: settings.percent - 5,
                    ),
                  ),
            onPlus: settings.percent >= 50
                ? null
                : () => _save(
                    ref,
                    DeloadSettings(
                      after: settings.after,
                      percent: settings.percent + 5,
                    ),
                  ),
          ),
        ],
      ],
    );
  }
}

class _StepperTile extends StatelessWidget {
  const _StepperTile({
    required this.keyName,
    required this.title,
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });

  final String keyName;
  final String title;
  final String value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            key: Key('$keyName-minus'),
            onPressed: onMinus,
            icon: const Icon(Icons.remove),
          ),
          Text(
            value,
            key: Key('$keyName-value'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          IconButton(
            key: Key('$keyName-plus'),
            onPressed: onPlus,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}

/// The routine's increment and the exercises that have their own. The rest
/// would only repeat the default, so they are one tap away.
class _IncrementsSection extends ConsumerWidget {
  const _IncrementsSection({required this.routineId, required this.fallback});

  final int routineId;
  final WeightIncrement fallback;

  Future<void> _editDefault(BuildContext context, WidgetRef ref) async {
    final picked = await showIncrementPicker(context, initial: fallback);
    final increment = picked?.increment;
    if (increment == null || !context.mounted) {
      return;
    }
    await ref.mutate(
      (repository) => repository.setIncrement(routineId, increment),
    );
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    Exercise exercise,
    WeightIncrement? current,
  ) async {
    final picked = await showIncrementPicker(
      context,
      title: context.s.exerciseName(exercise),
      initial: current ?? fallback,
      clearable: current != null,
    );
    if (picked == null || !context.mounted) {
      return;
    }
    await ref.mutate(
      (repository) => repository.setExerciseIncrement(
        routineId: routineId,
        exercise: exercise,
        increment: picked.increment,
      ),
    );
  }

  Future<void> _editOther(
    BuildContext context,
    WidgetRef ref,
    List<Exercise> exercises,
  ) async {
    final picked = await showExercisePicker(
      context,
      exercises,
      title: context.s.text('Change another exercise'),
    );
    if (picked != null && context.mounted) {
      await _edit(context, ref, picked, null);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final rows = ref.watch(_incrementsProvider(routineId)).value ?? const [];
    final others = [
      for (final row in rows)
        if (row.increment == null) row.exercise,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListCard(
          children: [
            ListRow(
              key: const Key('increment-default'),
              title: s.text('Default'),
              value: s.increment(fallback),
              onTap: () => _editDefault(context, ref),
            ),
            for (final row in rows)
              if (row.increment case final increment?)
                ListRow(
                  key: Key('increment-${row.exercise.storageKey}'),
                  title: s.exerciseName(row.exercise),
                  value: s.increment(increment),
                  onTap: () => _edit(context, ref, row.exercise, increment),
                ),
            if (others.isNotEmpty)
              TextButton.icon(
                key: const Key('increment-other'),
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  shape: const RoundedRectangleBorder(),
                ),
                onPressed: () => _editOther(context, ref, others),
                icon: const Icon(Icons.add),
                label: Text(s.text('Change another exercise')),
              ),
          ],
        ),
        _Hint(s.incrementsHint(fallback)),
      ],
    );
  }
}

class _GymSection extends ConsumerWidget {
  const _GymSection({required this.gym});

  final GymSetup gym;

  Future<void> _save(WidgetRef ref, GymSetup next) =>
      ref.mutate((repository) => repository.setGymSetup(next));

  Future<void> _editBar(BuildContext context, WidgetRef ref) async {
    final s = context.s;
    final controller = TextEditingController(text: s.weight(gym.barKg));
    final kg = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.text('Bar')),
        content: TextField(
          key: const Key('gym-bar-field'),
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
          ],
          decoration: InputDecoration(suffixText: s.weightLabel),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.text('Cancel')),
          ),
          TextButton(
            key: const Key('gym-bar-save'),
            onPressed: () =>
                Navigator.pop(context, s.parseWeightText(controller.text)),
            child: Text(s.text('Save')),
          ),
        ],
      ),
    );
    controller.dispose();
    if (kg != null) {
      await _save(ref, GymSetup(barKg: kg, platesKg: gym.platesKg));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final choices = [
      for (final value
          in s.unit == WeightUnit.lb ? _plateChoicesLb : _plateChoicesKg)
        unitToKg(value, s.unit),
    ];
    bool has(double kg) =>
        gym.platesKg.any((plate) => (plate - kg).abs() < 0.001);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListCard(
          children: [
            ListRow(
              key: const Key('gym-bar'),
              title: s.text('Bar'),
              value: s.weightWithUnit(gym.barKg),
              onTap: () => _editBar(context, ref),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.text('Plates (pairs)'),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final plate in choices)
                        FilterChip(
                          key: Key('gym-plate-${s.weight(plate)}'),
                          label: Text(s.weight(plate)),
                          selected: has(plate),
                          onSelected: (selected) {
                            final plates = [
                              for (final other in gym.platesKg)
                                if ((other - plate).abs() >= 0.001) other,
                              if (selected) plate,
                            ];
                            _save(
                              ref,
                              GymSetup(barKg: gym.barKg, platesKg: plates),
                            );
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        _Hint(s.text('The plate calculator uses this bar and these plates.')),
      ],
    );
  }
}
