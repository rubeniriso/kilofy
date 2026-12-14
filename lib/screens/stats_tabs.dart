import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/data/stats_queries.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/records.dart';
import 'package:gym_app/domain/stats.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/l10n/stats_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/database_view.dart';
import 'package:gym_app/widgets/exercise_aids.dart';
import 'package:gym_app/widgets/record_badge.dart';

final allRecordsProvider = FutureProvider<List<ExerciseRecordCard>>((
  ref,
) async {
  ref.watch(dataRevisionProvider);
  final repository = await ref.watch(repositoryProvider.future);
  return repository.allRecords();
});

final weekVolumeProvider = FutureProvider.family<WeekVolume, String>((
  ref,
  iso,
) async {
  ref.watch(dataRevisionProvider);
  final repository = await ref.watch(repositoryProvider.future);
  return repository.weekVolume(parseIsoDate(iso));
});

final weeklyTonnageProvider = FutureProvider.family<List<WeekTonnage>, String>((
  ref,
  iso,
) async {
  ref.watch(dataRevisionProvider);
  final repository = await ref.watch(repositoryProvider.future);
  return repository.weeklyTonnage(parseIsoDate(iso));
});

/// Monday of the week holding [day].
DateTime mondayOf(DateTime day) {
  final date = dateOnly(day);
  return addCalendarDays(date, 1 - date.weekday);
}

