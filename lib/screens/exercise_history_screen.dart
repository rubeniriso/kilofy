import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/data/equipment_queries.dart';
import 'package:gym_app/data/stats_queries.dart';
import 'package:gym_app/domain/equipment_item.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/records.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/l10n/train_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/database_view.dart';
import 'package:gym_app/widgets/equipment_picker.dart';
import 'package:gym_app/widgets/record_badge.dart';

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

/// Every session of one exercise, newest first, with filters for the
/// current routine and the rep target.
class ExerciseHistoryScreen extends ConsumerStatefulWidget {
  const ExerciseHistoryScreen({super.key, required this.exerciseKey});

  final String exerciseKey;

  @override
  ConsumerState<ExerciseHistoryScreen> createState() =>
      _ExerciseHistoryScreenState();
}

class _ExerciseHistoryScreenState extends ConsumerState<ExerciseHistoryScreen> {
  var _onlyCurrent = false;
  int? _reps;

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
    return DatabaseView(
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
        final entries = [
          for (final entry in all)
            if ((!_onlyCurrent || entry.routineId == current) &&
                (_reps == null || entry.targetReps == _reps))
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
        final good = theme.brightness == Brightness.dark
            ? const Color(0xFF8BD69A)
            : const Color(0xFF1F5F2E);

        Widget stat(String label, String value, {Color? color}) => Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(
              border: Border.all(color: scheme.outlineVariant),
              borderRadius: BorderRadius.circular(14),
            ),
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
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        );

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text(
              s.exerciseName(exercise),
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilterChip(
                  key: const Key('history-current'),
                  label: Text(s.text('Current routine only')),
                  selected: _onlyCurrent,
                  onSelected: (value) => setState(() => _onlyCurrent = value),
                ),
                for (final reps in targets)
                  FilterChip(
                    key: Key('history-reps-$reps'),
                    label: Text(s.onlyReps(reps)),
                    selected: _reps == reps,
                    onSelected: (value) =>
                        setState(() => _reps = value ? reps : null),
                  ),
                for (final item in items)
                  if (used.contains(item.id) || linked.contains(item.id))
                    FilterChip(
                      key: Key('history-equipment-${item.id}'),
                      avatar: const Icon(
                        Icons.precision_manufacturing_outlined,
                        size: 18,
                      ),
                      label: Text(item.name),
                      selected: _equipment == item.id,
                      onSelected: (value) =>
                          setState(() => _equipment = value ? item.id : null),
                    ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              s.text('Equipment for this exercise'),
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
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
            const SizedBox(height: 12),
            Row(
              children: [
                stat(s.text('Sessions'), '${entries.length}'),
                const SizedBox(width: 8),
                stat(
                  s.text('Est. 1RM'),
                  records.estimatedMax == null
                      ? '–'
                      : s.weightWhole(records.estimatedMax!),
                ),
                const SizedBox(width: 8),
                stat(
                  oldest == null
                      ? s.text('Progress')
                      : s.sinceStart(oldest.day),
                  gain == null
                      ? '–'
                      : '${gain >= 0 ? '+' : '−'}${s.weightWithUnit(gain.abs())}',
                  color: gain != null && gain > 0 ? good : null,
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (entries.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  s.text('No sessions logged yet.'),
                  textAlign: TextAlign.center,
                ),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  border: Border.all(color: scheme.outlineVariant),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < entries.length; i++)
                      _HistoryRow(
                        entry: entries[i],
                        today: today,
                        currentRoutine: current,
                        divider: i < entries.length - 1,
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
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
    required this.divider,
  });

  final HistoryEntry entry;
  final DateTime today;
  final int? currentRoutine;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final workout = entry.routineId == currentRoutine || currentRoutine == null
        ? s.workoutName(entry.workoutName)
        : s.otherRoutine(entry.routineName);
    return Container(
      key: Key('history-${formatIsoDate(entry.day)}-${entry.routineId}'),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: divider
            ? Border(bottom: BorderSide(color: scheme.outlineVariant))
            : null,
      ),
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
