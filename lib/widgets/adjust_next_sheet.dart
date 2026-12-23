import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/progression.dart';
import 'package:gym_app/domain/units.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/bottom_sheet.dart';

/// Lets the lifter change the next sessions of this workout, per exercise,
/// without touching the routine. Returns how many changes were saved.
Future<int?> showAdjustNextSheet(
  BuildContext context, {
  required int routineId,
  required int workoutId,
  required DateTime day,
  required List<Exercise> exercises,
}) {
  return showAppBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _AdjustNextSheet(
      routineId: routineId,
      workoutId: workoutId,
      day: day,
      exercises: exercises,
    ),
  );
}

class _AdjustNextSheet extends ConsumerStatefulWidget {
  const _AdjustNextSheet({
    required this.routineId,
    required this.workoutId,
    required this.day,
    required this.exercises,
  });

  final int routineId;
  final int workoutId;
  final DateTime day;
  final List<Exercise> exercises;

  @override
  ConsumerState<_AdjustNextSheet> createState() => _AdjustNextSheetState();
}

class _AdjustNextSheetState extends ConsumerState<_AdjustNextSheet> {
  late final Map<Exercise, NextChange> _changes = {
    for (final exercise in widget.exercises) exercise: const NextChange(),
  };
  int _instances = 1;
  bool _saving = false;

  void _bump(Exercise exercise, NextChange delta) {
    setState(() => _changes[exercise] = _changes[exercise]! + delta);
  }

  Future<void> _save() async {
    final pending = [
      for (final entry in _changes.entries)
        if (!entry.value.isEmpty) entry,
    ];
    if (pending.isEmpty) {
      Navigator.pop(context, 0);
      return;
    }
    setState(() => _saving = true);
    await ref.mutate((repository) async {
      for (final entry in pending) {
        await repository.addNextAdjustment(
          routineId: widget.routineId,
          workoutId: widget.workoutId,
          exercise: entry.key,
          afterDay: widget.day,
          change: entry.value,
          instances: _instances,
        );
      }
    });
    if (mounted) {
      Navigator.pop(context, pending.length);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s.text('Adjust next time'),
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                s.text(
                  'Changes the next sessions of this workout. '
                  'The routine stays as it is.',
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              for (final exercise in widget.exercises) ...[
                Text(
                  s.exerciseName(exercise),
                  style: theme.textTheme.titleSmall,
                ),
                Wrap(
                  spacing: 4,
                  children: [
                    _Delta(
                      key: Key('adjust-kg-${exercise.storageKey}'),
                      label: s.weightLabel,
                      value: _changes[exercise]!.deltaKg,
                      weight: true,
                      onChanged: (up) {
                        final step = defaultIncrementKg(s.unit);
                        _bump(exercise, NextChange(deltaKg: up ? step : -step));
                      },
                    ),
                    _Delta(
                      key: Key('adjust-sets-${exercise.storageKey}'),
                      label: s.text('Sets').toLowerCase(),
                      value: _changes[exercise]!.deltaSets.toDouble(),
                      onChanged: (up) =>
                          _bump(exercise, NextChange(deltaSets: up ? 1 : -1)),
                    ),
                    _Delta(
                      key: Key('adjust-reps-${exercise.storageKey}'),
                      label: 'reps',
                      value: _changes[exercise]!.deltaReps.toDouble(),
                      onChanged: (up) =>
                          _bump(exercise, NextChange(deltaReps: up ? 1 : -1)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              Row(
                children: [
                  Expanded(child: Text(s.text('Sessions'))),
                  IconButton(
                    onPressed: _instances <= 1
                        ? null
                        : () => setState(() => _instances--),
                    icon: const Icon(Icons.remove),
                  ),
                  Text('$_instances', key: const Key('adjust-instances')),
                  IconButton(
                    key: const Key('adjust-instances-up'),
                    onPressed: () => setState(() => _instances++),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(s.text('Not now')),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    key: const Key('adjust-save'),
                    onPressed: _saving ? null : _save,
                    child: Text(s.text('Save')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Delta extends StatelessWidget {
  const _Delta({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.weight = false,
  });

  final String label;
  final double value;

  /// [value] is kilograms, shown in the user's unit.
  final bool weight;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = value == 0
        ? '±0 $label'
        : '${value > 0 ? '+' : ''}'
              '${weight ? context.s.weight(value) : context.s.number(value)} $label';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          visualDensity: VisualDensity.compact,
          onPressed: () => onChanged(false),
          icon: const Icon(Icons.remove_circle_outline),
        ),
        SizedBox(
          width: 72,
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: value == 0 ? FontWeight.w400 : FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          onPressed: () => onChanged(true),
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }
}
