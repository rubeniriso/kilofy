import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/domain/units.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/domain/plates.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/l10n/train_strings.dart';

Color plateColor(double kg) {
  if (kg >= 25) return const Color(0xFFC62828);
  if (kg >= 20) return const Color(0xFF2E5AAC);
  if (kg >= 15) return const Color(0xFFC77700);
  if (kg >= 10) return const Color(0xFF2E7D32);
  if (kg >= 5) return const Color(0xFF44474F);
  if (kg >= 2.5) return const Color(0xFF757780);
  return const Color(0xFFA9ABB4);
}

/// The plates per side for a barbell weight, drawn on the bar and as chips.
class PlateView extends StatelessWidget {
  const PlateView({super.key, required this.load, this.compact = false});

  final PlateLoad load;

  /// One line: a small bar and the plates in words, without a frame.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final plates = load.perSide;
    final label = plates.isEmpty
        ? s.text('Empty bar')
        : plates.map(s.weight).join(compact ? ' + ' : ' · ');
    if (compact) {
      return _compact(context, plates.isEmpty ? label : s.perSide(label));
    }
    return Container(
      key: const Key('plate-view'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s.text('Plates per side'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              Text(
                s.barWeight(load.barKg),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Semantics(
            label: '${s.text('Plates per side')}: $label',
            child: ExcludeSemantics(
              child: SizedBox(
                height: 64,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _bar(scheme, 48),
                    Container(
                      width: 10,
                      height: 18,
                      decoration: BoxDecoration(
                        color: scheme.outline,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    for (final plate in plates)
                      Container(
                        margin: const EdgeInsets.only(left: 2),
                        width: plate >= 10 ? 14 : 10,
                        height: 18 + 46 * (plate.clamp(1.25, 25) / 25),
                        decoration: BoxDecoration(
                          color: plateColor(plate),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    const SizedBox(width: 2),
                    _bar(scheme, 40),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              if (plates.isEmpty)
                Text(label)
              else
                for (final plate in plates)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: plateColor(plate).withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      context.s.weight(plate),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
            ],
          ),
          if (!load.exact) ...[
            const SizedBox(height: 8),
            Text(
              load.belowBar
                  ? s.text('Lighter than the bar.')
                  : s.closestLoad(load.totalKg),
              key: const Key('plate-warning'),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
            ),
          ],
        ],
      ),
    );
  }

  Widget _compact(BuildContext context, String label) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      key: const Key('plate-view'),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          ExcludeSemantics(
            child: SizedBox(
              height: 46,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _bar(scheme, 20),
                  for (final plate in load.perSide)
                    Container(
                      margin: const EdgeInsets.only(left: 2),
                      width: plate >= 10 ? 9 : 7,
                      height: 14 + 32 * (plate.clamp(1.25, 25) / 25),
                      decoration: BoxDecoration(
                        color: plateColor(plate),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  const SizedBox(width: 2),
                  _bar(scheme, 14),
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  s.barWeight(load.barKg),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (!load.exact)
                  Text(
                    load.belowBar
                        ? s.text('Lighter than the bar.')
                        : s.closestLoad(load.totalKg),
                    key: const Key('plate-warning'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.error,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bar(ColorScheme scheme, double width) => Container(
    width: width,
    height: 8,
    decoration: BoxDecoration(
      color: scheme.outlineVariant,
      borderRadius: BorderRadius.circular(3),
    ),
  );
}

/// [PlateView] for [targetKg] with the bar and plates of the user's gym.
class GymPlateView extends ConsumerWidget {
  const GymPlateView({super.key, required this.targetKg, this.compact = false});

  final bool compact;

  final double targetKg;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gym = ref.watch(gymSetupProvider).value ?? GymSetup.kilograms;
    return PlateView(
      compact: compact,
      load: loadBar(targetKg, barKg: gym.barKg, plates: gym.platesKg),
    );
  }
}
