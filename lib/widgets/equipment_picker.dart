import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/data/equipment_queries.dart';
import 'package:gym_app/domain/equipment_item.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/bottom_sheet.dart';

/// Every equipment item of the user, by name.
final equipmentItemsProvider = FutureProvider<List<EquipmentItem>>((ref) async {
  ref.watch(dataRevisionProvider);
  final repository = await ref.watch(repositoryProvider.future);
  return repository.equipmentItems();
});

/// Items one exercise can be done with, by exercise key.
final exerciseEquipmentProvider =
    FutureProvider.family<List<EquipmentItem>, String>((ref, key) async {
      ref.watch(dataRevisionProvider);
      final repository = await ref.watch(repositoryProvider.future);
      return repository.equipmentFor(Exercise.fromStorage(key));
    });

/// Name of item [id] among [items], or null.
String? equipmentName(List<EquipmentItem>? items, int? id) {
  if (id == null || items == null) {
    return null;
  }
  for (final item in items) {
    if (item.id == id) {
      return item.name;
    }
  }
  return null;
}

/// The chosen item of [pickEquipment]: an id, or null for none.
typedef EquipmentChoice = ({int? id});

/// Asks which equipment item [exercise] is done with. Null when cancelled.
/// A new item can be created from here; it is linked to the exercise.
Future<EquipmentChoice?> pickEquipment(
  BuildContext context,
  WidgetRef ref,
  Exercise exercise, {
  int? current,
}) {
  return showAppBottomSheet<EquipmentChoice>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _EquipmentSheet(exercise: exercise, current: current),
  );
}

class _EquipmentSheet extends ConsumerWidget {
  const _EquipmentSheet({required this.exercise, required this.current});

  final Exercise exercise;
  final int? current;

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final draft = await editEquipment(context, base: exercise.equipment);
    if (draft == null || !context.mounted) {
      return;
    }
    final id = await ref.mutate(
      (repository) => repository.createEquipment(
        name: draft.name,
        base: draft.base,
        notes: draft.notes,
        incrementKg: draft.incrementKg,
        exercise: exercise,
      ),
    );
    if (context.mounted) {
      Navigator.pop(context, (id: id));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final items =
        ref.watch(exerciseEquipmentProvider(exercise.storageKey)).value ??
        const <EquipmentItem>[];
    Widget tile(int? id, String label, {String? subtitle}) => ListTile(
      key: Key('equipment-choice-${id ?? 'none'}'),
      leading: Icon(
        id == current ? Icons.radio_button_checked : Icons.radio_button_off,
      ),
      title: Text(label),
      subtitle: subtitle == null ? null : Text(subtitle),
      onTap: () => Navigator.pop(context, (id: id)),
    );
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                s.text('Equipment'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            tile(null, s.text('No specific equipment')),
            for (final item in items)
              tile(item.id, item.name, subtitle: item.notes),
            ListTile(
              key: const Key('equipment-new'),
              leading: const Icon(Icons.add),
              title: Text(s.text('New equipment')),
              onTap: () => _create(context, ref),
            ),
            ListTile(
              key: const Key('equipment-manage'),
              leading: const Icon(Icons.settings_outlined),
              title: Text(s.text('Manage equipment')),
              onTap: () {
                Navigator.pop(context);
                context.push('/equipment');
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// What [editEquipment] returns.
class EquipmentDraft {
  const EquipmentDraft({
    required this.name,
    required this.base,
    this.notes,
    this.incrementKg,
  });

  final String name;
  final Equipment base;
  final String? notes;
  final double? incrementKg;
}

/// Name, kind, notes and weight step of an item. Null when cancelled.
Future<EquipmentDraft?> editEquipment(
  BuildContext context, {
  EquipmentItem? item,
  Equipment base = Equipment.cable,
}) {
  return showDialog<EquipmentDraft>(
    context: context,
    builder: (context) =>
        _EquipmentDialog(item: item, base: item?.base ?? base),
  );
}

class _EquipmentDialog extends StatefulWidget {
  const _EquipmentDialog({required this.item, required this.base});

  final EquipmentItem? item;
  final Equipment base;

  @override
  State<_EquipmentDialog> createState() => _EquipmentDialogState();
}

class _EquipmentDialogState extends State<_EquipmentDialog> {
  late final _name = TextEditingController(text: widget.item?.name ?? '');
  late final _notes = TextEditingController(text: widget.item?.notes ?? '');
  late final _step = TextEditingController();
  late var _base = widget.base;
  String? _error;

  @override
  void initState() {
    super.initState();
    final step = widget.item?.incrementKg;
    if (step != null) {
      _step.text = AppStringsScope.read(context).weight(step);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    _step.dispose();
    super.dispose();
  }

  void _save() {
    final s = context.s;
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Enter a name.');
      return;
    }
    final stepText = _step.text.trim();
    final step = stepText.isEmpty ? null : s.parseWeightText(stepText);
    if (stepText.isNotEmpty && (step == null || step <= 0)) {
      setState(() => _error = 'Enter a weight increment.');
      return;
    }
    Navigator.pop(
      context,
      EquipmentDraft(
        name: name,
        base: _base,
        notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        incrementKg: step,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return AlertDialog(
      title: Text(
        s.text(widget.item == null ? 'New equipment' : 'Edit equipment'),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('equipment-name'),
              controller: _name,
              autofocus: widget.item == null,
              decoration: InputDecoration(
                labelText: s.text('Name'),
                hintText: s.text('Inside cable'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final equipment in Equipment.values)
                  ChoiceChip(
                    key: Key('equipment-base-${equipment.name}'),
                    label: Text(s.equipment(equipment)),
                    selected: _base == equipment,
                    onSelected: (_) => setState(() => _base = equipment),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('equipment-notes'),
              controller: _notes,
              decoration: InputDecoration(
                labelText: s.text('Notes'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('equipment-step'),
              controller: _step,
              decoration: InputDecoration(
                labelText: s.text('Weight increments'),
                suffixText: s.weightLabel,
                border: const OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                s.text(_error!),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.text('Cancel')),
        ),
        FilledButton(
          key: const Key('equipment-save'),
          onPressed: _save,
          child: Text(s.text('Save')),
        ),
      ],
    );
  }
}
