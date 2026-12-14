import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/progression.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/widgets/load_mode.dart';

/// Edits one planned set: weight, reps or a rep range, and whether it is a
/// warm-up. Returns null when cancelled.
Future<PlannedSet?> editPlannedSet(
  BuildContext context,
  PlannedSet set, {
  bool bodyweight = false,
  bool timed = false,
}) {
  return showDialog<PlannedSet>(
    context: context,
    builder: (context) =>
        _PlannedSetDialog(set: set, bodyweight: bodyweight, timed: timed),
  );
}

class _PlannedSetDialog extends StatefulWidget {
  const _PlannedSetDialog({
    required this.set,
    this.bodyweight = false,
    this.timed = false,
  });

  final PlannedSet set;

  /// Held for time: the reps field is seconds and there is no range.
  final bool timed;

  /// The weight is ballast or assistance. See [LoadModeSelector].
  final bool bodyweight;

  @override
  State<_PlannedSetDialog> createState() => _PlannedSetDialogState();
}

class _PlannedSetDialogState extends State<_PlannedSetDialog> {
  late final TextEditingController _weight;
  late final TextEditingController _reps;
  late final TextEditingController _repsMax;
  late bool _range;
  late bool _warmup;
  late bool _drop;
  late final TextEditingController _percent;
  late LoadMode _load;
  String? _error;

  @override
  void initState() {
    super.initState();
    final set = widget.set;
    _weight = TextEditingController(
      text: set.weightKg == null
          ? ''
          : AppStringsScope.read(context).weight(set.weightKg!.abs()),
    );
    _reps = TextEditingController(text: '${set.reps}');
    _range = set.isRange && !widget.timed;
    _repsMax = TextEditingController(text: '${set.topReps}');
    _warmup = set.warmup;
    _drop = set.drop;
    _percent = TextEditingController(
      text: set.dropPercent == null ? '' : formatKg(set.dropPercent!),
    );
    _load = widget.bodyweight
        ? LoadMode.of(set.weightKg ?? 0)
        : LoadMode.weighted;
  }

  @override
  void dispose() {
    _weight.dispose();
    _reps.dispose();
    _repsMax.dispose();
    _percent.dispose();
    super.dispose();
  }

  void _submit() {
    final typed = _load == LoadMode.bodyOnly
        ? 0.0
        : context.s.parseWeightText(_weight.text);
    final weight = typed == null ? null : typed * _load.sign;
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
    final percent = double.tryParse(_percent.text.trim().replaceAll(',', '.'));
    Navigator.pop(
      context,
      PlannedSet(
        reps: reps,
        repsMax: _range && !_drop ? repsMax : null,
        weightKg: weight,
        warmup: _warmup && !_drop,
        drop: _drop,
        dropPercent: _drop && percent != null && percent > 0 ? percent : null,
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
            if (widget.bodyweight) ...[
              LoadModeSelector(
                mode: _load,
                onChanged: (mode) => setState(() => _load = mode),
              ),
              const SizedBox(height: 12),
            ],
            if (_load != LoadMode.bodyOnly)
              TextField(
                key: const Key('planned-set-weight'),
                controller: _weight,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: !widget.bodyweight
                      ? s.weightFieldLabel
                      : s.loadFieldLabel(
                          _load == LoadMode.assisted ? 'Assistance' : 'Ballast',
                        ),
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
                      labelText: widget.timed
                          ? s.text('Seconds')
                          : _range
                          ? s.text('Min reps')
                          : s.text('Reps'),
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
            if (!widget.timed)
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
              onChanged: (value) => setState(() {
                _warmup = value;
                if (value) {
                  _drop = false;
                }
              }),
            ),
            SwitchListTile(
              key: const Key('planned-set-drop'),
              contentPadding: EdgeInsets.zero,
              title: Text(s.text('Drop set')),
              subtitle: Text(s.text('Straight after the set, no rest.')),
              value: _drop,
              onChanged: (value) => setState(() {
                _drop = value;
                if (value) {
                  _warmup = false;
                }
              }),
            ),
            if (_drop)
              TextField(
                key: const Key('planned-set-drop-percent'),
                controller: _percent,
                decoration: InputDecoration(
                  labelText: s.text('% of the set before'),
                  helperText: s.text('Optional'),
                  border: const OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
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
