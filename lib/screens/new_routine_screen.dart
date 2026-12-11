import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/program_templates.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/screens/stats_tabs.dart';

/// «Nueva rutina»: pick a program template. Weights start from the user's
/// records (estimated one-rep max) and can be changed.
class NewRoutineScreen extends ConsumerStatefulWidget {
  const NewRoutineScreen({super.key});

  @override
  ConsumerState<NewRoutineScreen> createState() => _NewRoutineScreenState();
}

class _NewRoutineScreenState extends ConsumerState<NewRoutineScreen> {
  ProgramTemplate? _selected;
  final _name = TextEditingController();
  final _weights = <Exercise, TextEditingController>{};
  var _days = 0;
  var _maxes = <Exercise, double>{};
  String? _error;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    try {
      final cards = await ref.read(allRecordsProvider.future);
      if (!mounted) {
        return;
      }
      setState(() {
        _maxes = {
          for (final card in cards)
            if (card.records.estimatedMax case final max?) card.exercise: max,
        };
      });
      if (_selected case final program?) {
        _prefill(program, onlyEmpty: true);
      }
    } on Object {
      // No records: the fields stay empty.
    }
  }

  @override
  void dispose() {
    _name.dispose();
    for (final controller in _weights.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _prefill(ProgramTemplate program, {bool onlyEmpty = false}) {
    final s = AppStringsScope.read(context);
    for (final lift in program.inputs) {
      final controller = _weights.putIfAbsent(lift, TextEditingController.new);
      if (onlyEmpty && controller.text.isNotEmpty) {
        continue;
      }
      final max = _maxes[lift];
      controller.text = max == null ? '' : s.weight(program.prefillFrom(max));
    }
  }

  void _select(ProgramTemplate program) {
    if (_selected == program) {
      return;
    }
    final s = AppStringsScope.read(context);
    setState(() {
      _selected = program;
      _error = null;
      _days = program.dayOptions.isEmpty ? 0 : program.dayOptions.first;
      _name.text = s.text(program.name);
      _prefill(program);
    });
  }

  Future<void> _submit() async {
    final program = _selected;
    if (program == null) {
      return;
    }
    final s = context.s;
    final weights = <Exercise, double>{};
    for (final lift in program.inputs) {
      final weight = s.parseWeightText(_weights[lift]?.text ?? '');
      if (weight == null) {
        setState(() => _error = 'Enter a weight for every exercise.');
        return;
      }
      weights[lift] = weight;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.mutate(
        (repository) => repository.createProgram(
          program,
          name: _name.text,
          weightsKg: weights,
          days: _days == 0 ? null : _days,
          translate: s.text,
        ),
      );
    } on ArgumentError catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _saving = false;
        _error = context.s.errorMessage(
          error,
          fallback: 'Could not create the routine.',
        );
      });
      return;
    }
    if (!mounted) {
      return;
    }
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = context.s;
    final selected = _selected;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(s.text('New routine'), style: theme.textTheme.headlineSmall),
        const SizedBox(height: 12),
        Text(
          s.text('Start from a template'),
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        _ProgramCard(
          key: const ValueKey('program-12-week'),
          title: s.text('12-week 5×5'),
          summary: s.text('3 days · A/B · beginner · adds 2.5 kg per session'),
          selected: false,
          onTap: () => context.push('/routines/new/template'),
        ),
        for (final program in ProgramTemplate.values) ...[
          const SizedBox(height: 10),
          _ProgramCard(
            key: ValueKey('program-${program.key}'),
            title: s.text(program.name),
            summary: s.text(program.summary),
            selected: selected == program,
            onTap: () => _select(program),
            child: selected == program ? _details(context, program) : null,
          ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(
            s.text(_error!),
            style: TextStyle(color: theme.colorScheme.error),
          ),
        ],
        const SizedBox(height: 16),
        FilledButton(
          key: const ValueKey('program-create'),
          onPressed: selected == null || _saving ? null : _submit,
          child: Text(
            selected == null
                ? s.text('Choose a template')
                : s.es
                ? 'Usar ${s.text(selected.name)}'
                : 'Use ${selected.name}',
          ),
        ),
      ],
    );
  }

  Widget _details(BuildContext context, ProgramTemplate program) {
    final s = context.s;
    final theme = Theme.of(context);
    final fromRecords = program.inputs.any(_maxes.containsKey);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('program-name'),
          controller: _name,
          decoration: InputDecoration(
            labelText: s.text('Name'),
            border: const OutlineInputBorder(),
            isDense: true,
          ),
        ),
        if (program.dayOptions.isNotEmpty) ...[
          const SizedBox(height: 12),
          SegmentedButton<int>(
            segments: [
              for (final days in program.dayOptions)
                ButtonSegment(
                  value: days,
                  label: Text(s.es ? '$days días' : '$days days'),
                ),
            ],
            selected: {_days},
            onSelectionChanged: (value) => setState(() => _days = value.first),
          ),
        ],
        const SizedBox(height: 12),
        Text(
          s.text(
            program.asksOneRepMax
                ? 'One-rep max of each lift'
                : 'Working weight of each lift',
          ),
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 2.6,
          children: [
            for (final lift in program.inputs)
              TextField(
                key: ValueKey('program-weight-${lift.storageKey}'),
                controller: _weights[lift],
                decoration: InputDecoration(
                  labelText: s.exerciseName(lift),
                  suffixText: s.weightLabel,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
              ),
          ],
        ),
        if (fromRecords) ...[
          const SizedBox(height: 8),
          Text(
            s.text('Filled in from your records. You can change them.'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ],
        if (!program.asksOneRepMax) ...[
          const SizedBox(height: 4),
          Text(
            s.text('The other lifts start from these weights.'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

class _ProgramCard extends StatelessWidget {
  const _ProgramCard({
    super.key,
    required this.title,
    required this.summary,
    required this.selected,
    required this.onTap,
    this.child,
  });

  final String title;
  final String summary;
  final bool selected;
  final VoidCallback onTap;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Material(
      color: selected ? scheme.secondaryContainer.withValues(alpha: 0.5) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                summary,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              ?child,
            ],
          ),
        ),
      ),
    );
  }
}
