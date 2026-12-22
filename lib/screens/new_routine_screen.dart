import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/program_templates.dart';
import 'package:gym_app/domain/template_file.dart';
import 'package:gym_app/domain/units.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/l10n/start_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/screens/routines_screen.dart';
import 'package:gym_app/screens/stats_tabs.dart';
import 'package:gym_app/widgets/home_today.dart';
import 'package:gym_app/widgets/plan_day_card.dart';
import 'package:gym_app/widgets/ui.dart';

/// «Nueva rutina» in three steps: days and template, weights, and the week.
/// Weights start from the user's records (estimated one-rep max).
class NewRoutineScreen extends ConsumerStatefulWidget {
  const NewRoutineScreen({super.key});

  @override
  ConsumerState<NewRoutineScreen> createState() => _NewRoutineScreenState();
}

class _NewRoutineScreenState extends ConsumerState<NewRoutineScreen> {
  static const _dayChoices = [3, 4, 6];

  /// Best starting point first.
  static const _programs = [
    ProgramTemplate.fullBody,
    ProgramTemplate.upperLower,
    ProgramTemplate.pushPullLegs,
    ProgramTemplate.fiveThreeOne,
  ];

  var _step = 0;
  var _days = 3;
  var _selected = ProgramTemplate.fullBody;
  final _name = TextEditingController();
  final _weights = <Exercise, TextEditingController>{};
  var _maxes = <Exercise, double>{};

