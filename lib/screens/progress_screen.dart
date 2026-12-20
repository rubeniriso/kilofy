import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/domain/equipment_item.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/database_view.dart';
import 'package:gym_app/widgets/equipment_picker.dart';
import 'package:gym_app/widgets/progress_chart.dart';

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
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: rows.length,
          separatorBuilder: (context, index) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final row = rows[index];
            final s = context.s;
            return Card(
              margin: EdgeInsets.zero,
              child: ListTile(
                title: Text(
                  s.progressTitle(
                    exercise: row.exercise,
                    title: row.title,
                    targetReps: row.targetReps,
                  ),
                ),
                subtitle: Text(
                  row.latestUnit == 'kg' && row.latestValue != null
                      ? s.weightWithUnit(row.latestValue!)
                      : row.latestLabel ?? s.text('No sessions yet'),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  final reps = row.targetReps;
                  final query = reps == null ? '' : '?reps=$reps';
                  context.push(
                    '/routines/$routineId/progress/${row.exercise.storageKey}$query',
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

class ExerciseProgressScreen extends ConsumerWidget {
  const ExerciseProgressScreen({
    super.key,
    required this.routineId,
    required this.exerciseKey,
    this.targetReps,
  });

  final int routineId;
  final String exerciseKey;
  final int? targetReps;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(
      exerciseProgressProvider((
        routineId: routineId,
        exerciseKey: exerciseKey,
        targetReps: targetReps,
      )),
    );
    final items =
        ref.watch(equipmentItemsProvider).value ?? const <EquipmentItem>[];
    return DatabaseView(
      value: progress,
      builder: (context, data) => _ProgressBody(
        progress: data,
        targetReps: targetReps,
        equipment: items,
      ),
    );
  }
}

class _ProgressBody extends StatefulWidget {
  const _ProgressBody({
    required this.progress,
    this.targetReps,
    this.equipment = const [],
  });

  final ExerciseProgress progress;
  final int? targetReps;

  /// The user's equipment items, to name and colour the split lines.
  final List<EquipmentItem> equipment;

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
    final reps = widget.targetReps;
    // Sets done with different equipment items get a line each. Colours
    // follow the item (its place among the user's items), so they stay put.
    final used = points.map((point) => point.equipmentId).toSet();
    final split = used.length > 1;
    final items = [...widget.equipment]..sort((a, b) => a.id.compareTo(b.id));
    final brightness = theme.brightness;
    Color colorOf(int? id) {
      final slot = items.indexWhere((item) => item.id == id);
      return slot < 0
          ? theme.colorScheme.onSurfaceVariant
          : seriesColor(slot, brightness);
    }

    String nameOf(int? id) {
      for (final item in items) {
        if (item.id == id) {
          return item.name;
        }
      }
      return s.text('No equipment');
    }

    final legend = [for (final id in used) ?id]..sort();
    if (used.contains(null)) {
      legend.add(-1);
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          reps == null
              ? s.exerciseName(widget.progress.exercise)
              : s.exerciseWithReps(widget.progress.exercise, reps),
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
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
          ProgressChart(
            points: points,
            unit: selected.unit,
            colorOf: split ? colorOf : null,
          ),
          if (split) ...[
            const SizedBox(height: 8),
            Wrap(
              key: const Key('progress-legend'),
              spacing: 16,
              runSpacing: 6,
              children: [
                for (final id in legend)
                  _LegendEntry(
                    key: Key('progress-legend-${id < 0 ? 'none' : id}'),
                    color: colorOf(id < 0 ? null : id),
                    label: nameOf(id < 0 ? null : id),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          for (final point in points.reversed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  if (split) ...[
                    _Dot(color: colorOf(point.equipmentId)),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      '${s.longDate(point.day)} · ${_value(point.value, selected.unit)} '
                      '${selected.unit == 'kg' ? s.weightLabel : selected.unit}'
                      '${split ? ' · ${nameOf(point.equipmentId)}' : ''}',
                    ),
                  ),
                ],
              ),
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

class _LegendEntry extends StatelessWidget {
  const _LegendEntry({super.key, required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Dot(color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
