import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/data/home_queries.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/records.dart';
import 'package:gym_app/domain/session_score.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/l10n/home_strings.dart';
import 'package:gym_app/l10n/stats_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/screens/session_summary_screen.dart';
import 'package:gym_app/theme.dart';
import 'package:gym_app/widgets/exercise_aids.dart';

/// How the session of a routine on a day went against its plan.
final sessionScoreProvider =
    FutureProvider.family<ScoredSession?, ({int routineId, String iso})>((
      ref,
      key,
    ) async {
      ref.watch(dataRevisionProvider);
      final repository = await ref.watch(repositoryProvider.future);
      return repository.sessionScore(
        key.routineId,
        parseIsoDate(key.iso),
        ref.watch(clockProvider)(),
      );
    });

/// The last logged session of a routine before a day, scored.
final lastSessionProvider =
    FutureProvider.family<ScoredSession?, ({int routineId, String iso})>((
      ref,
      key,
    ) async {
      ref.watch(dataRevisionProvider);
      final repository = await ref.watch(repositoryProvider.future);
      final day = await repository.lastSessionDay(
        key.routineId,
        parseIsoDate(key.iso),
      );
      if (day == null) {
        return null;
      }
      return repository.sessionScore(
        key.routineId,
        day,
        ref.watch(clockProvider)(),
      );
    });

/// Monday to Sunday of a routine around today.
final weekSummaryProvider = FutureProvider.family<WeekSummary, int>((
  ref,
  routineId,
) async {
  ref.watch(dataRevisionProvider);
  final repository = await ref.watch(repositoryProvider.future);
  return repository.weekSummary(routineId, ref.watch(clockProvider)());
});

/// Strength exercises whose weight goes up against last time.
int goingUpCount(List<PrescribedExercise> exercises) => exercises.where((e) {
  final now = e.weightKg;
  final before = e.previousKg;
  return now != null && before != null && now - before > 0.001;
}).length;

/// One figure of a summary: a label, a big value and a note under it.
class SummaryTile extends StatelessWidget {
  const SummaryTile({
    super.key,
    required this.label,
    required this.value,
    this.note,
    this.noteColor,
    this.filled = true,
  });

  final String label;
  final String value;
  final String? note;
  final Color? noteColor;

  /// Drawn on a tinted tile. Off for a plain row inside a card.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      decoration: filled
          ? BoxDecoration(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(AppRadius.tile),
            )
          : null,
      child: Column(
        children: [
          Text(label, style: muted, maxLines: 1),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (note != null)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                note!,
                maxLines: 1,
                style: muted?.copyWith(color: noteColor),
              ),
            ),
        ],
      ),
    );
  }
}

/// Reps, volume and sets on target of a score, side by side.
class ScoreTiles extends StatelessWidget {
  const ScoreTiles({
    super.key,
    required this.score,
    this.volumeChange,
    this.filled = true,
    this.notes = true,
  });

  final SessionScore score;

  /// Volume against the last session, in percent. Replaces the share of the
  /// planned volume under it.
  final double? volumeChange;
  final bool filled;

  /// Show the line under each value.
  final bool notes;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final repsPercent = score.repsPercent;
    final change = volumeChange;
    final good = positiveColor(context);
    return Row(
      key: const Key('score-tiles'),
      children: [
        Expanded(
          child: SummaryTile(
            key: const Key('score-reps'),
            filled: filled,
            label: s.repsTile(),
            value: '${score.reps}/${score.targetReps}',
            note: notes && repsPercent != null ? s.percent(repsPercent) : null,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: SummaryTile(
            key: const Key('score-volume'),
            filled: filled,
            label: s.volumeTile(),
            value: s.kgTotal(score.volumeKg),
            note: !notes
                ? null
                : change != null
                ? s.vsLast(change)
                : s.plannedVolume(score.volumePercent),
            noteColor: change == null
                ? null
                : change >= 0
                ? good
                : Theme.of(context).colorScheme.tertiary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: SummaryTile(
            key: const Key('score-target'),
            filled: filled,
            label: s.onTargetTile(),
            value: '${score.onTarget}/${score.plannedSets}',
            note: notes ? s.setsWord() : null,
          ),
        ),
      ],
    );
  }
}

/// Green that reads on cards in both themes.
Color positiveColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFF8BD69A)
    : const Color(0xFF1F5F2E);

