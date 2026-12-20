import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/autopilot/autopilot_controller.dart';
import 'package:gym_app/domain/sprint.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/theme.dart';
import 'package:gym_app/widgets/bottom_sheet.dart';
import 'package:gym_app/widgets/rep_range.dart';
import 'package:gym_app/widgets/strength_set_row.dart';
import 'package:gym_app/widgets/workout_changes.dart';

enum StepStatus { done, current, pending }

/// The sets of one exercise in a row, as the summary shows them.
class SummaryGroup {
  SummaryGroup(this.start, this.steps);

  /// Index of the first step in the session.
  final int start;
  final List<AutopilotStep> steps;

  AutopilotStep get first => steps.first;
}

/// "Warm-up 2", "Set 3 of 5" or "Drop 1".
String stepTitle(AppStrings s, AutopilotStep step) => step.drop
    ? s.dropNumber(step.number)
    : s.plannedSetOf(
        warmup: step.warmup,
        number: step.number,
        total: step.workCount,
      );

/// Splits [steps] into runs of the same exercise, or of the same superset
/// or circuit.
List<SummaryGroup> summaryGroups(List<AutopilotStep> steps) {
  final groups = <SummaryGroup>[];
  for (var index = 0; index < steps.length; index++) {
    final step = steps[index];
    final last = groups.lastOrNull;
    if (last != null && sameBlock(last.first, step)) {
      last.steps.add(step);
    } else {
      groups.add(SummaryGroup(index, [step]));
    }
  }
  return groups;
}

/// The workout plan: every exercise with its sets, weights, reps and rest.
/// With [currentIndex], marks sets done, current and pending.
class AutopilotSummary extends StatelessWidget {
  const AutopilotSummary({
    super.key,
    required this.steps,
    this.currentIndex,
    this.onRemove,
    this.onLinkNext,
  });

  final List<AutopilotStep> steps;

  /// See [SummaryCapsule.onLinkNext]: given the first set of a group,
  /// returns what joins it with the next one, or null when it can't.
  final VoidCallback? Function(AutopilotStep first)? onLinkNext;

  /// See [SummaryCapsule.onRemove].
  final Future<void> Function(AutopilotStep step)? onRemove;

  /// The set the autopilot is on, or null before it starts.
  final int? currentIndex;

  StepStatus _status(int index, AutopilotStep step) {
    if (step.done) {
      return StepStatus.done;
    }
    if (index == currentIndex) {
      return StepStatus.current;
    }
    return StepStatus.pending;
  }

  @override
  Widget build(BuildContext context) {
    final groups = summaryGroups(steps);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final group in groups) ...[
          SummaryCapsule(
            group: group,
            statusOf: (offset) =>
                _status(group.start + offset, group.steps[offset]),
            onRemove: onRemove,
            onLinkNext: onLinkNext?.call(group.first),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

/// One exercise of the summary, with its sets listed inside.
class SummaryCapsule extends StatelessWidget {
  const SummaryCapsule({
    super.key,
    required this.group,
    required this.statusOf,
    this.trailing,
    this.onRemove,
    this.onLinkNext,
  });

  final SummaryGroup group;

  /// Joins this exercise with the next one in a superset. Null hides it.
  final VoidCallback? onLinkNext;
  final StepStatus Function(int offset) statusOf;

  /// Swiping a set away asks this to remove it. Null keeps sets fixed.
  final Future<void> Function(AutopilotStep step)? onRemove;

  /// Shown at the end of the header, such as a drag handle.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = context.s;
    final statuses = [
      for (var offset = 0; offset < group.steps.length; offset++)
        statusOf(offset),
    ];
    final active = statuses.contains(StepStatus.current);
    final finished = statuses.every((status) => status == StepStatus.done);
    return Container(
      key: Key('summary-${group.first.exercise.storageKey}-${group.start}'),
      decoration: BoxDecoration(
        color: active ? scheme.primaryContainer : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.fromLTRB(18, 12, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  group.first.group == null
                      ? s.exerciseName(group.first.exercise)
                      : s.groupTitle(
                          group.first.group!.letter,
                          {
                            for (final step in group.steps)
                              step.exercise.storageKey,
                          }.length,
                          group.first.group!.rounds,
                        ),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: finished ? scheme.onSurfaceVariant : null,
                  ),
                ),
              ),
              // No taller than the title, so the capsule keeps its size.
              if (onLinkNext != null)
                Tooltip(
                  message: s.text('Superset with the next one'),
                  child: InkResponse(
                    key: Key('summary-link-${group.first.exercise.storageKey}'),
                    onTap: onLinkNext,
                    radius: 20,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(Icons.link, size: 20, color: scheme.primary),
                    ),
                  ),
                ),
              Icon(
                Icons.timer_outlined,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Text(
                formatDuration(group.first.restSeconds),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 6),
          for (var offset = 0; offset < group.steps.length; offset++)
            if (onRemove == null)
              _SetLine(step: group.steps[offset], status: statuses[offset])
            else
              Dismissible(
                key: ValueKey(group.steps[offset]),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: scheme.errorContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.delete_outline,
                    color: scheme.onErrorContainer,
                  ),
                ),
                // The session rebuilds the list itself once the set goes.
                confirmDismiss: (_) async {
                  await onRemove!(group.steps[offset]);
                  return false;
                },
                child: _SetLine(
                  step: group.steps[offset],
                  status: statuses[offset],
                ),
              ),
        ],
      ),
    );
  }
}

