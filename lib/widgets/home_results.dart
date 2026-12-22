import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/progression.dart';
import 'package:gym_app/domain/session_score.dart';
import 'package:gym_app/domain/units.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/l10n/home_strings.dart';
import 'package:gym_app/l10n/stats_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/screens/session_summary_screen.dart';
import 'package:gym_app/theme.dart';
import 'package:gym_app/widgets/home_summary.dart';
import 'package:gym_app/widgets/home_today.dart';

/// Home once today's workout is logged: its figures in a card and, for each
/// exercise, every set against what it aimed at.
class LoggedSessionView extends ConsumerWidget {
  const LoggedSessionView({
    super.key,
    required this.routineId,
    required this.day,
  });

  final int routineId;
  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = (routineId: routineId, iso: formatIsoDate(day));
    final scored = ref.watch(sessionScoreProvider(key)).value;
    if (scored == null || scored.score.isEmpty) {
      return const SizedBox.shrink();
    }
    final summary = ref.watch(sessionSummaryProvider(key)).value;
    final mode = ref
        .watch(routineDetailsProvider(routineId))
        .value
        ?.progressionMode;
    final s = context.s;
    final theme = Theme.of(context);
    final duration = summary?.timing.duration;
    return Column(
      key: const Key('logged-session'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HeroPanel(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
              child: Column(
                children: [
                  if (duration != null)
                    Text(
                      s.minutes(duration),
                      key: const Key('logged-duration'),
                      style: theme.textTheme.titleMedium,
                    ),
                  ScoreTiles(
                    score: scored.score,
                    volumeChange: summary?.volumeChange,
                    filled: false,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          s.targetVsActual(),
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
        const SizedBox(height: 6),
        HeroPanel(
          children: [
            for (final exercise in scored.score.exercises)
              _ExerciseResult(
                routineId: routineId,
                workoutId: scored.workoutId,
                day: scored.day,
                result: exercise,
                mode: mode,
              ),
          ],
        ),
        if (mode == ProgressionMode.none) const SizedBox(height: 8),
        if (mode == ProgressionMode.none)
          Text(
            s.applyNote(),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
      ],
    );
  }
}

class _ExerciseResult extends ConsumerWidget {
  const _ExerciseResult({
    required this.routineId,
    required this.workoutId,
    required this.day,
    required this.result,
    required this.mode,
  });

  final int routineId;
  final int workoutId;
  final DateTime day;
  final ExerciseScore result;
  final ProgressionMode? mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final good = positiveColor(context);
    final all = result.allOnTarget;
    final topKg = result.sets.fold<double>(
      0,
      (top, set) => set.targetKg > top ? set.targetKg : top,
    );
    final step = defaultIncrementKg(s.unit);
    final manual = mode == ProgressionMode.none;
    final canApply = manual && all && result.substitute == null && topKg > 0;
    NextAdjustmentItem? applied;
    if (canApply) {
      final items = ref.watch(nextAdjustmentsProvider(routineId)).value;
      for (final item in items ?? const <NextAdjustmentItem>[]) {
        if (item.workoutId == workoutId &&
            item.exercise == result.exercise &&
            dateOnly(item.afterDay) == day) {
          applied = item;
          break;
        }
      }
    }
    final tip = canApply
        ? s.suggested(topKg + step)
        : !all
        ? s.keepWeight()
        : manual
        ? null
        : s.autoProgression();
    final storageKey = result.exercise.storageKey;
    return KeyedSubtree(
      key: Key('result-$storageKey'),
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          key: PageStorageKey('result-tile-$storageKey'),
          dense: true,
          tilePadding: const EdgeInsets.symmetric(horizontal: 12),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          leading: CircleAvatar(
            radius: 14,
            backgroundColor: all
                ? good.withValues(alpha: 0.18)
                : scheme.tertiaryContainer,
            child: Icon(
              all ? Icons.check : Icons.priority_high,
              size: 16,
              color: all ? good : scheme.onTertiaryContainer,
            ),
          ),
          title: Text(
            s.exerciseName(result.current),
            style: theme.textTheme.titleSmall,
          ),
          subtitle: Text(
            s.onTargetOf(result.onTarget, result.sets.length),
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          children: [
            _SetTable(sets: result.sets),
            if (tip != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      tip,
                      key: Key('result-tip-$storageKey'),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: all ? good : scheme.tertiary,
                      ),
                    ),
                  ),
                  if (canApply)
                    applied == null
                        ? FilledButton(
                            key: Key('apply-$storageKey'),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 40),
                            ),
                            onPressed: () => _apply(context, ref, step),
                            child: Text(s.apply()),
                          )
                        : OutlinedButton.icon(
                            key: Key('applied-$storageKey'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 40),
                            ),
                            onPressed: () {
                              final id = applied!.id;
                              ref.mutate(
                                (repository) =>
                                    repository.deleteNextAdjustment(id),
                              );
                            },
                            icon: const Icon(Icons.check, size: 18),
                            label: Text(s.applied()),
                          ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _apply(BuildContext context, WidgetRef ref, double step) async {
    final messenger = ScaffoldMessenger.of(context);
    final text = context.s.appliedNext(context.s.exerciseName(result.exercise));
    await ref.mutate(
      (repository) => repository.addNextAdjustment(
        routineId: routineId,
        workoutId: workoutId,
        exercise: result.exercise,
        afterDay: day,
        change: NextChange(deltaKg: step),
      ),
    );
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }
}

/// Set, target, actual and difference of each work set.
class _SetTable extends StatelessWidget {
  const _SetTable({required this.sets});

  final List<ScoredSet> sets;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final good = positiveColor(context);
    final header = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final body = theme.textTheme.bodyMedium?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    Widget row(List<Widget> cells, {Color? color}) => Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: color == null
          ? null
          : BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(AppRadius.tile / 2),
            ),
      child: Row(
        children: [
          SizedBox(width: 40, child: cells[0]),
          Expanded(child: cells[1]),
          Expanded(child: cells[2]),
          Expanded(
            child: Align(alignment: Alignment.centerRight, child: cells[3]),
          ),
        ],
      ),
    );
    return Column(
      children: [
        row([
          Text(s.setHeader(), style: header),
          Text(s.targetHeader(), style: header),
          Text(s.actualHeader(), style: header),
          Text(s.diffHeader(), style: header),
        ]),
        for (var index = 0; index < sets.length; index++)
          row([
            Text('${index + 1}', style: header),
            Text(
              '${sets[index].isRange ? '${sets[index].minReps}–${sets[index].topReps}' : sets[index].minReps} × ${s.weight(sets[index].targetKg)}',
              style: body,
            ),
            Text(
              sets[index].done
                  ? '${sets[index].reps} × ${s.weight(sets[index].kg ?? 0)}'
                  : '—',
              style: body?.copyWith(fontWeight: FontWeight.w600),
            ),
            Text(
              _diff(s, sets[index]),
              style: body?.copyWith(
                fontWeight: FontWeight.w600,
                color: sets[index].onTarget ? good : scheme.tertiary,
              ),
            ),
          ], color: scheme.surfaceContainerHighest.withValues(alpha: 0.6)),
      ],
    );
  }

  String _diff(AppStrings s, ScoredSet set) {
    if (!set.done) {
      return s.notDone();
    }
    final parts = [
      if (set.missingReps != 0) s.repsDiff(set.missingReps),
      if (set.kgDelta.abs() > 0.001)
        '${set.kgDelta > 0 ? '+' : '−'}${s.weightWithUnit(set.kgDelta.abs())}',
    ];
    return parts.isEmpty ? s.exact() : parts.join(' · ');
  }
}
