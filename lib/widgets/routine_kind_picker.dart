import 'package:flutter/material.dart';
import 'package:gym_app/domain/routine_kind.dart';
import 'package:gym_app/l10n/app_strings.dart';

/// The icon that stands for a routine type.
IconData routineKindIcon(RoutineKind kind) {
  return switch (kind) {
    RoutineKind.staticWeek => Icons.calendar_view_week_rounded,
    RoutineKind.dynamicDay => Icons.shuffle_rounded,
    RoutineKind.customPattern => Icons.repeat_rounded,
  };
}

/// One line on how a routine type works, in English source text.
String routineKindDescription(RoutineKind kind) {
  return switch (kind) {
    RoutineKind.staticWeek => 'Each workout has a fixed day of the week.',
    RoutineKind.dynamicDay => 'You choose the workout each day you train.',
    RoutineKind.customPattern => 'Numbered days repeat on the calendar.',
  };
}

/// Selectable cards, one per routine type, with an icon and a description.
class RoutineKindPicker extends StatelessWidget {
  const RoutineKindPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final RoutineKind selected;
  final ValueChanged<RoutineKind> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final kind in RoutineKind.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _KindCard(
              key: Key('routine-type-${kind.name}'),
              kind: kind,
              selected: kind == selected,
              onTap: () => onChanged(kind),
            ),
          ),
      ],
    );
  }
}

class _KindCard extends StatelessWidget {
  const _KindCard({
    super.key,
    required this.kind,
    required this.selected,
    required this.onTap,
  });

  final RoutineKind kind;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(14);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected
            ? scheme.primaryContainer
            : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: selected
                        ? scheme.primary
                        : scheme.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    routineKindIcon(kind),
                    size: 22,
                    color: selected
                        ? scheme.onPrimary
                        : scheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.routineKind(kind),
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: selected ? scheme.onPrimaryContainer : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s.text(routineKindDescription(kind)),
                        style: textTheme.bodySmall?.copyWith(
                          color: selected
                              ? scheme.onPrimaryContainer
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                  size: 20,
                  color: selected ? scheme.primary : scheme.outline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
