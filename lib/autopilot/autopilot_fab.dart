import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/autopilot/autopilot_controller.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/screens/autopilot_screen.dart';

/// Floating button shown across the app while a workout runs in autopilot.
/// The icon tells the phase: a dumbbell for a set, a timer for a rest.
class AutopilotFab extends ConsumerWidget {
  const AutopilotFab({super.key, required this.location});

  /// The route on screen. The button hides on the autopilot itself.
  final String location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(autopilotProvider);
    if (session == null || location.endsWith('/autopilot')) {
      return const SizedBox.shrink();
    }
    final s = context.s;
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
    return FloatingActionButton.extended(
      key: const Key('autopilot-fab'),
      heroTag: 'autopilot-fab',
      tooltip: s.text('Back to autopilot'),
      onPressed: () => context.push(session.path),
      icon: Icon(icon, key: Key('autopilot-fab-${session.phase.name}')),
      label: Text(
        label,
        style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
      ),
    );
  }
}
