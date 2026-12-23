import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/bottom_sheet.dart';
import 'package:gym_app/widgets/skip_today.dart';

/// Free days a workout on [iso] can move to: the week before it up to two
/// weeks after today (or after it, when it is later).
final moveTargetsProvider =
    FutureProvider.family<List<DateTime>, ({int routineId, String iso})>((
      ref,
      key,
    ) async {
      ref.watch(dataRevisionProvider);
      final repository = await ref.watch(repositoryProvider.future);
      final day = parseIsoDate(key.iso);
      final today = dateOnly(ref.watch(clockProvider)());
      final start = addCalendarDays(day, -7);
      final last = addCalendarDays(day.isAfter(today) ? day : today, 14);
      final free = await repository.freeDays(
        key.routineId,
        start,
        days: calendarDaysBetween(start, last) + 1,
      );
      return [
        for (final free in free)
          if (free != day) free,
      ];
    });

/// Moves the unlogged workout of [day], past or not, to another free day.
/// Only those two dates change: the rest of the routine stays where it is.
class MoveDayButton extends ConsumerWidget {
  const MoveDayButton({super.key, required this.routineId, required this.day});

  final int routineId;
  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routine = ref.watch(routineDetailsProvider(routineId)).value;
    if (routine == null || routine.isDynamic) {
      return const SizedBox.shrink();
    }
    final s = context.s;
    return TextButton.icon(
      key: Key('move-day-${formatIsoDate(day)}'),
      onPressed: () => moveDay(context, ref, routineId: routineId, day: day),
      icon: const Icon(Icons.event_repeat_outlined, size: 18),
      label: Text(s.text('Move this day')),
    );
  }
}

/// Asks for the day to move the workout of [day] to, and moves it.
Future<void> moveDay(
  BuildContext context,
  WidgetRef ref, {
  required int routineId,
  required DateTime day,
}) async {
  final s = context.s;
  final messenger = ScaffoldMessenger.of(context);
  final choice = await showAppBottomSheet<_MoveChoice>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _MoveSheet(routineId: routineId, day: day),
  );
  if (choice == null || !context.mounted) {
    return;
  }
  final to = choice.to;
  await adjustDays(
    ref,
    messenger,
    message: to == null ? s.text('Day left as rest.') : s.movedTo(to),
    undoLabel: s.text('Undo'),
    action: (repository) => to == null
        ? repository.skipDay(routineId: routineId, day: day)
        : repository.moveWorkoutTo(routineId: routineId, from: day, to: to),
  );
}

/// A free day to move to, or null [to] to leave the day as rest.
class _MoveChoice {
  const _MoveChoice(this.to);

  final DateTime? to;
}

class _MoveSheet extends ConsumerWidget {
  const _MoveSheet({required this.routineId, required this.day});

  final int routineId;
  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final theme = Theme.of(context);
    final today = dateOnly(ref.watch(clockProvider)());
    final free =
        ref
            .watch(
              moveTargetsProvider((
                routineId: routineId,
                iso: formatIsoDate(day),
              )),
            )
            .value ??
        const <DateTime>[];
    final before = [
      for (final d in free)
        if (d.isBefore(today)) d,
    ];
    final after = [
      for (final d in free)
        if (!d.isBefore(today)) d,
    ];
    Widget chips(List<DateTime> days) => Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final target in days)
          ActionChip(
            key: Key('move-day-to-${formatIsoDate(target)}'),
            label: Text(target == today ? s.text('Today') : s.shortDay(target)),
            onPressed: () => Navigator.pop(context, _MoveChoice(target)),
          ),
      ],
    );
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.text('Move to another day'),
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              s.text(
                'Only this day and the one you pick change. The rest of the '
                'routine stays where it is.',
              ),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            if (free.isEmpty)
              Text(s.text('No free days nearby.'))
            else ...[
              if (after.isNotEmpty) ...[
                Text(s.text('From today'), style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                chips(after),
                const SizedBox(height: 16),
              ],
              if (before.isNotEmpty) ...[
                Text(s.text('Earlier'), style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                chips(before),
              ],
            ],
            const Divider(height: 32),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                key: const Key('move-day-rest'),
                onPressed: () =>
                    Navigator.pop(context, const _MoveChoice(null)),
                child: Text(s.text('Leave as rest')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