class _SetLine extends StatelessWidget {
  const _SetLine({required this.step, required this.status});

  final AutopilotStep step;
  final StepStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (icon, color) = switch (status) {
      StepStatus.done => (Icons.check_circle, scheme.primary),
      StepStatus.current => (Icons.play_circle_fill, scheme.tertiary),
      StepStatus.pending => (Icons.circle_outlined, scheme.outline),
    };
    final range = step.exercise.timed ? null : step.range;
    return Padding(
      key: Key(
        'summary-set-${step.exercise.storageKey}-${step.setIndex}-${status.name}',
      ),
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          SizedBox(
            width: 30,
            child: step.warmup
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                        color: WarmupPalette.background(theme.brightness),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${context.s.warmupLetter}${step.number}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: WarmupPalette.foreground(theme.brightness),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  )
                : Text(
                    step.drop
                        ? '${context.s.dropLetter}${step.number}'
                        : step.groupTag ?? '${step.number}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
          ),
          if (step.group != null)
            Flexible(
              child: Text(
                '${context.s.exerciseName(step.exercise)} · ',
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          Text(
            strengthSetLabel(
              step.displayKg,
              step.displayReps,
              repsMax: range != null && !step.done && !step.edited
                  ? range.max
                  : null,
              exercise: step.exercise,
              unit: context.s.unit,
            ),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: status == StepStatus.current ? FontWeight.w600 : null,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: step.warmup
                  ? WarmupPalette.foreground(theme.brightness)
                  : null,
            ),
          ),
          if (range != null && step.done) ...[
            const Spacer(),
            RepRangeBar(
              key: Key(
                'summary-range-${step.exercise.storageKey}-${step.setIndex}',
              ),
              range: range,
              reps: step.displayReps,
            ),
          ],
        ],
      ),
    );
  }
}

/// Opens the summary of the running session in a sheet that follows it.
Future<void> showAutopilotSummary(BuildContext context) {
  return showAppBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, controller) => Consumer(
        builder: (context, ref, _) {
          final session = ref.watch(autopilotProvider);
          final s = context.s;
          if (session == null) {
            return const SizedBox.shrink();
          }
          return ListView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              Text(
                s.text('Summary'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              ..._sheetBody(context, ref, session),
            ],
          );
        },
      ),
    ),
  );
}

List<Widget> _sheetBody(
  BuildContext context,
  WidgetRef ref,
  AutopilotSession session,
) {
  final controller = ref.read(autopilotProvider.notifier);
  final start = controller.firstMovableStep;
  final fixed = session.steps.sublist(0, start);
  final pending = summaryGroups(session.steps.sublist(start));
  final theme = Theme.of(context);
  final s = context.s;
  Future<void> remove(AutopilotStep step) async {
    final sure = await confirmRemoveSet(
      context,
      '${s.exerciseName(step.exercise)} · ${stepTitle(s, step)}',
    );
    if (sure) {
      await controller.removeStep(step);
    }
  }

  VoidCallback? linkNext(AutopilotStep first) =>
      controller.canSupersetWithNext(first)
      ? () => controller.supersetWithNext(first)
      : null;

  return [
    AutopilotSummary(
      onRemove: remove,
      onLinkNext: linkNext,
      steps: fixed,
      currentIndex: session.phase == AutopilotPhase.finished
          ? null
          : session.index,
    ),
    if (pending.isNotEmpty) ...[
      if (pending.length > 1)
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 10),
          child: Text(
            s.text(
              'Drag the exercises left to do them in another order today.',
            ),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ReorderableListView(
        key: const Key('summary-pending'),
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        buildDefaultDragHandles: false,
        onReorder: (from, to) =>
            controller.reorderPending(from, to > from ? to - 1 : to),
        children: [
          for (var index = 0; index < pending.length; index++)
            Padding(
              key: ValueKey(
                'pending-${pending[index].first.exercise.storageKey}-'
                '${pending[index].first.setIndex}',
              ),
              padding: const EdgeInsets.only(bottom: 10),
              child: SummaryCapsule(
                group: pending[index],
                statusOf: (offset) => pending[index].steps[offset].done
                    ? StepStatus.done
                    : StepStatus.pending,
                onRemove: remove,
                onLinkNext: linkNext(pending[index].first),
                trailing: pending.length > 1
                    ? ReorderableDragStartListener(
                        index: index,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Icon(
                            Icons.drag_handle,
                            key: Key('summary-drag-$index'),
                          ),
                        ),
                      )
                    : null,
              ),
            ),
        ],
      ),
    ],
  ];
}
