import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';

/// Picks how many days to push the plan.
class DayStepper extends StatelessWidget {
  const DayStepper({
    super.key,
    required this.days,
    required this.min,
    required this.onChanged,
    this.max = 30,
  });

  final int days;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.outlined(
          key: const Key('days-less'),
          tooltip: s.text('Fewer days'),
          onPressed: days > min ? () => onChanged(days - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        SizedBox(
          width: 96,
          child: Text(
            s.dayCount(days),
            key: const Key('days-value'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton.outlined(
          key: const Key('days-more'),
          tooltip: s.text('More days'),
          onPressed: days < max ? () => onChanged(days + 1) : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

/// Opens the choice to postpone or skip today's workout.
class CantTrainTodayButton extends ConsumerWidget {
  const CantTrainTodayButton({
    super.key,
    required this.routineId,
    required this.day,
  });

  final int routineId;
  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextButton.icon(
      key: const Key('cant-train-today'),
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (context) => _CantTrainSheet(routineId: routineId, day: day),
      ),
      icon: const Icon(Icons.event_repeat_outlined),
      label: Text(context.s.text("Can't train today")),
    );
  }
}

class _CantTrainSheet extends ConsumerStatefulWidget {
  const _CantTrainSheet({required this.routineId, required this.day});

  final int routineId;
  final DateTime day;

  @override
  ConsumerState<_CantTrainSheet> createState() => _CantTrainSheetState();
}

class _CantTrainSheetState extends ConsumerState<_CantTrainSheet> {
  var _days = 1;
  var _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    await action();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.text("Can't train today"),
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            Text(s.text('Postpone'), style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              s.text(
                "Today's workout and the rest of the plan move later. The "
                'days in between are rest.',
              ),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            DayStepper(
              days: _days,
              min: 1,
              onChanged: (days) => setState(() => _days = days),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('postpone-today'),
                onPressed: _busy
                    ? null
                    : () => _run(
                        () => ref.mutate(
                          (repository) => repository.postponeToday(
                            routineId: widget.routineId,
                            now: widget.day,
                            days: _days,
                          ),
                        ),
                      ),
                child: Text('${s.text('Postpone')} · ${s.dayCount(_days)}'),
              ),
            ),
            const Divider(height: 40),
            Text(s.text('Skip today'), style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              s.text(
                'The calendar stays as it is. Weights follow your last '
                'logged session.',
              ),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                key: const Key('skip-today'),
                onPressed: _busy
                    ? null
                    : () => _run(
                        () => ref.mutate(
                          (repository) => repository.skipToday(
                            routineId: widget.routineId,
                            now: widget.day,
                          ),
                        ),
                      ),
                child: Text(s.text('Skip today')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown instead of the session buttons once today is skipped.
class SkippedTodayBar extends ConsumerWidget {
  const SkippedTodayBar({
    super.key,
    required this.routineId,
    required this.day,
  });

  final int routineId;
  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    return Row(
      children: [
        const Icon(Icons.event_busy_outlined),
        const SizedBox(width: 12),
        Expanded(child: Text(s.text('You skipped today.'))),
        TextButton(
          key: const Key('undo-skip-today'),
          onPressed: () => ref.mutate(
            (repository) =>
                repository.undoSkipToday(routineId: routineId, now: day),
          ),
          child: Text(s.text('Undo')),
        ),
      ],
    );
  }
}
