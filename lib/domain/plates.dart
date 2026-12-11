/// Plates per side of a barbell.
library;

const defaultBarKg = 20.0;
const defaultPlatesKg = [25.0, 20.0, 15.0, 10.0, 5.0, 2.5, 1.25];

/// What goes on each side of the bar for a weight.
class PlateLoad {
  const PlateLoad({
    required this.targetKg,
    required this.barKg,
    required this.perSide,
  });

  final double targetKg;
  final double barKg;

  /// Plates on one side, heaviest first.
  final List<double> perSide;

  /// What the bar weighs with these plates.
  double get totalKg => barKg + 2 * perSide.fold(0.0, (sum, p) => sum + p);

  /// The plates can't make [targetKg] exactly.
  bool get exact => (totalKg - targetKg).abs() < 1e-6;

  /// The target is lighter than the empty bar.
  bool get belowBar => targetKg < barKg - 1e-6;
}

/// Loads the bar for [targetKg] with [plates] (kg each). [counts] limits how
/// many pairs of each plate there are; a plate missing from it has no
/// limit. When the weight can't be made exactly, returns the closest load,
/// preferring the lighter one on a tie.
PlateLoad loadBar(
  double targetKg, {
  double barKg = defaultBarKg,
  List<double> plates = defaultPlatesKg,
  Map<double, int> counts = const {},
}) {
  if (targetKg <= barKg) {
    return PlateLoad(targetKg: targetKg, barKg: barKg, perSide: const []);
  }
  // Work in hundredths of a kilogram per side.
  int cents(double kg) => (kg * 100).round();
  final sorted = [...plates.where((p) => p > 0)]
    ..sort((a, b) => b.compareTo(a));
  final target = cents((targetKg - barKg) / 2);

  // Heaviest plates first, the way people load a bar.
  final greedy = <double>[];
  var left = target;
  for (final plate in sorted) {
    var pairs = counts[plate] ?? 1 << 20;
    while (pairs > 0 && cents(plate) <= left) {
      greedy.add(plate);
      left -= cents(plate);
      pairs--;
    }
  }
  if (left == 0) {
    return PlateLoad(targetKg: targetKg, barKg: barKg, perSide: greedy);
  }

  // Otherwise a small knapsack finds the closest load.
  final options = <int>[];
  final weights = <double>[];
  for (final plate in sorted) {
    final pairs = counts[plate] ?? (target ~/ cents(plate)) + 1;
    for (var i = 0; i < pairs; i++) {
      options.add(cents(plate));
      weights.add(plate);
    }
  }
  // reach[s] = the plate list (as indexes) that makes s, fewest plates.
  final limit = target + (sorted.isEmpty ? 0 : cents(sorted.last));
  final reach = <int, List<int>>{0: const []};
  for (var i = 0; i < options.length; i++) {
    final next = <int, List<int>>{};
    for (final entry in reach.entries) {
      final sum = entry.key + options[i];
      if (sum > limit) {
        continue;
      }
      final candidate = [...entry.value, i];
      final known = reach[sum] ?? next[sum];
      if (known == null || candidate.length < known.length) {
        next[sum] = candidate;
      }
    }
    reach.addAll(next);
  }
  var best = 0;
  for (final sum in reach.keys) {
    final gap = (sum - target).abs();
    final bestGap = (best - target).abs();
    if (gap < bestGap || (gap == bestGap && sum < best)) {
      best = sum;
    }
  }
  final perSide = [for (final i in reach[best]!) weights[i]]
    ..sort((a, b) => b.compareTo(a));
  return PlateLoad(targetKg: targetKg, barKg: barKg, perSide: perSide);
}