  /// Workout of each day, Monday first. Null rests.
  var _week = <String?>[];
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
        if (_step > 0) {
          _prefill(onlyEmpty: true);
        }
      });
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

  List<ProgramTemplate> get _fitting => [
    for (final program in _programs)
      if (program.daysPerWeek.contains(_days)) program,
  ];

  void _prefill({bool onlyEmpty = false}) {
    final s = AppStringsScope.read(context);
    for (final lift in _selected.inputs) {
      final controller = _weights.putIfAbsent(lift, TextEditingController.new);
      if (onlyEmpty && controller.text.isNotEmpty) {
        continue;
      }
      final max = _maxes[lift];
      controller.text = max == null ? '' : s.weight(_selected.prefillFrom(max));
    }
  }

  void _pickDays(int days) {
    if (days == _days) {
      return;
    }
    setState(() {
      _days = days;
      if (!_selected.daysPerWeek.contains(days)) {
        _selected = _fitting.first;
      }
    });
  }

  /// What the weights and the week on screen were filled in for.
  (ProgramTemplate, int)? _filled;

  void _toWeights() {
    final s = AppStringsScope.read(context);
    setState(() {
      if (_filled != (_selected, _days)) {
        // Going back and forth keeps what was typed for the same template.
        if (_filled?.$1 != _selected) {
          _prefill();
          _name.text = s.text(_selected.name);
        }
        _week = [
          for (final day in _selected.preview(_days, s.text).weekdays)
            day.workoutName,
        ];
        _filled = (_selected, _days);
      }
      _error = null;
      _step = 1;
    });
  }

  Map<Exercise, double>? _readWeights() {
    final s = AppStringsScope.read(context);
    final weights = <Exercise, double>{};
    for (final lift in _selected.inputs) {
      final weight = s.parseWeightText(_weights[lift]?.text ?? '');
      if (weight == null) {
        return null;
      }
      weights[lift] = weight;
    }
    return weights;
  }

  void _toWeek() {
    if (_readWeights() == null) {
      setState(() => _error = 'Enter a weight for every exercise.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      _step = 2;
    });
  }

  void _back() {
    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      _step -= 1;
    });
  }

  double get _barKg =>
      ref.read(gymSetupProvider).value?.barKg ?? GymSetup.kilograms.barKg;

  void _nudge(Exercise lift, int direction) {
    final s = AppStringsScope.read(context);
    final step = s.unit == WeightUnit.lb ? unitToKg(5, WeightUnit.lb) : 2.5;
    final current = s.parseWeightText(_weights[lift]!.text);
    final next = current == null ? _barKg : current + direction * step;
    setState(() {
      _error = null;
      _weights[lift]!.text = s.weight(next < 0 ? 0 : next);
    });
  }

  void _useBar() {
    final s = AppStringsScope.read(context);
    setState(() {
      _error = null;
      for (final lift in _selected.inputs) {
        _weights[lift]!.text = s.weight(_barKg);
      }
    });
  }

  Future<void> _submit() async {
    final s = context.s;
    final weights = _readWeights();
    if (weights == null) {
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.mutate(
        (repository) => repository.createProgram(
          _selected,
          name: _name.text,
          weightsKg: weights,
          days: _days,
          weekdays: [
            for (final (index, workout) in _week.indexed)
              TemplateWeekday(
                weekday: index + 1,
                isRest: workout == null,
                workoutName: workout,
              ),
          ],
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
    // Keeps the bar weight loaded for «I don't know my weights».
    ref.watch(gymSetupProvider);
    final s = context.s;
    final theme = Theme.of(context);
    final (title, hint, content) = switch (_step) {
      0 => (s.howManyDays(), s.howManyDaysHint(), _daysStep(context)),
      1 => (
        s.howMuchWeight(),
        _selected.asksOneRepMax ? s.oneRepMaxHint() : s.workingWeightHint(),
        _weightsStep(context),
      ),
      _ => (s.weekLooksLike(), s.dragToMove(), _weekStep(context)),
    };
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _back();
        }
      },
      child: Column(
        children: [
          Expanded(
            child: ListView(
              key: ValueKey('new-routine-step-$_step'),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              children: [
                _StepBar(step: _step + 1, total: 3),
                const SizedBox(height: 16),
                Text(title, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 6),
                Text(
                  hint,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                ...content,
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      s.text(_error!),
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
                FilledButton(
                  key: ValueKey(_step == 2 ? 'program-create' : 'program-next'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: switch (_step) {
                    0 => _toWeights,
                    1 => _toWeek,
                    _ => _saving ? null : _submit,
                  },
                  child: Text(switch (_step) {
                    0 => s.continueWith(s.text(_selected.name)),
                    1 => s.keepGoing(),
                    _ => s.createRoutine(),
                  }, textAlign: TextAlign.center),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _daysStep(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    return [
      SegmentedButton<int>(
        key: const Key('program-days'),
        showSelectedIcon: false,
        segments: [
          for (final days in _dayChoices)
            ButtonSegment(value: days, label: Text(s.dayCount(days))),
        ],
        selected: {_days},
        onSelectionChanged: (value) => _pickDays(value.first),
      ),
      const SizedBox(height: 20),
      Text(
        s.templatesFor(_days),
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      for (final (index, program) in _fitting.indexed) ...[
        const SizedBox(height: 10),
        _ProgramCard(
          key: ValueKey('program-${program.key}'),
          title: s.text(program.name),
          summary: s.text(program.summary),
          badge: index == 0 && _days < 6 ? s.goodStart() : null,
          selected: _selected == program,
          onTap: () => setState(() => _selected = program),
          child: _WeekPreview(
            workouts: [
              for (final day in program.preview(_days, s.text).weekdays)
                day.workoutName,
            ],
          ),
        ),
      ],
      if (_days == 3) ...[
        const SizedBox(height: 10),
        _ProgramCard(
          key: const ValueKey('program-12-week'),
          title: s.text('12-week 5×5'),
          summary: s.text('3 days · A/B · beginner · adds 2.5 kg per session'),
          selected: false,
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/routines/new/template'),
        ),
      ],
      const SizedBox(height: 10),
      _ProgramCard(
        key: const ValueKey('program-empty'),
        title: s.fromScratch(),
        summary: s.fromScratchHint(),
        selected: false,
        trailing: const Icon(Icons.chevron_right),
        onTap: () => createEmptyRoutine(context, ref),
      ),
    ];
  }

  List<Widget> _weightsStep(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return [
      if (_selected.inputs.any(_maxes.containsKey)) ...[
        Text(
          s.text('Filled in from your records. You can change them.'),
          style: theme.textTheme.bodyMedium?.copyWith(color: scheme.primary),
        ),
        const SizedBox(height: 12),
      ],
      for (final lift in _selected.inputs) ...[
        _WeightRow(
          lift: lift,
          controller: _weights[lift]!,
          onNudge: (direction) => _nudge(lift, direction),
        ),
        const SizedBox(height: 10),
      ],
      // The empty bar says nothing about a one-rep max.
      if (!_selected.asksOneRepMax) ...[
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          decoration: BoxDecoration(
            color: scheme.secondaryContainer.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(s.unknownWeights(), style: theme.textTheme.titleSmall),
              const SizedBox(height: 2),
              Text(s.unknownWeightsHint(s.weightWithUnit(_barKg))),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  key: const Key('program-use-bar'),
                  onPressed: _useBar,
                  child: Text(s.useBar()),
                ),
              ),
            ],
          ),
        ),
      ],
      const SizedBox(height: 14),
      Text(
        s.noNeedToBeExact(),
        style: theme.textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
    ];
  }

  List<Widget> _weekStep(BuildContext context) {
    final s = context.s;
    final preview = _selected.preview(_days, s.text);
    final lifts = {
      for (final workout in preview.workouts)
        workout.name: [
          for (final lift in workout.exercises.take(2))
            s.exerciseName(lift.exercise),
        ].join(', '),
    };
    return [
      Text(
        _firstWorkout(s),
        key: const Key('program-first'),
        style: Theme.of(context).textTheme.titleSmall,
      ),
      const SizedBox(height: 12),
      ReorderableListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        buildDefaultDragHandles: false,
        itemCount: _week.length,
        onReorderStart: (_) => HapticFeedback.selectionClick(),
        onReorder: (from, to) {
          setState(() {
            final moved = _week.removeAt(from);
            _week.insert(to > from ? to - 1 : to, moved);
          });
        },
        itemBuilder: (context, index) {
          final workout = _week[index];
          return ReorderableDelayedDragStartListener(
            key: ValueKey('program-day-$index'),
            index: index,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: PlanDayCard(
                label: s.weekday(index + 1),
                title: workout ?? s.text('Rest'),
                subtitle: workout == null ? null : '${lifts[workout]}…',
                isRest: workout == null,
                dragHandle: ReorderableDragStartListener(
                  index: index,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 10,
                    ),
                    child: Icon(
                      Icons.drag_indicator,
                      semanticLabel: s.text('Move day'),
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
      const SizedBox(height: 12),
      TextField(
        key: const ValueKey('program-name'),
        controller: _name,
        decoration: InputDecoration(
          labelText: s.routineNameLabel(),
          border: const OutlineInputBorder(),
        ),
        textInputAction: TextInputAction.done,
      ),
    ];
  }

  /// "You start today with Lower A.", from the week as it is now.
  String _firstWorkout(AppStrings s) {
    final today = ref.read(clockProvider)().weekday;
    for (var ahead = 0; ahead < 7; ahead++) {
      final weekday = (today - 1 + ahead) % 7 + 1;
      if (_week[weekday - 1] case final workout?) {
        return ahead == 0
            ? s.youStartToday(workout)
            : s.youStartOn(weekday, workout);
      }
    }
    return '';
  }
}

/// "Step 1 of 3" over a bar cut in as many parts.
class _StepBar extends StatelessWidget {
  const _StepBar({required this.step, required this.total});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var index = 0; index < total; index++) ...[
              if (index > 0) const SizedBox(width: 6),
              Expanded(
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: index < step
                        ? scheme.primary
                        : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Text(
          context.s.stepOf(step, total),
          style: theme.textTheme.labelLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _WeightRow extends StatelessWidget {
  const _WeightRow({
    required this.lift,
    required this.controller,
    required this.onNudge,
  });

  final Exercise lift;
  final TextEditingController controller;
  final ValueChanged<int> onNudge;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final name = s.exerciseName(lift);
    return Row(
      children: [
        Expanded(
          child: Text(name, style: Theme.of(context).textTheme.titleMedium),
        ),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          key: ValueKey('program-less-${lift.storageKey}'),
          tooltip: s.lighter(name),
          onPressed: () => onNudge(-1),
          icon: const Icon(Icons.remove),
        ),
        const SizedBox(width: 4),
        SizedBox(
          width: 104,
          child: TextField(
            key: ValueKey('program-weight-${lift.storageKey}'),
            controller: controller,
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              suffixText: s.weightLabel,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
          ),
        ),
        const SizedBox(width: 4),
        IconButton.filledTonal(
          key: ValueKey('program-more-${lift.storageKey}'),
          tooltip: s.heavier(name),
          onPressed: () => onNudge(1),
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

/// The seven days of a template with a short name on the training ones.
class _WeekPreview extends StatelessWidget {
  const _WeekPreview({required this.workouts});

  final List<String?> workouts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final initials = context.s.weekdayInitials;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          for (final (index, workout) in workouts.indexed) ...[
            if (index > 0) const SizedBox(width: 4),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                decoration: BoxDecoration(
                  color: workout == null
                      ? scheme.surfaceContainerHigh
                      : scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    Text(
                      initials[index],
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        workout == null ? '–' : shortWorkoutLabel(workout),
                        style: theme.textTheme.labelMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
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
    this.badge,
    this.trailing,
    this.child,
  });

  final String title;
  final String summary;
  final bool selected;
  final VoidCallback onTap;
  final String? badge;
  final Widget? trailing;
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
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (badge != null) ...[
                    const SizedBox(width: 8),
                    InfoPill(badge!, tone: PillTone.primary),
                  ],
                  ?trailing,
                ],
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
