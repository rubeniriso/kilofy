import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/data/stats_queries.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/stats.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/l10n/stats_strings.dart';
import 'package:gym_app/l10n/train_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/deload_notice.dart';
import 'package:gym_app/widgets/exercise_aids.dart';
import 'package:gym_app/widgets/gym_crowd_sheet.dart';
import 'package:gym_app/widgets/record_badge.dart';

/// Route of the end-of-workout summary for a routine's session on [day].
String summaryPath(int routineId, DateTime day) =>
    '/summary?routine=$routineId&day=${formatIsoDate(day)}';

final sessionSummaryProvider =
    FutureProvider.family<SessionSummary?, ({int routineId, String iso})>((
      ref,
      key,
    ) async {
      ref.watch(dataRevisionProvider);
      final repository = await ref.watch(repositoryProvider.future);
      return repository.sessionSummary(key.routineId, parseIsoDate(key.iso));
    });

/// Set indexes of each exercise that beat a record in a session.
final sessionRecordsProvider =
    FutureProvider.family<
      Map<Exercise, Set<int>>,
      ({int routineId, String iso})
    >((ref, key) async {
      ref.watch(dataRevisionProvider);
      final repository = await ref.watch(repositoryProvider.future);
      final records = await repository.sessionRecords(
        key.routineId,
        parseIsoDate(key.iso),
      );
      return {
        for (final entry in records.entries)
          entry.key: entry.value.keys.toSet(),
      };
    });

/// Shown when a workout ends: time, volume, sets, rests, new records and
/// how each exercise went against last time.
class SessionSummaryScreen extends ConsumerWidget {
  const SessionSummaryScreen({
    super.key,
    required this.routineId,
    required this.day,
    this.extra,
  });

  final int routineId;
  final DateTime day;

  /// Room for more below the comparisons, such as the session note.
  final Widget? extra;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(
      sessionSummaryProvider((routineId: routineId, iso: formatIsoDate(day))),
    );
    return summary.when(
      loading: () => const SizedBox.shrink(),
      error: (error, _) => Center(child: Text('$error')),
      data: (data) => data == null
          ? Center(
              child: FilledButton(
                onPressed: () => context.go('/'),
                child: Text(context.s.text('Done')),
              ),
            )
          : _Summary(
              data,
              extra:
                  extra ??
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DeloadNotices(routineId: data.routineId, day: data.day),
                      SessionNoteField(
                        routineId: data.routineId,
                        day: data.day,
                      ),
                    ],
                  ),
            ),
    );
  }
}

class _Summary extends ConsumerWidget {
  const _Summary(this.summary, {this.extra});

  final SessionSummary summary;
  final Widget? extra;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final crowd = summary.gymCrowd;
    // Only workouts with times: a day typed in later has no gym to recall.
    final VoidCallback? onCrowd = summary.timing.duration == null
        ? null
        : () => askAndSaveGymCrowd(
            context,
            ref,
            summary.routineId,
            summary.day,
            current: crowd,
          );
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final timing = summary.timing;
    final duration = timing.duration;
    final change = summary.volumeChange;
    final good = theme.brightness == Brightness.dark
        ? const Color(0xFF8BD69A)
        : const Color(0xFF1F5F2E);
    final records = summary.records;

    Widget tile(
      String label,
      String value,
      String? note, {
      Key? key,
      Color? noteColor,
      VoidCallback? onTap,
    }) {
      final box = Container(
        key: key,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          border: Border.all(color: scheme.outlineVariant),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (note != null)
              Text(
                note,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: noteColor ?? scheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      );
      if (onTap == null) {
        return box;
      }
      return InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: box,
      );
    }

    final tiles = <Widget>[
      if (duration != null)
        tile(
          s.text('Duration'),
          s.minutes(duration),
          '${s.clockTime(timing.start!)} – ${s.clockTime(timing.end!)}',
          key: const Key('summary-duration'),
        ),
      tile(
        s.text('Volume'),
        s.kgTotal(summary.volumeKg),
        change == null ? null : s.volumeVsLast(change),
        key: const Key('summary-volume'),
        noteColor: change != null && change > 0 ? good : null,
      ),
      tile(
        s.text('Sets'),
        summary.plannedSets > 0
            ? '${summary.workSets} / ${summary.plannedSets}'
            : '${summary.workSets}',
        summary.warmups > 0 ? s.plusWarmups(summary.warmups) : null,
        key: const Key('summary-sets'),
      ),
      if (timing.averageRest != null)
        tile(
          s.text('Average rest'),
          s.restClock(timing.averageRest!),
          summary.targetRestSeconds > 0
              ? s.restTarget(Duration(seconds: summary.targetRestSeconds))
              : null,
          key: const Key('summary-rest'),
        ),
      if (onCrowd != null)
        tile(
          s.text('Gym'),
          crowd == null ? '–' : s.gymCrowd(crowd),
          crowd == null ? s.gymCrowdQuestion : null,
          key: const Key('summary-gym-crowd'),
          onTap: onCrowd,
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: good.withValues(alpha: 0.18),
                    child: Icon(Icons.check, color: good, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.text('Workout done'),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${s.workoutName(summary.workoutName)} · '
                          '${s.longDate(summary.day)}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = (constraints.maxWidth - 10) / 2;
                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final tile in tiles)
                        SizedBox(width: width, child: tile),
                    ],
                  );
                },
              ),
              if (records.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  key: const Key('summary-records'),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: RecordPalette.background(theme.brightness),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.emoji_events_outlined,
                            size: 20,
                            color: RecordPalette.foreground(theme.brightness),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            s.newRecords(records.length),
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: RecordPalette.foreground(theme.brightness),
                            ),
                          ),
                        ],
                      ),
                      for (final record in records)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            s.recordLine(record.exercise, record.broken),
                            style: TextStyle(
                              color: RecordPalette.foreground(theme.brightness),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              if (summary.comparisons.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
                  child: Text(
                    s.text('Compared with last time'),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    border: Border.all(color: scheme.outlineVariant),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < summary.comparisons.length; i++)
                        _ComparisonRow(
                          summary.comparisons[i],
                          divider: i < summary.comparisons.length - 1,
                          good: good,
                        ),
                    ],
                  ),
                ),
              ],
              ?extra,
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Row(
              children: [
                OutlinedButton.icon(
                  key: const Key('summary-edit'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 52),
                  ),
                  onPressed: () => context.push(
                    '/routines/${summary.routineId}/log'
                    '?day=${formatIsoDate(summary.day)}',
                  ),
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(s.text('Edit log')),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    key: const Key('summary-done'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    onPressed: () => context.go('/'),
                    child: Text(s.text('Done')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ComparisonRow extends StatelessWidget {
  const _ComparisonRow(
    this.comparison, {
    required this.divider,
    required this.good,
  });

  final ExerciseComparison comparison;
  final bool divider;
  final Color good;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = switch (comparison.trend) {
      Trend.up => good,
      Trend.down => scheme.error,
      _ => scheme.onSurfaceVariant,
    };
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: divider
            ? Border(bottom: BorderSide(color: scheme.outlineVariant))
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${s.exerciseName(comparison.exercise)} '
              '${comparison.sets}×${comparison.reps}',
            ),
          ),
          Text(
            s.trend(comparison),
            style: TextStyle(fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }
}
