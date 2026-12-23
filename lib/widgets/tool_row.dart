import 'package:flutter/material.dart';

/// The less used actions of a set or an exercise, side by side with the
/// same width.
class ToolRow extends StatelessWidget {
  const ToolRow({super.key, required this.tools});

  final List<Widget> tools;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final (index, tool) in tools.indexed) ...[
          if (index > 0) const SizedBox(width: 8),
          Expanded(child: tool),
        ],
      ],
    );
  }
}

/// A small tile with an icon over its name, for the less used actions of a
/// set.
class ToolTile extends StatelessWidget {
  const ToolTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
    this.semanticLabel,
  });

  final Widget icon;
  final String label;
  final String? semanticLabel;
  final Color? color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = this.color ?? theme.colorScheme.onSurface;
    return Material(
      color: theme.colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          child: Column(
            children: [
              IconTheme.merge(
                data: IconThemeData(color: color),
                child: icon,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                semanticsLabel: semanticLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
