import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/autopilot/autopilot_controller.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/l10n/stats_strings.dart';
import 'package:gym_app/rest_alerts/rest_alert_providers.dart';
import 'package:gym_app/rest_alerts/rest_alerts.dart';
import 'package:gym_app/widgets/strength_set_row.dart';

/// Mirrors Train mode in the notification shade, during sets and rests, and
/// sends the notification's −/+/skip buttons back to it.
///
/// It sits above every route, so it keeps working while the lifter browses
/// the app or has it in the background.
class RestAlertsBinder extends ConsumerStatefulWidget {
  const RestAlertsBinder({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<RestAlertsBinder> createState() => _RestAlertsBinderState();
}

class _RestAlertsBinderState extends ConsumerState<RestAlertsBinder> {
  late final RestAlertsSync _sync;
  StreamSubscription<RestAction>? _actions;

  @override
  void initState() {
    super.initState();
    final alerts = ref.read(restAlertsProvider);
    _sync = RestAlertsSync(alerts, ref.read(restAlertSettingsProvider));
    _actions = alerts.actions.listen(_onAction);
  }

  @override
  void dispose() {
    unawaited(_actions?.cancel());
    unawaited(_sync.dispose());
    super.dispose();
  }

  void _onAction(RestAction action) {
    final controller = ref.read(autopilotProvider.notifier);
    if (ref.read(autopilotProvider)?.holding ?? false) {
      // During a timed set the buttons change its length or end it.
      switch (action) {
        case RestAction.subtract:
          controller.addHold(-restNotificationStep);
        case RestAction.add:
          controller.addHold(restNotificationStep);
        case RestAction.skip:
          unawaited(controller.finishHold());
      }
      return;
    }
    switch (action) {
      case RestAction.subtract:
        controller.addRest(-restNotificationStep);
      case RestAction.add:
        controller.addRest(restNotificationStep);
      case RestAction.skip:
        controller.skipRest();
    }
  }

  RestSnapshot? _snapshot(AutopilotSession? session) {
    if (session == null) {
      return null;
    }
    final s = context.s;
    final holdEnds = session.holdEndsAt;
    if (holdEnds != null) {
      return RestSnapshot(
        endsAt: holdEnds,
        copy: holdCopy(
          s,
          endsAt: holdEnds,
          exercise: s.exerciseName(session.current.exercise),
        ),
      );
    }
    final endsAt = session.restEndsAt;
    if (session.paused && session.phase == AutopilotPhase.rest) {
      return RestSnapshot(
        endsAt: null,
        copy: setCopy(
          s,
          title: s.text('Rest paused'),
          body: s.restClock(session.restRemaining),
        ),
      );
    }
    if (endsAt == null) {
      final step = session.current;
      final finished = session.phase == AutopilotPhase.finished;
      return RestSnapshot(
        endsAt: null,
        copy: setCopy(
          s,
          title: finished
              ? s.workoutName(session.form.workoutName)
              : '${s.exerciseName(step.exercise)} · '
                    '${s.plannedSetOf(warmup: step.warmup, number: step.number, total: step.workCount)}',
          body: finished
              ? s.text('Done')
              : strengthSetLabel(
                  step.displayKg,
                  step.displayReps,
                  exercise: step.exercise,
                  unit: context.s.unit,
                ),
        ),
      );
    }
    final upcoming = session.upcoming;
    return RestSnapshot(
      endsAt: endsAt,
      copy: restCopy(
        s,
        endsAt: endsAt,
        upNext: upcoming == null
            ? null
            : '${s.text('Up next')}: ${s.upNext(s.exerciseName(upcoming.exercise), upcoming.setIndex + 1, strengthSetLabel(upcoming.displayKg, upcoming.displayReps, repsMax: upcoming.edited ? null : upcoming.placeholderRepsMax, exercise: upcoming.exercise, unit: context.s.unit))}',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AutopilotSession?>(autopilotProvider, (previous, session) {
      if (session == null && previous != null) {
        // Leaving the autopilot removes the notification.
        unawaited(_sync.update(null).then((_) => _sync.alerts.cancel()));
        return;
      }
      unawaited(_sync.update(_snapshot(session)));
    });
    return widget.child;
  }
}
