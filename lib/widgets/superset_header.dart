import 'package:flutter/material.dart';
import 'package:gym_app/autopilot/autopilot_controller.dart';
import 'package:gym_app/l10n/app_strings.dart';

/// "Superset A · round 2 of 3", a bar of rounds, and what comes now and
/// next in the group.
class SupersetHeader extends StatelessWidget {
  const SupersetHeader({super.key, required this.step, this.next});

  final AutopilotStep step;

  /// The set after this one, when it is in the same group.
  final AutopilotStep? next;

  @override
  Widget build(BuildContext context) {
    final group = step.group!;
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final following = next?.group?.letter == group.letter ? next : null;
    return Column(
      key: const Key('superset-header'),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            s.supersetRound(group.letter, group.round, group.rounds),
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var round = 1; round <= group.rounds; round++)
              Container(
                width: 32,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  color: round < group.round
                      ? scheme.primary
                      : round == group.round
                      ? scheme.primary.withValues(alpha: 0.45)
                      : scheme.surfaceContainerHighest,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _Chip(
                title: '${step.groupTag} · ${s.text('now')}',
                name: s.exerciseName(step.exercise),
                filled: true,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: following == null
                  ? _Chip(title: s.text('Then'), name: s.text('Rest'))
                  : _Chip(
                      title: '${following.groupTag} · ${s.text('next')}',
                      name: s.exerciseName(following.exercise),
                    ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.title, required this.name, this.filled = false});

  final String title;
  final String name;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = filled ? scheme.onPrimary : scheme.onSurface;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: filled ? scheme.primary : null,
        border: filled ? null : Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.labelSmall?.copyWith(
              color: foreground.withValues(alpha: 0.85),
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(color: foreground),
          ),
        ],
      ),
    );
  }
}
