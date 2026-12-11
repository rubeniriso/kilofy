import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gym_app/domain/progression.dart';
import 'package:gym_app/l10n/app_strings.dart';

/// Edits the RPE rules of a routine: the target RPE and how much weight or
/// how many reps each point away from it is worth.
class RpeSettingsDialog extends StatefulWidget {
  const RpeSettingsDialog({super.key, required this.initial});

  final RpeSettings initial;

  @override
  State<RpeSettingsDialog> createState() => _RpeSettingsDialogState();
}

class _RpeSettingsDialogState extends State<RpeSettingsDialog> {
  late double _target;
  late RpeAdjust _adjust;
  late final TextEditingController _kg;
  late int _reps;
  String? _error;

  @override
  void initState() {
    super.initState();
    _target = widget.initial.target;
    _adjust = widget.initial.adjust;
    _kg = TextEditingController(
      text: AppStringsScope.read(context).weight(widget.initial.kgPerPoint),
    );
    _reps = widget.initial.repsPerPoint < 1 ? 1 : widget.initial.repsPerPoint;
  }

  @override
  void dispose() {
    _kg.dispose();
    super.dispose();
  }

  void _save() {
    final kg = context.s.parseWeightText(_kg.text);
    if (_adjust == RpeAdjust.weight && kg == null) {
      setState(() => _error = 'Enter an amount.');
      return;
    }
    Navigator.pop(
      context,
      RpeSettings(
        target: _target,
        adjust: _adjust,
        kgPerPoint: kg ?? widget.initial.kgPerPoint,
        repsPerPoint: _reps,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(s.text('RPE progression')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${s.text('Target RPE')}: ${formatKg(_target)}',
              style: theme.textTheme.titleSmall,
            ),
            Slider(
              key: const Key('rpe-target'),
              value: _target,
              min: 5,
              max: 10,
              divisions: 10,
              label: formatKg(_target),
              onChanged: (value) => setState(() => _target = value),
            ),
            Text(
              s.text('Change per RPE point'),
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            SegmentedButton<RpeAdjust>(
              showSelectedIcon: false,
              segments: [
                for (final adjust in RpeAdjust.values)
                  ButtonSegment(
                    value: adjust,
                    label: Text(s.text(adjust.label)),
                  ),
              ],
              selected: {_adjust},
              onSelectionChanged: (selection) {
                setState(() => _adjust = selection.first);
              },
            ),
            const SizedBox(height: 12),
            if (_adjust == RpeAdjust.weight)
              TextField(
                key: const Key('rpe-kg'),
                controller: _kg,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                decoration: InputDecoration(
                  labelText: s.text('Kilograms per point'),
                  suffixText: context.s.weightLabel,
                ),
              )
            else
              Row(
                children: [
                  Expanded(child: Text(s.text('Reps per point'))),
                  IconButton(
                    onPressed: _reps <= 1
                        ? null
                        : () => setState(() => _reps--),
                    icon: const Icon(Icons.remove),
                  ),
                  Text('$_reps'),
                  IconButton(
                    onPressed: () => setState(() => _reps++),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            const SizedBox(height: 12),
            Text(
              s.text(
                'Under the target it goes up, over it goes down. '
                'Weights round to the exercise increment.',
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  s.text(_error!),
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.text('Cancel')),
        ),
        TextButton(
          key: const Key('rpe-save'),
          onPressed: _save,
          child: Text(s.text('Save')),
        ),
      ],
    );
  }
}
