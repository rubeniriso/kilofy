import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/database_view.dart';
import 'package:gym_app/widgets/plan_day_card.dart';

/// The next workouts of a dynamic routine, in the order they come, and
/// whether that order was set by hand.
final upcomingWorkoutsProvider =
    FutureProvider.family<({List<WorkoutSummary> workouts, bool custom}), int>((
      ref,
      routineId,
    ) async {
      ref.watch(dataRevisionProvider);
      final repository = await ref.watch(repositoryProvider.future);
      final now = ref.watch(clockProvider)();
      return (
        workouts: await repository.upcomingWorkouts(routineId, now),
        custom: await repository.hasUpcomingOrder(routineId),
      );
    });

/// Runs a change of the rotation and offers to undo it.
Future<void> adjustRotation(
  WidgetRef ref,
  ScaffoldMessengerState messenger, {
  required int routineId,
  required String message,
  required String undoLabel,
  required Future<List<UpcomingWorkoutRow>> Function(GymRepository repository)
  action,
}) async {
  final container = ProviderScope.containerOf(ref.context, listen: false);
  final List<UpcomingWorkoutRow> before;
  try {
    before = await ref.mutate(action);
  } on ArgumentError catch (error) {
    messenger.showSnackBar(SnackBar(content: Text('${error.message}')));
    return;
  }
  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      persist: false,
      action: SnackBarAction(
        label: undoLabel,
        onPressed: () => container.mutate(
          (repository) => repository.restoreUpcoming(routineId, before),
        ),
      ),
    ),
  );
}

/// "Upcoming workouts" of a dynamic routine: drag to reorder, skip the
/// next one, or go back to the plain rotation. No fixed days.
class UpcomingWorkoutsList extends ConsumerWidget {
  const UpcomingWorkoutsList({super.key, required this.routineId});

  final int routineId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final theme = Theme.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final upcoming = ref.watch(upcomingWorkoutsProvider(routineId));
    final now = ref.watch(clockProvider)();
    return DatabaseView(
      value: upcoming,
      builder: (context, data) {
        final workouts = data.workouts;
        return Column(
          key: const Key('upcoming-workouts'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.text('Upcoming workouts'),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              s.text('Drag to change the order. The next one is first.'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: workouts.length,
              onReorder: (from, to) {
                if (to > from) {
                  to -= 1;
                }
                if (from == to) {
                  return;
                }
                final ids = [for (final workout in workouts) workout.id];
                ids.insert(to, ids.removeAt(from));
                adjustRotation(
                  ref,
                  messenger,
                  routineId: routineId,
                  message: s.text('Order saved.'),
                  undoLabel: s.text('Undo'),
                  action: (repository) =>
                      repository.setUpcomingOrder(routineId, now, ids),
                );
              },
              itemBuilder: (context, index) {
                final workout = workouts[index];
                return Padding(
                  key: ValueKey('upcoming-$index-${workout.id}'),
                  padding: const EdgeInsets.only(bottom: 8),
                  child: PlanDayCard(
                    key: Key('upcoming-$index'),
                    number: index + 1,
                    title: s.workoutName(workout.name),
                    subtitle: index == 0 ? s.text('Next') : null,
                    isRest: false,
                    dragHandle: workouts.length < 2
                        ? null
                        : ReorderableDragStartListener(
                            key: Key('upcoming-drag-$index'),
                            index: index,
                            child: const Padding(
                              padding: EdgeInsets.all(8),
                              child: Icon(Icons.drag_indicator),
                            ),
                          ),
                  ),
                );
              },
            ),
            Wrap(
              spacing: 8,
              children: [
                if (workouts.length > 1)
                  TextButton.icon(
                    key: const Key('upcoming-skip'),
                    onPressed: () => adjustRotation(
                      ref,
                      messenger,
                      routineId: routineId,
                      message: s.text('Rotation moved on.'),
                      undoLabel: s.text('Undo'),
                      action: (repository) =>
                          repository.skipNextWorkout(routineId, now),
                    ),
                    icon: const Icon(Icons.skip_next_outlined),
                    label: Text(s.skipWorkout(workouts.first.name)),
                  ),
                if (data.custom)
                  TextButton.icon(
                    key: const Key('upcoming-reset'),
                    onPressed: () => adjustRotation(
                      ref,
                      messenger,
                      routineId: routineId,
                      message: s.text('Back to the rotation.'),
                      undoLabel: s.text('Undo'),
                      action: (repository) =>
                          repository.resetRotation(routineId),
                    ),
                    icon: const Icon(Icons.restart_alt),
                    label: Text(s.text('Back to the rotation')),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// Today's options of a dynamic routine on Home: skip today's suggestion
/// (the rotation moves on) or rest today (the workout waits).
class DynamicTodayOptions extends ConsumerWidget {
  const DynamicTodayOptions({
    super.key,
    required this.routineId,
    required this.day,
    required this.workoutName,
  });

  final int routineId;
  final DateTime day;
  final String workoutName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final messenger = ScaffoldMessenger.of(context);
    return Wrap(
      spacing: 4,
      children: [
        TextButton.icon(
          key: const Key('dynamic-skip'),
          onPressed: () => adjustRotation(
            ref,
            messenger,
            routineId: routineId,
            message: s.text('Rotation moved on.'),
            undoLabel: s.text('Undo'),
            action: (repository) => repository.skipNextWorkout(routineId, day),
          ),
          icon: const Icon(Icons.skip_next_outlined),
          label: Text(s.skipWorkout(workoutName)),
        ),
        TextButton.icon(
          key: const Key('dynamic-rest'),
          onPressed: () async {
            final container = ProviderScope.containerOf(context, listen: false);
            try {
              await ref.mutate(
                (repository) =>
                    repository.swapDay(routineId: routineId, day: day),
              );
            } on ArgumentError catch (error) {
              messenger.showSnackBar(
                SnackBar(content: Text('${error.message}')),
              );
              return;
            }
            messenger.showSnackBar(
              SnackBar(
                content: Text(
                  s.text('Rest today. The workout waits for the next day.'),
                ),
                persist: false,
                action: SnackBarAction(
                  label: s.text('Undo'),
                  onPressed: () => container.mutate(
                    (repository) =>
                        repository.clearDaySwap(routineId: routineId, day: day),
                  ),
                ),
              ),
            );
          },
          icon: const Icon(Icons.bedtime_outlined),
          label: Text(s.text('Rest today')),
        ),
      ],
    );
  }
}
