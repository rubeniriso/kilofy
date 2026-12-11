import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';

/// Cards for lifts that will deload next time because of the session logged
/// on [day]. "OK" hides the card; "Keep" holds the stalled weight once.
class DeloadNotices extends ConsumerStatefulWidget {
  const DeloadNotices({super.key, required this.routineId, required this.day});

  final int routineId;
  final DateTime day;

  @override
  ConsumerState<DeloadNotices> createState() => _DeloadNoticesState();
}

class _DeloadNoticesState extends ConsumerState<DeloadNotices> {
  final _hidden = <String>{};

  @override
  Widget build(BuildContext context) {
    final notices =
        ref
            .watch(
              upcomingDeloadsProvider((
                routineId: widget.routineId,
                iso: formatIsoDate(widget.day),
              )),
            )
            .value ??
        const <DeloadNotice>[];
    final shown = [
      for (final notice in notices)
        if (!_hidden.contains(notice.exercise.storageKey)) notice,
    ];
    if (shown.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final notice in shown) _card(context, notice)],
    );
  }

  Widget _card(BuildContext context, DeloadNotice notice) {
    final s = context.s;
    final theme = Theme.of(context);
    final key = notice.exercise.storageKey;
    return Card(
      key: Key('deload-$key'),
      margin: const EdgeInsets.only(bottom: 12),
      color: theme.colorScheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.trending_down,
                  color: theme.colorScheme.onTertiaryContainer,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.deloadTitle(s.exerciseName(notice.exercise)),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.onTertiaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              s.deloadBody(notice.fromKg, notice.toKg),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onTertiaryContainer,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  key: Key('deload-keep-$key'),
                  onPressed: () async {
                    await ref.mutate(
                      (repository) => repository.keepDeloadWeight(
                        routineId: widget.routineId,
                        notice: notice,
                        afterDay: widget.day,
                      ),
                    );
                  },
                  child: Text(s.deloadKeep(notice.fromKg)),
                ),
                FilledButton.tonal(
                  key: Key('deload-ok-$key'),
                  onPressed: () => setState(() => _hidden.add(key)),
                  child: Text(s.text('OK')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
