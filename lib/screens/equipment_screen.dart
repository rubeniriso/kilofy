import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/data/equipment_queries.dart';
import 'package:gym_app/domain/equipment_item.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/database_view.dart';
import 'package:gym_app/widgets/equipment_picker.dart';

/// The user's equipment items: create, rename and delete. Which exercises
/// use each one is set from the exercise's page.
class EquipmentScreen extends ConsumerWidget {
  const EquipmentScreen({super.key});

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final draft = await editEquipment(context);
    if (draft == null || !context.mounted) {
      return;
    }
    await ref.mutate(
      (repository) => repository.createEquipment(
        name: draft.name,
        base: draft.base,
        notes: draft.notes,
        incrementKg: draft.incrementKg,
      ),
    );
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    EquipmentItem item,
  ) async {
    final draft = await editEquipment(context, item: item);
    if (draft == null || !context.mounted) {
      return;
    }
    await ref.mutate(
      (repository) => repository.updateEquipment(
        item.id,
        name: draft.name,
        base: draft.base,
        notes: draft.notes,
        incrementKg: draft.incrementKg,
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    EquipmentItem item,
  ) async {
    final s = context.s;
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.deleteEquipmentTitle(item.name)),
        content: Text(
          s.text('Sets logged with it keep their weights and lose the tag.'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.text('Cancel')),
          ),
          FilledButton(
            key: const Key('equipment-delete-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.text('Delete')),
          ),
        ],
      ),
    );
    if (sure != true || !context.mounted) {
      return;
    }
    await ref.mutate((repository) => repository.deleteEquipment(item.id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final theme = Theme.of(context);
    return DatabaseView(
      value: ref.watch(equipmentItemsProvider),
      builder: (context, items) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(
            s.text(
              'Machines that weigh differently, like the inside and the '
              'outside cable. Choose them per set in Train to follow each '
              'one apart.',
            ),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                s.text('No equipment yet.'),
                textAlign: TextAlign.center,
              ),
            ),
          for (final item in items)
            ListTile(
              key: Key('equipment-item-${item.id}'),
              contentPadding: EdgeInsets.zero,
              title: Text(item.name),
              subtitle: Text(
                [
                  s.equipment(item.base),
                  if (item.incrementKg != null)
                    '+${s.weightWithUnit(item.incrementKg!)}',
                  ?item.notes,
                ].join(' · '),
              ),
              onTap: () => _edit(context, ref, item),
              trailing: IconButton(
                key: Key('equipment-delete-${item.id}'),
                tooltip: s.text('Delete'),
                onPressed: () => _delete(context, ref, item),
                icon: const Icon(Icons.delete_outline),
              ),
            ),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              key: const Key('equipment-add'),
              onPressed: () => _create(context, ref),
              icon: const Icon(Icons.add),
              label: Text(s.text('New equipment')),
            ),
          ),
        ],
      ),
    );
  }
}