/// Progress › Records: one card per exercise, newest record first.
class RecordsTab extends ConsumerWidget {
  const RecordsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final theme = Theme.of(context);
    return DatabaseView(
      value: ref.watch(allRecordsProvider),
      builder: (context, cards) {
        if (cards.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                s.text('Log a workout to see your records.'),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          children: [
            for (final card in cards) ...[
              _RecordCard(card),
              const SizedBox(height: 12),
            ],
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                s.text(
                  'Estimated 1RM uses the Epley formula on your best set of 10 reps or fewer. Best set = weight × reps.',
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard(this.card);

  final ExerciseRecordCard card;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final records = card.records;
    final brightness = theme.brightness;

    Widget figure(String label, String value) => Expanded(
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
        ],
      ),
    );

    final estimate = records.estimatedMax;
    final best = records.bestSet;
    return Container(
      key: Key('records-${card.exercise.storageKey}'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => openExerciseHistory(context, card.exercise),
                  child: Text(
                    s.exerciseName(card.exercise),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              if (card.newInLastSession)
                Container(
                  key: const Key('record-new'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: RecordPalette.background(brightness),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    s.text('New record'),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: RecordPalette.foreground(brightness),
                    ),
                  ),
                )
              else if (records.lastRecordDay != null)
                Text(
                  s.chartDay(records.lastRecordDay!),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (records.heaviest != null)
            Row(
              children: [
                figure(
                  s.text('Estimated 1RM'),
                  estimate == null ? '–' : s.weightWhole(estimate),
                ),
                figure(s.text('Heaviest'), s.weightWithUnit(records.heaviest!)),
                figure(
                  s.text('Best set'),
                  best == null ? '–' : s.weightWhole(best.volume),
                ),
              ],
            ),
          if (records.longestHold != null) ...[
            if (records.heaviest != null) const SizedBox(height: 12),
            Row(
              children: [
                figure(s.text('Longest hold'), '${records.longestHold} s'),
              ],
            ),
          ],
          if (records.bestByReps.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              s.text('Best by reps'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final reps in recordReps)
                  if (records.bestByReps[reps] != null)
                    _RepChip(
                      label: s.repsChip(reps, records.bestByReps[reps]!),
                      fresh:
                          card.newInLastSession &&
                          card.newRepRecords.contains(reps),
                    ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _RepChip extends StatelessWidget {
  const _RepChip({required this.label, required this.fresh});

  final String label;
  final bool fresh;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: fresh
            ? RecordPalette.background(brightness)
            : theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: fresh ? FontWeight.w600 : null,
          color: fresh ? RecordPalette.foreground(brightness) : null,
        ),
      ),
    );
  }
}

/// Groups the volume tab lists, in this order. Biceps and triceps count
/// together as arms.
const _volumeGroups = [
  [MuscleGroup.legs],
  [MuscleGroup.back],
  [MuscleGroup.chest],
  [MuscleGroup.shoulders],
  [MuscleGroup.biceps, MuscleGroup.triceps],
  [MuscleGroup.core],
];

/// Progress › Volume: work sets per muscle group, week by week.
class VolumeTab extends ConsumerStatefulWidget {
  const VolumeTab({super.key});

  @override
  ConsumerState<VolumeTab> createState() => _VolumeTabState();
}

class _VolumeTabState extends ConsumerState<VolumeTab> {
  var _weeksAgo = 0;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final thisWeek = mondayOf(ref.watch(clockProvider)());
    final start = addCalendarDays(thisWeek, -7 * _weeksAgo);
    final volume = ref.watch(weekVolumeProvider(formatIsoDate(start)));
    final tonnage = ref.watch(weeklyTonnageProvider(formatIsoDate(start)));
    final warning = theme.brightness == Brightness.dark
        ? const Color(0xFFFFB866)
        : const Color(0xFF8A4B00);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      children: [
        Row(
          children: [
            IconButton(
              key: const Key('volume-previous'),
              tooltip: s.text('Previous week'),
              onPressed: () => setState(() => _weeksAgo++),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    s.weekLabel(_weeksAgo),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    s.weekRange(
                      start,
                      addCalendarDays(start, 6),
                      volume.value?.sessions ?? 0,
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              key: const Key('volume-next'),
              tooltip: s.text('Next week'),
              onPressed: _weeksAgo == 0
                  ? null
                  : () => setState(() => _weeksAgo--),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
          decoration: BoxDecoration(
            border: Border.all(color: scheme.outlineVariant),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      s.text('Work sets per muscle group'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Text(
                    s.setsGoal(weeklySetsLow, weeklySetsHigh),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              for (final groups in _volumeGroups)
                _GroupBar(
                  label: groups.length > 1
                      ? s.text('Arms')
                      : s.muscleGroup(groups.single),
                  sets: groups.fold(
                    0,
                    (sum, group) =>
                        sum + (volume.value?.setsByGroup[group] ?? 0),
                  ),
                  warning: warning,
                  keyName: groups.first.name,
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: scheme.outlineVariant),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s.text('Tonnes per week'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              _TonnageBars(weeks: tonnage.value ?? const []),
              const SizedBox(height: 6),
              if (tonnage.value case final weeks? when weeks.isNotEmpty)
                Row(
                  children: [
                    Text(
                      s.chartDay(weeks.first.start),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${s.weekLabel(_weeksAgo)} · ${s.tonnes(weeks.last.kg)}',
                      key: const Key('volume-tonnes'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            s.text(
              'Counts the sets done without warm-ups. Each exercise adds to its main muscle group.',
            ),
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _GroupBar extends StatelessWidget {
  const _GroupBar({
    required this.label,
    required this.sets,
    required this.warning,
    required this.keyName,
  });

  final String label;
  final int sets;
  final Color warning;
  final String keyName;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final low = sets < weeklySetsWarning;
    final share = (sets / (weeklySetsHigh + 4)).clamp(0.0, 1.0);
    return Padding(
      key: Key('volume-$keyName'),
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
              Text(
                low ? s.lowSets(sets) : '$sets',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: low ? warning : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              return Stack(
                children: [
                  Container(
                    height: 10,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  // The 10–20 set band.
                  Positioned(
                    left: width * weeklySetsLow / (weeklySetsHigh + 4),
                    width:
                        width *
                        (weeklySetsHigh - weeklySetsLow) /
                        (weeklySetsHigh + 4),
                    top: 0,
                    bottom: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                  if (sets > 0)
                    Container(
                      height: 10,
                      width: width * share,
                      decoration: BoxDecoration(
                        color: low ? warning : scheme.primary,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _TonnageBars extends StatelessWidget {
  const _TonnageBars({required this.weeks});

  final List<WeekTonnage> weeks;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final top = weeks.fold(
      0.0,
      (most, week) => week.kg > most ? week.kg : most,
    );
    return SizedBox(
      height: 90,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < weeks.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: FractionallySizedBox(
                heightFactor: top <= 0
                    ? 0.02
                    : (weeks[i].kg / top).clamp(0.02, 1.0),
                alignment: Alignment.bottomCenter,
                child: Container(
                  decoration: BoxDecoration(
                    color: i == weeks.length - 1
                        ? scheme.primary
                        : scheme.primaryContainer,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(6),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
