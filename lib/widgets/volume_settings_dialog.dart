import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gym_app/domain/progression.dart';
import 'package:gym_app/l10n/app_strings.dart';

/// Edits what linear volume adds: reps or sets, the step, and the top of
/// the rep range.
class VolumeSettingsDialog extends StatefulWidget {
  const VolumeSettingsDialog({super.key, required this.initial});

  final VolumeSettings initial;

  @override
  State<VolumeSettingsDialog> createState() => _VolumeSettingsDialogState();
}

class _VolumeSettingsDialogState extends State<VolumeSettingsDialog> {
  late VolumeTarget _target;
  late int _step;
  late final TextEditingController _top;
  String? _error;

  @override
  void initState() {
    super.initState();
    _target = widget.initial.target;
    _step = widget.initial.step < 1 ? 1 : widget.initial.step;
    _top = TextEditingController(text: widget.initial.maxReps?.toString());
  }

  @override
  void dispose() {
    _top.dispose();
    super.dispose();
  }

  void _save() {
    final text = _top.text.trim();
    final top = text.isEmpty ? null : int.tryParse(text);
    if (text.isNotEmpty && (top == null || top < 1)) {
      setState(() => _error = 'Enter the top of the rep range.');
      return;
    }
    Navigator.pop(
      context,
      VolumeSettings(target: _target, step: _step, maxReps: top),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return AlertDialog(
      title: Text(s.text('Volume progression')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SegmentedButton<VolumeTarget>(
            showSelectedIcon: false,
            segments: [
              for (final target in VolumeTarget.values)
                ButtonSegment(value: target, label: Text(s.text(target.label))),
            ],
            selected: {_target},
            onSelectionChanged: (selection) {
              setState(() => _target = selection.first);
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: Text(s.text('Step'))),
              IconButton(
                key: const Key('volume-step-down'),
                onPressed: _step <= 1 ? null : () => setState(() => _step--),
                icon: const Icon(Icons.remove),
              ),
              Text('+$_step'),
              IconButton(
                key: const Key('volume-step-up'),
                onPressed: () => setState(() => _step++),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          if (_target == VolumeTarget.reps)
            TextField(
              key: const Key('volume-max-reps'),
              controller: _top,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: s.text('Top of the rep range'),
                helperText: s.text('Optional'),
              ),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                s.text(_error!),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.text('Cancel')),
        ),
        TextButton(
          key: const Key('volume-save'),
          onPressed: _save,
          child: Text(s.text('Save')),
        ),
      ],
    );
  }
}
