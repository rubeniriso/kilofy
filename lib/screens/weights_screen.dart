import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/progression.dart';
import 'package:gym_app/domain/units.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/increment_picker.dart';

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

/// Drawer › Weights and progression: units, deloads, per-lift increments and
/// the bar and plates of the user's gym.
class WeightsScreen extends ConsumerWidget {
  const WeightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final theme = Theme.of(context);
    final routineId = ref.watch(_currentRoutineIdProvider).value;
    final routine = routineId == null
        ? null
        : ref.watch(routineDetailsProvider(routineId)).value;
    final gym = ref.watch(gymSetupProvider).value;

    Widget header(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );

    return ListView(
      key: const Key('weights-screen'),
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        header(s.text('Units')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SegmentedButton<WeightUnit>(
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
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(
            s.text('Weights are saved in kg and shown in your unit.'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        if (routine != null &&
            routine.progressionMode == ProgressionMode.linearWeight) ...[
          header(s.text('Deloads')),
          _DeloadSection(routineId: routine.id, settings: routine.deload),
        ],
        if (routine != null) ...[
          header(s.text('Increments per exercise')),
          _IncrementsSection(
            routineId: routine.id,
            fallback: routine.increment,
          ),
        ],
        header(s.text('My gym')),
        if (gym != null) _GymSection(gym: gym),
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
    return Column(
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

class _IncrementsSection extends ConsumerWidget {
  const _IncrementsSection({required this.routineId, required this.fallback});

  final int routineId;
  final WeightIncrement fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final rows = ref.watch(_incrementsProvider(routineId)).value ?? const [];
    if (rows.isEmpty) {
      return ListTile(title: Text(s.text('No exercises yet')));
    }
    return Column(
      children: [
        for (final row in rows)
          ListTile(
            key: Key('increment-${row.exercise.storageKey}'),
            title: Text(s.exerciseName(row.exercise)),
            trailing: Text(
              row.increment == null
                  ? '${s.increment(fallback)} · ${s.text('default')}'
                  : s.increment(row.increment!),
            ),
            onTap: () async {
              final picked = await showIncrementPicker(
                context,
                title: s.exerciseName(row.exercise),
                initial: row.increment ?? fallback,
                clearable: true,
              );
              if (picked == null) {
                return;
              }
              await ref.mutate(
                (repository) => repository.setExerciseIncrement(
                  routineId: routineId,
                  exercise: row.exercise,
                  increment: picked.increment,
                ),
              );
            },
          ),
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
        ListTile(
          key: const Key('gym-bar'),
          title: Text(s.text('Bar')),
          trailing: Text(s.weightWithUnit(gym.barKg)),
          onTap: () => _editBar(context, ref),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Text(
            s.text('Plates (pairs)'),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Wrap(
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
                    _save(ref, GymSetup(barKg: gym.barKg, platesKg: plates));
                  },
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(
            s.text('The plate calculator uses this bar and these plates.'),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
