import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';

/// Changes to the next sessions that are still pending, each with undo.
/// Shows nothing when there are none.
class NextAdjustmentsList extends ConsumerWidget {
  const NextAdjustmentsList({super.key, required this.routineId});

  final int routineId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(nextAdjustmentsProvider(routineId)).value;
    if (items == null || items.isEmpty) {
      return const SizedBox.shrink();
    }
    final s = context.s;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.text('Next sessions'), style: theme.textTheme.titleSmall),
          for (final item in items)
            ListTile(
              key: Key('next-adjustment-${item.id}'),
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: Icon(Icons.tune, color: theme.colorScheme.tertiary),
              title: Text(
                '${s.exerciseName(item.exercise)} · '
                '${s.nextChange(item.change)}',
              ),
              subtitle: Text(
                '${s.workoutName(item.workoutName)} · '
                '${s.sessionsLeft(item.remaining)}',
              ),
              trailing: TextButton(
                onPressed: () => ref.mutate(
                  (repository) => repository.deleteNextAdjustment(item.id),
                ),
                child: Text(s.text('Undo')),
              ),
            ),
        ],
      ),
    );
  }
}
