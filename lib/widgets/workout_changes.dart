import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gym_app/domain/day_plan.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/units.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/widgets/bottom_sheet.dart';

/// Kind of set added during a workout.
enum AddedSetKind { work, warmup, drop }

/// Asks which kind of set to add to [exercise]. Null if dismissed.
Future<AddedSetKind?> askSetKind(BuildContext context, Exercise exercise) {
  return showAppBottomSheet<AddedSetKind>(
    context: context,
    builder: (context) {
      final s = context.s;
      return SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                '${s.text('Add set')} · ${s.exerciseName(exercise)}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            ListTile(
              key: const Key('add-set-work'),
              leading: const Icon(Icons.fitness_center),
              title: Text(s.text('Work set')),
              subtitle: Text(s.text('After the last set, like it.')),
              onTap: () => Navigator.pop(context, AddedSetKind.work),
            ),
            ListTile(
              key: const Key('add-set-drop'),
              leading: const Icon(Icons.south),
              title: Text(s.text('Drop set')),
              subtitle: Text(s.text('Straight after the set, no rest.')),
              onTap: () => Navigator.pop(context, AddedSetKind.drop),
            ),
            ListTile(
              key: const Key('add-set-warmup'),
              leading: const Icon(Icons.local_fire_department_outlined),
              title: Text(s.text('Warm-up')),
              subtitle: Text(s.text('Before the work sets.')),
              onTap: () => Navigator.pop(context, AddedSetKind.warmup),
            ),
            const SizedBox(height: 12),
          ],
        ),
      );
    },
  );
}

/// Asks whether a swap is for today only or for the routine too. Returns
/// null if cancelled, else whether to save it in the routine.
Future<bool?> confirmSwap(BuildContext context, Exercise from, Exercise to) {
  var toRoutine = false;
  return showDialog<bool>(
    context: context,
    builder: (context) {
      final s = context.s;
      return StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(s.text('Swap exercise')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${s.exerciseName(from)} → ${s.exerciseName(to)}'),
              const SizedBox(height: 8),
              CheckboxListTile(
                key: const Key('swap-to-routine'),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: toRoutine,
                onChanged: (value) => setState(() => toRoutine = value!),
                title: Text(s.text('Save in the routine from now on')),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(s.text('Cancel')),
            ),
            FilledButton(
              key: const Key('swap-confirm'),
              onPressed: () => Navigator.pop(context, toRoutine),
              child: Text(s.text('Swap')),
            ),
          ],
        ),
      );
    },
  );
}

/// What the lifter set for an exercise added during the workout.
typedef AddedExercise = ({
  int sets,
  int reps,
  double weightKg,
  bool atEnd,
  bool toRoutine,
});

/// Asks sets, reps and starting weight for [exercise], where it goes and
/// whether the routine gets it too. [weightKg] is the suggestion. With
/// [askPlace] false it always goes at the end.
Future<AddedExercise?> askNewExercise(
  BuildContext context,
  Exercise exercise, {
  double weightKg = 0,
  bool askPlace = true,
}) {
  return showAppBottomSheet<AddedExercise>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _NewExerciseSheet(
      exercise: exercise,
      weightKg: weightKg,
      askPlace: askPlace,
    ),
  );
}

class _NewExerciseSheet extends StatefulWidget {
  const _NewExerciseSheet({
    required this.exercise,
    required this.weightKg,
    required this.askPlace,
  });

  final Exercise exercise;
  final double weightKg;
  final bool askPlace;

  @override
  State<_NewExerciseSheet> createState() => _NewExerciseSheetState();
}

class _NewExerciseSheetState extends State<_NewExerciseSheet> {
  var _sets = 3;
  var _reps = 10;
  late final TextEditingController _weight;
  late final WeightUnit _unit;
  var _atEnd = false;
  var _toRoutine = false;

  @override
  void initState() {
    super.initState();
    _unit = AppStringsScope.read(context).unit;
    _weight = TextEditingController(
      text: AppStringsScope.read(context).weight(widget.weightKg),
    );
  }

  @override
  void dispose() {
    _weight.dispose();
    super.dispose();
  }

