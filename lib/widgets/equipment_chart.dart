import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/domain/equipment_item.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/widgets/equipment_picker.dart';
import 'package:gym_app/widgets/progress_chart.dart';

/// A [ProgressChart] with one line, and a legend entry, for each equipment
/// item the sets were done with. Colours follow the item (its place among
/// the user's items), so they stay put.
class EquipmentChart extends ConsumerWidget {
  const EquipmentChart({super.key, required this.points, required this.unit});

  final List<ProgressPoint> points;
  final String unit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final used = points.map((point) => point.equipmentId).toSet();
    if (used.length < 2) {
      return ProgressChart(points: points, unit: unit);
    }
    final theme = Theme.of(context);
    final items = [
      ...ref.watch(equipmentItemsProvider).value ?? const <EquipmentItem>[],
    ]..sort((a, b) => a.id.compareTo(b.id));
    Color colorOf(int? id) {
      final slot = items.indexWhere((item) => item.id == id);
      return slot < 0
          ? theme.colorScheme.onSurfaceVariant
          : seriesColor(slot, theme.brightness);
    }

    final legend = <int?>[
      ...[for (final id in used) ?id]..sort(),
      if (used.contains(null)) null,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProgressChart(points: points, unit: unit, colorOf: colorOf),
        const SizedBox(height: 8),
        Wrap(
          key: const Key('progress-legend'),
          spacing: 16,
          runSpacing: 6,
          children: [
            for (final id in legend)
              Row(
                key: Key('progress-legend-${id ?? 'none'}'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: colorOf(id),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    items.where((item) => item.id == id).firstOrNull?.name ??
                        context.s.text('No equipment'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
