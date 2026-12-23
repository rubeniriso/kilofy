import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/bottom_sheet.dart';

/// Swaps the workout of one day for another of the routine, or for rest.
/// Only that day changes. A logged day can change workout and keeps its
/// sets, but can't become rest. [onSwapped] runs after a change is saved.
class SwapWorkoutButton extends ConsumerWidget {
  const SwapWorkoutButton({
    super.key,
    required this.routineId,
    required this.day,
    this.onSwapped,
  });

  final int routineId;
  final DateTime day;
  final VoidCallback? onSwapped;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextButton.icon(
      key: const Key('swap-workout'),
      onPressed: () => swapWorkout(
        context,
        ref,
        routineId: routineId,
        day: day,
        onSwapped: onSwapped,
      ),
      icon: const Icon(Icons.swap_horiz),
      label: Text(context.s.text('Swap workout')),
    );
  }
}

/// Asks for another workout, or rest, for [day] of a routine.
Future<void> swapWorkout(
  BuildContext context,
  WidgetRef ref, {
  required int routineId,
  required DateTime day,
  VoidCallback? onSwapped,
}) async {
  final repository = await ref.read(repositoryProvider.future);
  final swap = await repository.daySwap(routineId, day);
  if (!context.mounted) {
    return;
  }
  final s = context.s;
  final choice = await showAppBottomSheet<_SwapChoice>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => _SwapSheet(swap: swap),
  );
  if (choice == null || !context.mounted) {
    return;
  }
  try {
    await ref.mutate(
      (repository) => choice.reset
          ? repository.clearDaySwap(routineId: routineId, day: day)
          : repository.swapDay(
              routineId: routineId,
              day: day,
              workoutId: choice.workoutId,
            ),
    );
  } on ArgumentError catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(s.errorMessage(error))));
    }
    return;
  }
  onSwapped?.call();
}

const _loggedNote = 'Logged sets move to the new workout.';

class _SwapChoice {
  const _SwapChoice({this.workoutId, this.reset = false});

  /// Null with [reset] false is rest.
  final int? workoutId;
  final bool reset;
}

class _SwapSheet extends StatelessWidget {
  const _SwapSheet({required this.swap});

  final DaySwap swap;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final selected = theme.colorScheme.primary;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 4),
              child: Text(
                s.text('Swap workout'),
                style: theme.textTheme.titleLarge,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                '${s.longDate(swap.day)} · '
                '${s.text(swap.logged ? _loggedNote : 'Only this day changes.')}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            for (final workout in swap.workouts)
              ListTile(
                key: Key('swap-to-${workout.id}'),
                leading: const Icon(Icons.fitness_center),
                title: Text(s.workoutName(workout.name)),
                trailing: workout.id == swap.workoutId
                    ? Icon(Icons.check, color: selected)
                    : null,
                onTap: () =>
                    Navigator.of(context)
                        .pop(_SwapChoice(workoutId: workout.id)),
              ),
            if (!swap.logged)
              ListTile(
                key: const Key('swap-to-rest'),
                leading: const Icon(Icons.bedtime_outlined),
                title: Text(s.text('Rest')),
                trailing: swap.isRest
                    ? Icon(Icons.check, color: selected)
                    : null,
                onTap: () => Navigator.of(context).pop(const _SwapChoice()),
              ),
            if (swap.swapped && !swap.logged) ...[
              const Divider(),
              ListTile(
                key: const Key('swap-reset'),
                leading: const Icon(Icons.undo),
                title: Text(s.text('Back to the plan')),
                onTap: () =>
                    Navigator.of(context).pop(const _SwapChoice(reset: true)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
