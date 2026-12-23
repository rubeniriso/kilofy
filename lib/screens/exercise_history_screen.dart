import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/data/equipment_queries.dart';
import 'package:gym_app/data/stats_queries.dart';
import 'package:gym_app/domain/equipment_item.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/records.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/l10n/stats_strings.dart';
import 'package:gym_app/l10n/train_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/theme.dart';
import 'package:gym_app/widgets/database_view.dart';
import 'package:gym_app/widgets/equipment_chart.dart';
import 'package:gym_app/widgets/equipment_picker.dart';
import 'package:gym_app/widgets/filter_menu.dart';
import 'package:gym_app/widgets/list_card.dart';
import 'package:gym_app/widgets/record_badge.dart';
import 'package:gym_app/widgets/screen_bar.dart';

final exerciseHistoryProvider =
    FutureProvider.family<List<HistoryEntry>, String>((ref, key) async {
      ref.watch(dataRevisionProvider);
      final repository = await ref.watch(repositoryProvider.future);
      return repository.exerciseHistory(Exercise.fromStorage(key));
    });

final _currentRoutineProvider = FutureProvider<int?>((ref) async {
  ref.watch(dataRevisionProvider);
  final repository = await ref.watch(repositoryProvider.future);
  return repository.currentRoutineId();
});

/// One exercise: how it moved, its records and every session, newest first,
/// with filters for the routine, the rep target and the equipment.
class ExerciseHistoryScreen extends ConsumerStatefulWidget {
  const ExerciseHistoryScreen({
    super.key,
    required this.exerciseKey,
    this.initialRoutine,
    this.initialReps,
  });

  final String exerciseKey;

  /// Filters to open with. Null shows every routine or rep target.
  final int? initialRoutine;
  final int? initialReps;

  @override
  ConsumerState<ExerciseHistoryScreen> createState() =>
      _ExerciseHistoryScreenState();
}

class _ExerciseHistoryScreenState extends ConsumerState<ExerciseHistoryScreen> {
  late var _routine = widget.initialRoutine;
  late var _reps = widget.initialReps;

  /// Only sets done with this equipment item. Null shows them all.
  int? _equipment;

  Future<void> _toggleEquipment(
    Exercise exercise,
    Set<int> linked,
    int id,
    bool on,
  ) async {
    final next = {...linked};
    on ? next.add(id) : next.remove(id);
    await ref.mutate(
      (repository) => repository.setEquipmentFor(exercise, next),
    );
  }

  Future<void> _newEquipment(Exercise exercise) async {
    final draft = await editEquipment(context, base: exercise.equipment);
    if (draft == null || !mounted) {
      return;
    }
    await ref.mutate(
      (repository) => repository.createEquipment(
        name: draft.name,
        base: draft.base,
        notes: draft.notes,
        incrementKg: draft.incrementKg,
        exercise: exercise,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final exercise = Exercise.fromStorage(widget.exerciseKey);
    final current = ref.watch(_currentRoutineProvider).value;
    final today = dateOnly(ref.watch(clockProvider)());
    final page = DatabaseView(
      value: ref.watch(exerciseHistoryProvider(widget.exerciseKey)),
      builder: (context, all) {
        final targets = {
          for (final entry in all)
            if (entry.targetReps != null) entry.targetReps!,
        }.toList()..sort();
        final items =
            ref.watch(equipmentItemsProvider).value ?? const <EquipmentItem>[];
        final linked = {
          for (final item
              in ref
                      .watch(exerciseEquipmentProvider(widget.exerciseKey))
                      .value ??
                  const <EquipmentItem>[])
            item.id,
        };
        final used = {
          for (final entry in all)
            for (final set in [...entry.sets, ...entry.warmups])
              ?set.equipmentId,
        };
        final routines = {
          for (final entry in all) entry.routineId: entry.routineName,
        };
        // A filter with nothing behind it would leave the page empty.
        final routine = routines.containsKey(_routine) ? _routine : null;
        final reps = targets.contains(_reps) ? _reps : null;
        final entries = [
          for (final entry in all)
            if ((routine == null || entry.routineId == routine) &&
                (reps == null || entry.targetReps == reps))
              ?_withEquipment(entry, _equipment),
        ];
        final sets = [for (final entry in entries) ...entry.sets];
        final records = recordsOf(sets);
        final oldest = entries.isEmpty ? null : entries.last;
        final newest = entries.isEmpty ? null : entries.first;
        double top(HistoryEntry entry) => entry.sets.isEmpty
            ? 0
            : entry.sets
                  .map((set) => set.weightKg)
                  .reduce((a, b) => a > b ? a : b);
        final gain = oldest == null || newest == null
            ? null
            : top(newest) - top(oldest);
        final (unit, points) = _chartOf(entries);

        Widget stat(String label, String value, {Color? color}) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontSize: 19,
                  color: color,
                ),
              ),
            ],
          ),
        );