/// The last session of the routine before [day]: its figures and a link to
/// its summary. Nothing when there is none.
class LastSessionCard extends ConsumerWidget {
  const LastSessionCard({
    super.key,
    required this.routineId,
    required this.day,
    this.title,
  });

  final int routineId;

  /// Sessions before this day count.
  final DateTime day;
  final String? title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final last = ref
        .watch(
          lastSessionProvider((routineId: routineId, iso: formatIsoDate(day))),
        )
        .value;
    if (last == null || last.score.isEmpty) {
      return const SizedBox.shrink();
    }
    final s = context.s;
    final theme = Theme.of(context);
    return Card(
      key: const Key('last-session'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  title ?? s.lastSession(),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${s.shortDay(last.day)} · '
                    '${s.workoutName(last.workoutName)}',
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ScoreTiles(score: last.score),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                key: const Key('last-session-detail'),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 44),
                ),
                onPressed: () => context.push(summaryPath(routineId, last.day)),
                child: Text(s.sessionDetail()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Last time · 8×50 · 8×50 · 7×50": the work sets of the last session of
/// a lift, under its prescription on Home.
class PreviousSetsLine extends ConsumerWidget {
  const PreviousSetsLine({
    super.key,
    required this.exercise,
    required this.day,
  });

  final PrescribedExercise exercise;
  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (exercise.exercise.kind != ExerciseKind.strength) {
      return const SizedBox.shrink();
    }
    final last = ref
        .watch(
          lastTimeProvider((
            exerciseKey: exercise.exercise.storageKey,
            targetReps: exercise.planReps,
            iso: formatIsoDate(day),
            equipmentId: exercise.equipmentId,
          )),
        )
        .value;
    final sets = <LiftSet>[
      for (final set in last?.sets ?? const <LiftSet>[])
        if (set.isWork) set,
    ];
    if (sets.isEmpty) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    return Container(
      key: Key('previous-${exercise.exercise.storageKey}'),
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        context.s.previousSets(sets),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// This week of the routine: a bar per day with the volume done (planned
/// days not done yet are outlined), sessions, volume and reps done.
class WeekSummaryCard extends ConsumerWidget {
  const WeekSummaryCard({super.key, required this.routineId});

  final int routineId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final week = ref.watch(weekSummaryProvider(routineId)).value;
    if (week == null || (week.planned == 0 && week.done == 0)) {
      return const SizedBox.shrink();
    }
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final labels = s.weekdayInitials;
    final top = week.days.fold<double>(
      0,
      (max, day) => day.volumeKg > max ? day.volumeKg : max,
    );
    final change = week.volumeChange;
    final reps = week.repsPercent;
    return Card(
      key: const Key('week-summary'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.thisWeek(), style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            SizedBox(
              height: 84,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var index = 0; index < 7; index++) ...[
                    if (index > 0) const SizedBox(width: 6),
                    Expanded(
                      child: _WeekBar(
                        day: week.days[index],
                        top: top,
                        label: labels[index],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SummaryTile(
                    key: const Key('week-sessions'),
                    label: s.sessionsTile(),
                    value: '${week.done}/${week.planned}',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SummaryTile(
                    key: const Key('week-volume'),
                    label: s.volumeTile(),
                    value: s.kgTotal(week.volumeKg),
                    note: change == null ? null : s.signedPercent(change),
                    noteColor: change == null
                        ? null
                        : change >= 0
                        ? positiveColor(context)
                        : scheme.tertiary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SummaryTile(
                    key: const Key('week-reps'),
                    label: s.repsDoneTile(),
                    value: reps == null ? '—' : s.percent(reps),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekBar extends StatelessWidget {
  const _WeekBar({required this.day, required this.top, required this.label});

  final WeekSummaryDay day;
  final double top;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    const full = 60.0;
    final done = day.volumeKg > 0 && top > 0;
    final height = done
        ? (day.volumeKg / top * full).clamp(6.0, full)
        : day.planned && !day.logged
        ? full * 0.8
        : 4.0;
    final decoration = done
        ? BoxDecoration(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(6),
          )
        : day.planned && !day.logged
        ? BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: scheme.outline),
          )
        : BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(6),
          );
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(height: height, decoration: decoration),
        const SizedBox(height: 4),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: day.isToday ? scheme.primary : scheme.onSurfaceVariant,
            fontWeight: day.isToday ? FontWeight.w700 : null,
          ),
        ),
      ],
    );
  }
}
