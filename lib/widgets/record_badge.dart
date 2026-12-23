import 'package:flutter/material.dart';
import 'package:gym_app/l10n/app_strings.dart';

/// Amber of the record badges and the records card.
abstract final class RecordPalette {
  static Color background(Brightness brightness) =>
      brightness == Brightness.dark
      ? const Color(0xFF5A3B00)
      : const Color(0xFFFFE0B2);

  static Color foreground(Brightness brightness) =>
      brightness == Brightness.dark
      ? const Color(0xFFFFDDB0)
      : const Color(0xFF4A2800);

  /// The trophy on a plain surface.
  static Color icon(Brightness brightness) => brightness == Brightness.dark
      ? const Color(0xFFFFB866)
      : const Color(0xFF8A4B00);
}

/// Small "Record" tag for a set that beat a personal record.
class RecordBadge extends StatelessWidget {
  const RecordBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Container(
      key: const Key('record-badge'),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: RecordPalette.background(brightness),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.emoji_events_outlined,
            size: 14,
            color: RecordPalette.foreground(brightness),
          ),
          const SizedBox(width: 4),
          Text(
            context.s.text('Record'),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: RecordPalette.foreground(brightness),
            ),
          ),
        ],
      ),
    );
  }
}
