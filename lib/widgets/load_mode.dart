import 'package:flutter/material.dart';
import 'package:gym_app/l10n/app_strings.dart';

/// How a bodyweight lift is loaded. The stored weight carries the sign:
/// ballast is positive, assistance negative, bodyweight only is zero.
enum LoadMode {
  assisted(-1),
  bodyOnly(0),
  weighted(1);

  const LoadMode(this.sign);

  final int sign;

  static LoadMode of(double weightKg) => weightKg > 0
      ? LoadMode.weighted
      : weightKg < 0
      ? LoadMode.assisted
      : LoadMode.bodyOnly;
}

/// "Solo cuerpo | Lastre | Asistencia".
class LoadModeSelector extends StatelessWidget {
  const LoadModeSelector({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  final LoadMode mode;
  final ValueChanged<LoadMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return SegmentedButton<LoadMode>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: LoadMode.bodyOnly,
          label: Text(s.text('Bodyweight only'), key: const Key('load-body')),
        ),
        ButtonSegment(
          value: LoadMode.weighted,
          label: Text(s.text('Weighted'), key: const Key('load-weighted')),
        ),
        ButtonSegment(
          value: LoadMode.assisted,
          label: Text(s.text('Assisted'), key: const Key('load-assisted')),
        ),
      ],
      selected: {mode},
      onSelectionChanged: (selection) => onChanged(selection.first),
    );
  }
}
