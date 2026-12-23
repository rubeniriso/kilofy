import 'package:flutter/material.dart';

/// Heading of a group of rows.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

/// Rows in one card, with a line between them.
class ListCard extends StatelessWidget {
  const ListCard({super.key, required this.children, this.indent = 16});

  final List<Widget> children;

  /// Where the lines start.
  final double indent;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0) Divider(height: 1, indent: indent),
            child,
          ],
        ],
      ),
    );
  }
}

/// A row that opens something: what it is, its current value and a chevron.
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.value,
    this.detail = false,
    this.trailing,
    required this.onTap,
  });

  final String title;
  final String? subtitle;
  final Widget? icon;

  /// The setting as it is now.
  final String? value;

  /// The value only describes the row, and can't be changed from it.
  final bool detail;

  /// In place of the chevron.
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
          child: Row(
            children: [
              if (icon != null) ...[
                IconTheme.merge(
                  data: IconThemeData(color: scheme.onSurfaceVariant),
                  child: icon!,
                ),
                const SizedBox(width: 16),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              if (value != null) ...[
                const SizedBox(width: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 170),
                  child: Text(
                    value!,
                    textAlign: TextAlign.end,
                    style: detail
                        ? theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          )
                        : theme.textTheme.titleSmall?.copyWith(
                            color: scheme.primary,
                          ),
                  ),
                ),
              ],
              const SizedBox(width: 4),
              trailing ??
                  Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
