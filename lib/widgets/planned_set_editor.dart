import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/l10n/app_strings.dart';

/// Edits one planned set: weight, reps or a rep range, and whether it is a
/// warm-up. Returns null when cancelled.
Future<PlannedSet?> editPlannedSet(BuildContext context, PlannedSet set) {
  return showDialog<PlannedSet>(
    context: context,
    builder: (context) => _PlannedSetDialog(set: set),
  );
}

class _PlannedSetDialog extends StatefulWidget {
  const _PlannedSetDialog({required this.set});

  final PlannedSet set;

  @override
  State<_PlannedSetDialog> createState() => _PlannedSetDialogState();
}

class _PlannedSetDialogState extends State<_PlannedSetDialog> {
  late final TextEditingController _weight;
  late final TextEditingController _reps;
  late final TextEditingController _repsMax;
  late bool _range;
  late bool _warmup;
  String? _error;

  @override
  void initState() {
    super.initState();
    final set = widget.set;
    _weight = TextEditingController(
      text: set.weightKg == null
          ? ''
          : AppStringsScope.read(context).weight(set.weightKg!),
    );
    _reps = TextEditingController(text: '${set.reps}');
    _range = set.isRange;
    _repsMax = TextEditingController(text: '${set.topReps}');
    _warmup = set.warmup;
  }

  @override
  void dispose() {
    _weight.dispose();
    _reps.dispose();
    _repsMax.dispose();
    super.dispose();
  }

  void _submit() {
    final weight = context.s.parseWeightText(_weight.text);
    final reps = int.tryParse(_reps.text.trim());
    final repsMax = int.tryParse(_repsMax.text.trim());
    if (weight == null) {
      setState(() => _error = 'Enter a weight.');
      return;
    }
    if (reps == null || reps < 1) {
      setState(() => _error = 'Enter reps.');
      return;
    }
    if (_range && (repsMax == null || repsMax <= reps)) {
      setState(() => _error = 'Max reps must be above min reps.');
      return;
    }
    Navigator.pop(
      context,
      PlannedSet(
        reps: reps,
        repsMax: _range ? repsMax : null,
        weightKg: weight,
        warmup: _warmup,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final digits = [FilteringTextInputFormatter.digitsOnly];
    return AlertDialog(
      title: Text(s.text('Edit set')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('planned-set-weight'),
              controller: _weight,
              autofocus: true,
              decoration: InputDecoration(
                labelText: s.weightFieldLabel,
                border: const OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('planned-set-reps'),
                    controller: _reps,
                    decoration: InputDecoration(
                      labelText: _range ? s.text('Min reps') : s.text('Reps'),
                      border: const OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: digits,
                  ),
                ),
                if (_range) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      key: const Key('planned-set-reps-max'),
                      controller: _repsMax,
                      decoration: InputDecoration(
                        labelText: s.text('Max reps'),
                        border: const OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: digits,
                    ),
                  ),
                ],
              ],
            ),
            SwitchListTile(
              key: const Key('planned-set-range'),
              contentPadding: EdgeInsets.zero,
              title: Text(s.text('Rep range')),
              value: _range,
              onChanged: (value) => setState(() {
                _range = value;
                final reps = int.tryParse(_reps.text.trim()) ?? 1;
                final top = int.tryParse(_repsMax.text.trim()) ?? reps;
                if (value && top <= reps) {
                  _repsMax.text = '${reps + 2}';
                }
              }),
            ),
            SwitchListTile(
              key: const Key('planned-set-warmup'),
              contentPadding: EdgeInsets.zero,
              title: Text(s.text('Warm-up set')),
              value: _warmup,
              onChanged: (value) => setState(() => _warmup = value),
            ),
            if (_error != null)
              Text(
                s.text(_error!),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.text('Cancel')),
        ),
        TextButton(onPressed: _submit, child: Text(s.text('Save'))),
      ],
    );
  }
}
