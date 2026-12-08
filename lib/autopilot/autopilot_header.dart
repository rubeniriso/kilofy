import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/autopilot/autopilot_controller.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/screens/autopilot_screen.dart';

/// Bar under the app bar, shown across the app while a workout runs in
/// Train mode. The icon tells the phase: a dumbbell for a set, a timer for a
/// rest. Tapping it goes back to the workout.
class AutopilotHeader extends ConsumerWidget {
  const AutopilotHeader({super.key, required this.location});

  /// The route on screen. The bar hides on the Train screen itself.
  final String location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(autopilotProvider);
    if (session == null || location.endsWith('/autopilot')) {
      return const SizedBox.shrink();
    }
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (icon, label) = switch (session.phase) {
      AutopilotPhase.perform => (
        Icons.fitness_center,
        '${s.exerciseName(session.current.exercise)} · '
            '${session.current.warmup ? s.warmupLetter : ''}'
            '${session.current.number}/${session.current.workCount}',
      ),
      AutopilotPhase.rest when session.restOver => (
        Icons.alarm_on,
        '+${formatRestClock(session.restOvertime, roundUp: false)}',
      ),
      AutopilotPhase.rest => (
        Icons.timer_outlined,
        formatRestClock(session.restRemaining),
      ),
      AutopilotPhase.finished => (Icons.flag_outlined, s.text('Done')),
    };
    return Material(
      key: const Key('autopilot-header'),
      color: scheme.primaryContainer,
      child: InkWell(
        onTap: () => context.push(session.path),
        child: Semantics(
          button: true,
          label: s.text('Back to training'),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 12, 10),
            child: Row(
              children: [
                Icon(
                  icon,
                  key: Key('autopilot-header-${session.phase.name}'),
                  color: scheme.onPrimaryContainer,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.workoutName(session.form.workoutName),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onPrimaryContainer.withValues(
                            alpha: 0.8,
                          ),
                        ),
                      ),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${session.doneCount}/${session.steps.length}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Icon(Icons.chevron_right, color: scheme.onPrimaryContainer),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
