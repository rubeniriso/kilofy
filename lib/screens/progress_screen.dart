import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/stats.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/l10n/stats_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/screens/stats_tabs.dart';
import 'package:gym_app/theme.dart';
import 'package:gym_app/widgets/database_view.dart';
import 'package:gym_app/widgets/list_card.dart';
import 'package:gym_app/widgets/progress_chart.dart';
import 'package:gym_app/widgets/record_badge.dart';
import 'package:gym_app/widgets/screen_bar.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key, required this.routineId});

  final int routineId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(routineProgressProvider(routineId));
    return DatabaseView(
      value: progress,
      builder: (context, rows) {
        if (rows.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                context.s.text('Add an exercise to a workout to see progress.'),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        final monday = mondayOf(ref.watch(clockProvider)());
        final fresh = {
          for (final card
              in ref.watch(allRecordsProvider).value ??
                  const <ExerciseRecordCard>[])
            if (card.records.lastRecordDay case final day?
                when !day.isBefore(monday))
              card.exercise,
        };
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            _RecordsBanner(fresh: fresh.toList()),
            const SizedBox(height: 12),
            ListCard(
              children: [
                for (final row in rows)
                  _ExerciseRow(
                    routineId: routineId,
                    row: row,
                    // The same lift at two rep targets has two rows.
                    byReps:
                        rows
                            .where((other) => other.exercise == row.exercise)
                            .length >
                        1,
                    record: fresh.contains(row.exercise),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// The records of this week, and the way to all of them.
class _RecordsBanner extends StatelessWidget {
  const _RecordsBanner({required this.fresh});

  /// Exercises with a record since Monday.
  final List<Exercise> fresh;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = context.s;
    final any = fresh.isNotEmpty;
    final color = any
        ? RecordPalette.foreground(theme.brightness)
        : theme.colorScheme.onSurface;
    return Material(
      color: any
          ? RecordPalette.background(theme.brightness)
          : theme.colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const Key('progress-records'),
        onTap: () => context.push('/records'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Row(
            children: [
              Icon(Icons.emoji_events_outlined, color: color),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      any ? s.weekRecords(fresh.length) : s.text('Records'),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: color,
                      ),
                    ),
                    if (any)
                      Text(
                        fresh.map(s.exerciseName).join(', '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: color,
                        ),
                      ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

/// An exercise of the routine: how it moved, and where it is now.
class _ExerciseRow extends StatelessWidget {
  const _ExerciseRow({
    required this.routineId,
    required this.row,
    required this.byReps,
    required this.record,
  });

  final int routineId;
  final RoutineExerciseProgress row;
  final bool byReps;
  final bool record;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = context.s;
    // Machines weigh differently: the trend is the one of the last used.
    final points = [
      for (final point in row.points)
        if (point.equipmentId == row.points.last.equipmentId) point,
    ];
    final inKg = row.latestUnit == 'kg';
    final gain = points.length < 2
        ? 0.0
        : points.last.value - points.first.value;
    final latest = row.latestValue;
    final value = latest == null
        ? null
        : !inKg
        ? row.latestLabel
        : row.exercise.isBodyweight || row.exercise.timed
        ? (latest == 0 ? null : s.load(latest))
        : s.weightWithUnit(latest);
    return InkWell(
      key: Key('progress-${row.exercise.storageKey}-${row.targetReps}'),
      onTap: () {
        final reps = byReps && row.targetReps != null
            ? '?reps=${row.targetReps}'
            : '';
        context.push(
          '/routines/$routineId/progress/${row.exercise.storageKey}$reps',
        );
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.progressTitle(
                        exercise: row.exercise,
                        title: row.title,
                        targetReps: row.targetReps,
                      ),
                      style: theme.textTheme.titleMedium,
                    ),
                    Row(
                      children: [
                        if (record) ...[
                          Icon(
                            Icons.emoji_events_outlined,
                            size: 16,
                            color: RecordPalette.icon(theme.brightness),
                            semanticLabel: s.text('Record'),
                          ),
                          const SizedBox(width: 4),
                        ],
                        Flexible(
                          child: Text(
                            points.isEmpty
                                ? s.text('No sessions yet')
                                : inKg && gain != 0
                                ? s.gainSince(gain, points.first.day)
                                : s.sessionCount(row.sessions),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: inKg && gain > 0
                                  ? goodColor(theme.brightness)
                                  : scheme.onSurfaceVariant,
                              fontWeight: inKg && gain > 0
                                  ? FontWeight.w600
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (points.length > 1) ...[
                const SizedBox(width: 12),
                ExcludeSemantics(
                  child: Sparkline(
                    values: [for (final point in points) point.value],
                  ),
                ),
              ],
              SizedBox(
                width: value == null ? 0 : 76,
                child: Text(
                  value ?? '',
                  textAlign: TextAlign.end,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

/// Progress of a cardio exercise in a routine: its chart and sessions.
class ExerciseProgressScreen extends ConsumerWidget {
  const ExerciseProgressScreen({
    super.key,
    required this.routineId,
    required this.exerciseKey,
  });

  final int routineId;
  final String exerciseKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(
      exerciseProgressProvider((
        routineId: routineId,
        exerciseKey: exerciseKey,
        targetReps: null,
      )),
    );
    final exercise = Exercise.fromStorage(exerciseKey);
    return Column(
      children: [
        ScreenBar(
          title: context.s.exerciseName(exercise),
          subtitle: Text(context.s.exerciseDetail(exercise)),
        ),
        Expanded(
          child: DatabaseView(
            value: progress,
            builder: (context, data) => _ProgressBody(progress: data),
          ),
        ),
      ],
    );
  }
}

class _ProgressBody extends StatefulWidget {
  const _ProgressBody({required this.progress});

  final ExerciseProgress progress;

  @override
  State<_ProgressBody> createState() => _ProgressBodyState();
}

class _ProgressBodyState extends State<_ProgressBody> {
  var _series = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = context.s;
    final series = widget.progress.series;
    final selected = series[_series.clamp(0, series.length - 1)];
    final points = selected.points;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        if (series.length > 1) ...[
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: [
              for (var index = 0; index < series.length; index++)
                ButtonSegment(
                  value: index,
                  label: Text(s.seriesLabel(series[index].label)),
                ),
            ],
            selected: {_series},
            onSelectionChanged: (selection) {
              setState(() => _series = selection.first);
            },
          ),
          const SizedBox(height: 16),
        ] else
          Text(
            s.seriesLabel(selected.label),
            style: theme.textTheme.titleMedium,
          ),
        const SizedBox(height: 8),
        if (points.isEmpty)
          Text(
            s.text('No sessions logged yet.'),
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          )
        else ...[
          ProgressChart(points: points, unit: selected.unit),
          SectionLabel(s.text('Sessions')),
          ListCard(
            children: [
              for (final point in points.reversed)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Text(
                    '${s.longDate(point.day)} · '
                    '${_value(point.value, selected.unit)} ${selected.unit}',
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  String _value(double value, String unit) {
    if (unit == 'min') {
      return value.round().toString();
    }
    return context.s.weight(value);
  }
}
