import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/bottom_sheet.dart';

/// The calendar shifts of a routine, oldest first.
final routineOffsetsProvider = FutureProvider.family<List<RoutineOffset>, int>((
  ref,
  routineId,
) async {
  ref.watch(dataRevisionProvider);
  final repository = await ref.watch(repositoryProvider.future);
  return repository.routineOffsets(routineId);
});

/// Net days the plan is moved on [day] by [offsets] that started by then.
int offsetOn(List<RoutineOffset> offsets, DateTime day) {
  var total = 0;
  for (final offset in offsets) {
    if (!offset.from.isAfter(dateOnly(day))) {
      total += offset.days;
    }
  }
  return total;
}

/// Opens the routine's calendar offset: add one from any day, or take back
/// any shift there is.
class RoutineOffsetButton extends ConsumerWidget {
  const RoutineOffsetButton({super.key, required this.routineId});

  final int routineId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final offsets =
        ref.watch(routineOffsetsProvider(routineId)).value ??
        const <RoutineOffset>[];
    final today = dateOnly(ref.watch(clockProvider)());
    final net = offsetOn(offsets, today);
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        key: const Key('routine-offset'),
        onPressed: () => showAppBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          builder: (context) => _OffsetSheet(routineId: routineId),
        ),
        icon: const Icon(Icons.swap_horiz, size: 18),
        label: Text(
          net == 0
              ? s.text('Calendar offset')
              : '${s.text('Calendar offset')}: ${s.signedDays(net)}',
        ),
      ),
    );
  }
}

class _OffsetSheet extends ConsumerStatefulWidget {
  const _OffsetSheet({required this.routineId});

  final int routineId;

  @override
  ConsumerState<_OffsetSheet> createState() => _OffsetSheetState();
}

class _OffsetSheetState extends ConsumerState<_OffsetSheet> {
  DateTime? _from;
  var _days = 1;
  var _busy = false;

  Future<void> _pickFrom(DateTime today) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _from ?? today,
      firstDate: addCalendarDays(today, -365),
      lastDate: addCalendarDays(today, 365),
    );
    if (picked != null && mounted) {
      setState(() => _from = dateOnly(picked));
    }
  }

  Future<void> _run(
    Future<void> Function(GymRepository repository) action,
  ) async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.mutate(action);
    } on ArgumentError catch (error) {
      messenger.showSnackBar(SnackBar(content: Text('${error.message}')));
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final today = dateOnly(ref.watch(clockProvider)());
    final from = _from ?? today;
    final offsets =
        ref.watch(routineOffsetsProvider(widget.routineId)).value ??
        const <RoutineOffset>[];
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.text('Calendar offset'), style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              s.text(
                'Moves the whole plan from a day on. Later puts rest days '
                'first; earlier brings the next workouts forward. Days you '
                'moved by hand go along; logged days stay on their dates.',
              ),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            if (offsets.isEmpty)
              Text(
                s.text('The plan has no offset.'),
                key: const Key('offset-none'),
              )
            else
              for (final offset in offsets)
                ListTile(
                  key: Key('offset-${offset.id}'),
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(
                    '${s.signedDays(offset.days)} · ${s.offsetFrom(offset.from)}',
                  ),
                  subtitle: Text(switch (offset.kind) {
                    RoutineOffsetKind.offset => s.text('Added by hand'),
                    RoutineOffsetKind.postpone => s.text('Postponed'),
                    RoutineOffsetKind.pull => s.text('Brought forward'),
                  }),
                  trailing: IconButton(
                    key: Key('offset-remove-${offset.id}'),
                    tooltip: s.text('Remove'),
                    icon: const Icon(Icons.close),
                    onPressed: _busy
                        ? null
                        : () => _run(
                            (repository) => repository.removeRoutineOffset(
                              offset.id,
                              now: today,
                            ),
                          ),
                  ),
                ),
            const Divider(height: 32),
            Text(s.text('Add offset'), style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const Key('offset-from'),
              onPressed: () => _pickFrom(today),
              icon: const Icon(Icons.event_outlined, size: 18),
              label: Text(
                from == today ? s.offsetFrom(today) : s.offsetFrom(from),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton.outlined(
                  key: const Key('offset-less'),
                  tooltip: s.text('Earlier'),
                  onPressed: _days > -30
                      ? () =>
                            setState(() => _days = _days == 1 ? -1 : _days - 1)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                SizedBox(
                  width: 120,
                  child: Text(
                    s.signedDays(_days),
                    key: const Key('offset-value'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton.outlined(
                  key: const Key('offset-more'),
                  tooltip: s.text('Later'),
                  onPressed: _days < 30
                      ? () =>
                            setState(() => _days = _days == -1 ? 1 : _days + 1)
                      : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              _days > 0
                  ? s.text('The plan comes later: those days become rest.')
                  : s.text(
                      'The plan comes earlier: those plan days are dropped.',
                    ),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('offset-add'),
                onPressed: _busy
                    ? null
                    : () => _run(
                        (repository) => repository.addRoutineOffset(
                          routineId: widget.routineId,
                          from: from,
                          days: _days,
                        ),
                      ),
                child: Text(s.text('Apply offset')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
