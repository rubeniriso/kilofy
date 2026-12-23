import 'package:flutter/material.dart';
import 'package:gym_app/theme.dart';

/// A filter in one chip: it says what is picked and opens the options.
/// Marked while it is not on the first option, which stands for "all".
class FilterMenu<T> extends StatelessWidget {
  const FilterMenu({
    super.key,
    required this.name,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  /// Start of the key of each option: "name-value".
  final String name;
  final List<(T value, String label)> options;
  final T value;
  final ValueChanged<T> onChanged;

  static String _id(Object? value) => switch (value) {
    null => 'all',
    final Enum value => value.name,
    _ => '$value',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final picked = options.firstWhere(
      (option) => option.$1 == value,
      orElse: () => options.first,
    );
    final active = picked != options.first;
    final color = active ? scheme.onSecondaryContainer : scheme.onSurface;
    // The index stands for the option, since a null value closes the menu
    // without picking.
    return PopupMenuButton<int>(
      onSelected: (index) => onChanged(options[index].$1),
      position: PopupMenuPosition.under,
      itemBuilder: (context) => [
        for (final (index, option) in options.indexed)
          PopupMenuItem(
            key: Key('$name-${_id(option.$1)}'),
            value: index,
            child: Row(
              children: [
                SizedBox(
                  width: 32,
                  child: option == picked
                      ? Icon(Icons.check, size: 20, color: scheme.primary)
                      : null,
                ),
                Flexible(child: Text(option.$2)),
              ],
            ),
          ),
      ],
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
        decoration: BoxDecoration(
          color: active ? scheme.secondaryContainer : null,
          border: Border.all(
            color: active ? scheme.secondaryContainer : scheme.outlineVariant,
          ),
          borderRadius: BorderRadius.circular(AppRadius.tile),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                picked.$2,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(color: color),
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.expand_more, size: 20, color: color),
          ],
        ),
      ),
    );
  }
}