  Widget _counter(String label, String key, int value, ValueChanged<int> set) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.titleMedium),
        ),
        IconButton.filledTonal(
          key: Key('new-exercise-$key-minus'),
          onPressed: value > 1 ? () => set(value - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        SizedBox(
          width: 48,
          child: Text(
            '$value',
            key: Key('new-exercise-$key'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        IconButton.filledTonal(
          key: Key('new-exercise-$key-plus'),
          onPressed: () => set(value + 1),
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.exerciseName(widget.exercise),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _counter(
              s.text('Sets'),
              'sets',
              _sets,
              (v) => setState(() => _sets = v),
            ),
            const SizedBox(height: 8),
            _counter(
              s.text(widget.exercise.timed ? 'Seconds' : 'Reps'),
              'reps',
              _reps,
              (v) => setState(() => _reps = v),
            ),
            if (!widget.exercise.isBodyweight) ...[
              const SizedBox(height: 16),
              TextField(
                key: const Key('new-exercise-weight'),
                controller: _weight,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  labelText: s.weightFieldLabel,
                  border: const OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
              ),
            ],
            if (widget.askPlace) ...[
              const SizedBox(height: 16),
              SegmentedButton<bool>(
                key: const Key('new-exercise-place'),
                segments: [
                  ButtonSegment(
                    value: false,
                    label: Text(s.text('Next')),
                    icon: const Icon(Icons.low_priority),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text(s.text('At the end')),
                    icon: const Icon(Icons.vertical_align_bottom),
                  ),
                ],
                selected: {_atEnd},
                onSelectionChanged: (value) =>
                    setState(() => _atEnd = value.single),
              ),
            ],
            const SizedBox(height: 8),
            CheckboxListTile(
              key: const Key('new-exercise-to-routine'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _toRoutine,
              onChanged: (value) => setState(() => _toRoutine = value!),
              title: Text(s.text('Save in the routine from now on')),
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('new-exercise-save'),
              onPressed: () {
                final weight = widget.exercise.isBodyweight
                    ? 0.0
                    : parseWeight(_weight.text, _unit) ?? 0.0;
                Navigator.pop(context, (
                  sets: _sets,
                  reps: _reps,
                  weightKg: weight,
                  atEnd: _atEnd,
                  toRoutine: _toRoutine,
                ));
              },
              child: Text(s.text('Add exercise')),
            ),
          ],
        ),
      ),
    );
  }
}

/// Asks whether to remove a set, after showing which. True to remove.
Future<bool> confirmRemoveSet(BuildContext context, String which) async {
  final s = context.s;
  final sure = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(s.text('Remove this set?')),
      content: Text(which),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(s.text('Cancel')),
        ),
        TextButton(
          key: const Key('remove-set-confirm'),
          onPressed: () => Navigator.pop(context, true),
          child: Text(s.text('Remove')),
        ),
      ],
    ),
  );
  return sure ?? false;
}

/// How a done work set becomes a warm-up.
enum WarmupChoice { keepWorkSets, fewerWorkSets }

/// Asks whether turning a done work set into a warm-up keeps [workSets]
/// work sets (adding one at the end) or leaves one fewer.
Future<WarmupChoice?> askWarmupChoice(BuildContext context, int workSets) {
  return showAppBottomSheet<WarmupChoice>(
    context: context,
    builder: (context) {
      final s = context.s;
      return SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                s.text('Make it a warm-up'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            ListTile(
              key: const Key('warmup-keep-sets'),
              leading: const Icon(Icons.add_circle_outline),
              title: Text(s.keepWorkSets(workSets)),
              subtitle: Text(s.text('Adds a work set at the end.')),
              onTap: () => Navigator.pop(context, WarmupChoice.keepWorkSets),
            ),
            ListTile(
              key: const Key('warmup-fewer-sets'),
              leading: const Icon(Icons.remove_circle_outline),
              title: Text(s.stayWithWorkSets(workSets - 1)),
              onTap: () => Navigator.pop(context, WarmupChoice.fewerWorkSets),
            ),
            const SizedBox(height: 12),
          ],
        ),
      );
    },
  );
}

/// The changes made to a day's workout, newest first. Tapping one undoes
/// it and everything after it. Returns the change picked.
Future<DayChange?> showDayHistory(
  BuildContext context,
  List<DayChange> changes,
) {
  return showAppBottomSheet<DayChange>(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      final s = context.s;
      final theme = Theme.of(context);
      return SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 4),
                child: Text(
                  s.text('Changes today'),
                  style: theme.textTheme.titleLarge,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Text(
                  s.text(
                    changes.isEmpty
                        ? 'Nothing to undo yet.'
                        : 'Tap a change to undo it and everything after it.',
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final (index, change) in changes.indexed)
                      ListTile(
                        key: Key('day-change-$index'),
                        leading: const Icon(Icons.undo),
                        title: Text(s.text(change.label)),
                        subtitle: change.detail.isEmpty
                            ? null
                            : Text(
                                s.exerciseName(
                                  Exercise.fromStorage(change.detail),
                                ),
                              ),
                        trailing: Text(
                          '${change.at.hour.toString().padLeft(2, '0')}:'
                          '${change.at.minute.toString().padLeft(2, '0')}',
                        ),
                        onTap: () => Navigator.pop(context, change),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      );
    },
  );
}