        final filters = [
          if (routines.length > 1)
            FilterMenu<int?>(
              key: const Key('history-routine'),
              name: 'history-routine',
              options: [
                (null, s.text('All routines')),
                for (final MapEntry(:key, :value) in routines.entries)
                  (key, value),
              ],
              value: routine,
              onChanged: (value) => setState(() => _routine = value),
            ),
          if (targets.length > 1)
            FilterMenu<int?>(
              key: const Key('history-reps'),
              name: 'history-reps',
              options: [
                (null, s.text('All reps')),
                for (final target in targets) (target, s.onlyReps(target)),
              ],
              value: reps,
              onChanged: (value) => setState(() => _reps = value),
            ),
          if (items.any(
            (item) => used.contains(item.id) || linked.contains(item.id),
          ))
            FilterMenu<int?>(
              key: const Key('history-equipment'),
              name: 'history-equipment',
              options: [
                (null, s.text('All equipment')),
                for (final item in items)
                  if (used.contains(item.id) || linked.contains(item.id))
                    (item.id, item.name),
              ],
              value: _equipment,
              onChanged: (value) => setState(() => _equipment = value),
            ),
        ];

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            if (filters.isNotEmpty) ...[
              Wrap(spacing: 8, runSpacing: 8, children: filters),
              const SizedBox(height: 12),
            ],
            if (entries.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  s.text('No sessions logged yet.'),
                  textAlign: TextAlign.center,
                ),
              )
            else ...[
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (records.heaviest case final kg? when kg > 0)
                            stat(s.text('Heaviest'), s.weightWithUnit(kg))
                          else if (records.longestHold case final seconds?)
                            stat(s.text('Longest hold'), '$seconds s'),
                          if (records.estimatedMax case final max?)
                            stat(s.text('Est. 1RM'), s.weightWhole(max)),
                          if (gain != null && gain != 0)
                            stat(
                              s.sinceStart(oldest!.day),
                              '${gain > 0 ? '+' : '−'}'
                              '${s.weightWithUnit(gain.abs())}',
                              color: gain > 0
                                  ? goodColor(theme.brightness)
                                  : null,
                            )
                          else
                            stat(s.text('Sessions'), '${entries.length}'),
                        ],
                      ),
                      if (points.length > 1) ...[
                        const SizedBox(height: 12),
                        EquipmentChart(points: points, unit: unit),
                      ],
                    ],
                  ),
                ),
              ),
              if (records.bestByReps.isNotEmpty) ...[
                const SizedBox(height: 12),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.text('Best by reps'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 20,
                          runSpacing: 6,
                          children: [
                            for (final count in recordReps)
                              if (records.bestByReps[count] case final kg?)
                                Text(
                                  s.repsChip(count, kg),
                                  style: theme.textTheme.titleSmall,
                                ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              SectionLabel(s.text('Sessions')),
              ListCard(
                children: [
                  for (final entry in entries)
                    _HistoryRow(
                      entry: entry,
                      today: today,
                      currentRoutine: current,
                    ),
                ],
              ),
            ],
            SectionLabel(s.text('Equipment for this exercise')),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final item in items)
                  FilterChip(
                    key: Key('exercise-equipment-${item.id}'),
                    label: Text(item.name),
                    selected: linked.contains(item.id),
                    onSelected: (on) =>
                        _toggleEquipment(exercise, linked, item.id, on),
                  ),
                ActionChip(
                  key: const Key('exercise-equipment-new'),
                  avatar: const Icon(Icons.add, size: 18),
                  label: Text(s.text('New equipment')),
                  onPressed: () => _newEquipment(exercise),
                ),
              ],
            ),
          ],
        );
      },
    );
    return Column(
      children: [
        ScreenBar(
          title: s.exerciseName(exercise),
          subtitle: Text(s.exerciseDetail(exercise)),
        ),
        Expanded(child: page),
      ],
    );
  }
}

/// The best set of each session and equipment item, oldest first: its
/// weight or, for lifts never loaded, its seconds or reps.
(String unit, List<ProgressPoint> points) _chartOf(List<HistoryEntry> entries) {
  final sets = [for (final entry in entries) ...entry.sets];
  final loaded = sets.any((set) => set.weightKg > 0);
  final timed = sets.any((set) => set.timed);
  double value(LiftSet set) => loaded ? set.weightKg : set.reps.toDouble();
  final points = <ProgressPoint>[];
  for (final entry in entries.reversed) {
    final best = <int?, double>{};
    for (final set in entry.sets) {
      final before = best[set.equipmentId];
      if (before == null || value(set) > before) {
        best[set.equipmentId] = value(set);
      }
    }
    for (final MapEntry(:key, :value) in best.entries) {
      points.add(ProgressPoint(day: entry.day, value: value, equipmentId: key));
    }
  }
  return (loaded ? 'kg' : (timed ? 's' : 'reps'), points);
}

/// [entry] with only the sets done with item [id], or null when it has
/// none. A null [id] keeps every set.
HistoryEntry? _withEquipment(HistoryEntry entry, int? id) {
  if (id == null) {
    return entry;
  }
  final sets = [
    for (final set in entry.sets)
      if (set.equipmentId == id) set,
  ];
  if (sets.isEmpty) {
    return null;
  }
  return HistoryEntry(
    day: entry.day,
    routineId: entry.routineId,
    routineName: entry.routineName,
    workoutName: entry.workoutName,
    targetReps: entry.targetReps,
    sets: sets,
    warmups: [
      for (final set in entry.warmups)
        if (set.equipmentId == id) set,
    ],
    record: entry.record,
    note: entry.note,
  );
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.entry,
    required this.today,
    required this.currentRoutine,
  });

  final HistoryEntry entry;
  final DateTime today;
  final int? currentRoutine;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final workout = entry.routineId == currentRoutine || currentRoutine == null
        ? s.workoutName(entry.workoutName)
        : s.otherRoutine(entry.routineName);
    return Padding(
      key: Key('history-${formatIsoDate(entry.day)}-${entry.routineId}'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s.historyHeading(entry.day, today, workout),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (entry.record) const RecordBadge(),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            s.setsLine(entry.sets),
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          if (entry.warmups.isNotEmpty)
            Text(
              s.warmupLine(entry.warmups),
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          if (entry.note != null)
            Text(
              '«${entry.note}»',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
        ],
      ),
    );
  }
}
