import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/autopilot/autopilot_controller.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/session_score.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/l10n/home_strings.dart';
import 'package:gym_app/l10n/stats_strings.dart';
import 'package:gym_app/screens/autopilot_screen.dart';
import 'package:gym_app/widgets/home_summary.dart';
import 'package:gym_app/widgets/home_today.dart';
import 'package:gym_app/widgets/ui.dart';

/// The workout running in Train for [routineId] on [day], or null.
AutopilotSession? liveSessionFor(
  AutopilotSession? session,
  int routineId,
  DateTime day,
) {
  if (session == null ||
      session.phase == AutopilotPhase.finished ||
      session.steps.isEmpty ||
      session.form.routineId != routineId ||
      dateOnly(session.form.day) != dateOnly(day)) {
    return null;
  }
  return session;
}

/// The work sets of a running session, scored: done sets count with what
/// was done, the rest with their targets only.
SessionScore scoreSteps(List<AutopilotStep> steps) {
  final order = <String>[];
  final groups = <String, List<AutopilotStep>>{};
  for (final step in steps) {
    if (step.warmup ||
        step.drop ||
        step.exercise.kind != ExerciseKind.strength ||
        step.exercise.timed) {
      continue;
    }
    final key = step.origin ?? step.exercise.storageKey;
    if (!groups.containsKey(key)) {
      order.add(key);
    }
    groups.putIfAbsent(key, () => []).add(step);
  }
  return SessionScore([
    for (final key in order)
      ExerciseScore(
        exercise: groups[key]!.first.exercise,
        sets: [
          for (final step in groups[key]!)
            ScoredSet(
              minReps: step.range?.min ?? step.placeholderReps,
              topReps: step.range?.max ?? step.placeholderReps,
              targetKg: step.placeholderKg,
              reps: step.done ? step.displayReps : null,
              kg: step.done ? step.displayKg : null,
            ),
        ],
      ),
  ]);
}

/// Home while a workout runs in Train: what is up now, how far along it is,
/// the rest left and a button back to it. Below it, the figures so far and
/// where each exercise stands.
class LiveSessionView extends ConsumerStatefulWidget {
  const LiveSessionView({
    super.key,
    required this.session,
    required this.onLog,
  });

  final AutopilotSession session;

  /// Opens the log of today, for what was done outside Train.
  final VoidCallback onLog;

  @override
  ConsumerState<LiveSessionView> createState() => _LiveSessionViewState();
}

class _LiveSessionViewState extends ConsumerState<LiveSessionView> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final steps = session.steps;
    final done = session.doneCount;
    final resting = session.phase == AutopilotPhase.rest;
    // During a rest the next set is what is up.
    final current = resting && session.upcoming != null
        ? session.upcoming!
        : session.current;
    final started = session.startedAt;
    final onHero = scheme.onPrimaryContainer;
    final score = scoreSteps(steps);
    return Column(
      key: const Key('live-session'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HeroCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (started != null)
                Text(
                  [
                    s.inProgress(clock.now().difference(started)),
                    if (session.expectedEnd case final end?)
                      '~${s.clockTime(end)}',
                  ].join(' · '),
                  key: const Key('live-elapsed'),
                  style: theme.textTheme.labelLarge?.copyWith(color: onHero),
                ),
              const SizedBox(height: 10),
              Text(
                s.nowUp(),
                style: theme.textTheme.labelLarge?.copyWith(color: onHero),
              ),
              Text(
                '${s.exerciseName(current.exercise)} · '
                '${current.warmup ? s.warmupNumber(current.number) : s.setOf(current.number, current.workCount).toLowerCase()}',
                key: const Key('live-current'),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: onHero,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${s.repsText(current.displayReps, current.range?.max)} · '
                '${s.weightWithUnit(current.displayKg)}',
                style: TextStyle(color: onHero),
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: steps.isEmpty ? 0 : done / steps.length,
                  minHeight: 8,
                  color: scheme.primary,
                  backgroundColor: scheme.surfaceContainerLowest,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      s.setsDoneOf(done, steps.length),
                      key: const Key('live-progress'),
                    ),
                  ),
                  if (resting)
                    Text(
                      s.restLeft(formatRestClock(session.restRemaining)),
                      key: const Key('live-rest'),
                      style: const TextStyle(
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
              if (score.exercises.isNotEmpty) ...[
                const SizedBox(height: 12),
                HeroPanel(
                  children: [
                    for (final exercise in score.exercises)
                      _LiveExercise(
                        exercise: exercise,
                        current:
                            exercise.exercise == current.exercise &&
                            !current.done,
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('live-resume'),
                onPressed: () => context.push(session.path),
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(s.resume()),
              ),
              TextButton(
                style: heroLinkStyle(context),
                onPressed: widget.onLog,
                child: Text(s.logByHand()),
              ),
            ],
          ),
        ),
        if (score.doneSets > 0) ...[
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.soFar(), style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  ScoreTiles(score: score.soFar, filled: false, notes: false),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _LiveExercise extends StatelessWidget {
  const _LiveExercise({required this.exercise, required this.current});

  final ExerciseScore exercise;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final finished = exercise.finished;
    final good = positiveColor(context);
    final doneSets = [
      for (final set in exercise.sets)
        if (set.done) '${set.reps}×${s.weight(set.kg ?? 0)}',
    ];
    final first = exercise.sets.first;
    final plan =
        '${exercise.sets.length} × '
        '${first.isRange ? '${first.minReps}–${first.topReps}' : first.minReps}'
        ' · ${s.weightWithUnit(first.targetKg)}';
    return ColoredBox(
      key: Key('live-${exercise.exercise.storageKey}'),
      color: current
          ? scheme.primary.withValues(alpha: 0.08)
          : Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: finished
                  ? good.withValues(alpha: 0.18)
                  : current
                  ? scheme.primary
                  : scheme.surfaceContainerHighest,
              child: Icon(
                finished
                    ? Icons.check
                    : current
                    ? Icons.play_arrow
                    : Icons.schedule,
                size: 16,
                color: finished
                    ? good
                    : current
                    ? scheme.onPrimary
                    : scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.exerciseName(exercise.exercise),
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    doneSets.isEmpty ? plan : doneSets.join(' · '),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${exercise.done}/${exercise.sets.length}',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
