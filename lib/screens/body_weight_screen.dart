import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/l10n/stats_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/list_card.dart';
import 'package:gym_app/widgets/progress_chart.dart';

final bodyWeightsProvider = FutureProvider<List<BodyWeightEntry>>((ref) async {
  ref.watch(dataRevisionProvider);
  final repository = await ref.watch(repositoryProvider.future);
  return repository.bodyWeights();
});

/// Progress › Weight: today's entry, the latest weight with its 30-day
/// change and chart, and the list of entries.
class BodyWeightScreen extends ConsumerStatefulWidget {
  const BodyWeightScreen({super.key});

  @override
  ConsumerState<BodyWeightScreen> createState() => _BodyWeightScreenState();
}

class _BodyWeightScreenState extends ConsumerState<BodyWeightScreen> {
  final _today = TextEditingController();
  var _months = 1;
  String? _error;

  @override
  void dispose() {
    _today.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final kg = context.s.parseWeightText(_today.text);
    if (kg == null || kg <= 0) {
      setState(() => _error = 'Enter your weight.');
      return;
    }
    final day = dateOnly(ref.read(clockProvider)());
    await ref.mutate((repository) => repository.saveBodyWeight(day, kg));
    if (!mounted) {
      return;
    }
    _today.clear();
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
  }

  Future<void> _delete(BodyWeightEntry entry) async {
    final s = context.s;
    // The snack bar can outlive this screen.
    final container = ProviderScope.containerOf(context, listen: false);
    final messenger = ScaffoldMessenger.of(context);
    await container.mutate(
      (repository) => repository.deleteBodyWeight(entry.day),
    );
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          content: Text(s.bodyWeightDeleted(entry.weightKg, entry.day)),
          action: SnackBarAction(
            label: s.text('Undo'),
            onPressed: () => container.mutate(
              (repository) => repository.restoreBodyWeight(entry),
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final entries = ref.watch(bodyWeightsProvider).value ?? const [];
    final today = dateOnly(ref.watch(clockProvider)());
    final latest = entries.isEmpty ? null : entries.last;
    BodyWeightEntry? monthAgo;
    final cut = addCalendarDays(today, -30);
    for (final entry in entries) {
      if (!entry.day.isAfter(cut)) {
        monthAgo = entry;
      }
    }
    monthAgo ??= entries.isEmpty ? null : entries.first;
    final change = latest == null || monthAgo == null || monthAgo == latest
        ? null
        : latest.weightKg - monthAgo.weightKg;
    final from = DateTime(today.year, today.month - _months, today.day);
    final points = [
      for (final entry in entries)
        if (!entry.day.isBefore(from))
          ProgressPoint(day: entry.day, value: entry.weightKg),
    ];

    return ListView(
      key: const Key('body-weight-screen'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                key: const Key('body-weight-field'),
                controller: _today,
                decoration: InputDecoration(
                  labelText: s.text('Today'),
                  hintText: latest == null ? null : s.weight(latest.weightKg),
                  suffixText: s.weightLabel,
                  errorText: _error == null ? null : s.text(_error!),
                  border: const OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
                ],
                onSubmitted: (_) => _save(),
              ),
            ),
            const SizedBox(width: 12),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: FilledButton(
                key: const Key('body-weight-save'),
                onPressed: _save,
                child: Text(s.text('Save')),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.text('Latest'),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            latest == null
                                ? '–'
                                : s.weightWithUnit(latest.weightKg),
                            key: const Key('body-weight-latest'),
                            style: theme.textTheme.headlineMedium,
                          ),
                        ],
                      ),
                    ),
                    if (change != null)
                      Text(
                        s.bodyWeightChange(change),
                        key: const Key('body-weight-change'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: 1, label: Text(s.text('1 month'))),
                    ButtonSegment(value: 3, label: Text(s.text('3 months'))),
                    ButtonSegment(value: 12, label: Text(s.text('1 year'))),
                  ],
                  selected: {_months},
                  onSelectionChanged: (selection) =>
                      setState(() => _months = selection.first),
                ),
                const SizedBox(height: 12),
                if (points.length < 2)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      s.text('Log your weight a few days to see the chart.'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  ProgressChart(points: points, unit: 'kg'),
              ],
            ),
          ),
        ),
        if (entries.isNotEmpty) ...[
          SectionLabel(s.text('Entries')),
          ListCard(
            children: [
              for (final entry in entries.reversed)
                Padding(
                  key: Key('body-weight-${formatIsoDate(entry.day)}'),
                  padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          entry.fromHealth
                              ? '${s.dayAndMonth(entry.day)} · '
                                    '${s.text('From Health Connect')}'
                              : s.dayAndMonth(entry.day),
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        s.weightWithUnit(entry.weightKg),
                        style: theme.textTheme.titleMedium,
                      ),
                      PopupMenuButton<void>(
                        tooltip: s.text('More'),
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            key: const Key('body-weight-delete'),
                            onTap: () => _delete(entry),
                            child: Text(s.text('Delete')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
