/// Weights are always stored in kilograms. The unit only changes what the
/// user reads and types.
enum WeightUnit {
  kg('kg'),
  lb('lb');

  const WeightUnit(this.label);

  final String label;

  static WeightUnit fromStorage(String? value) =>
      value == 'lb' ? WeightUnit.lb : WeightUnit.kg;
}

const kgPerLb = 0.45359237;

/// Kilograms written in [unit].
double kgToUnit(double kg, WeightUnit unit) =>
    unit == WeightUnit.lb ? kg / kgPerLb : kg;

/// A value written in [unit], in kilograms.
double unitToKg(double value, WeightUnit unit) =>
    unit == WeightUnit.lb ? value * kgPerLb : value;

/// The figure the user reads for [kg] in [unit], without the unit.
///
/// Kilograms keep two decimals (1.25 plates). Pounds keep one, which hides
/// the hundredths of a kilogram that storing in kg leaves behind, so 160 lb
/// saved and read again is still 160.
String formatWeight(double kg, WeightUnit unit) {
  final value = kgToUnit(kg, unit);
  final decimals = unit == WeightUnit.lb ? 1 : 2;
  final factor = unit == WeightUnit.lb ? 10 : 100;
  final rounded = (value * factor).round() / factor;
  if (rounded == rounded.roundToDouble()) {
    return rounded.toStringAsFixed(0);
  }
  var text = rounded.toStringAsFixed(decimals);
  while (text.endsWith('0')) {
    text = text.substring(0, text.length - 1);
  }
  return text;
}

/// Reads a weight typed in [unit] and returns kilograms. Accepts a comma
/// as the decimal mark. Null for anything that is not a weight.
///
/// Pounds are kept with four decimals of a kilogram so a typed value reads
/// back the same.
double? parseWeight(String text, WeightUnit unit) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  if (value == null || value < 0 || value.isNaN || value.isInfinite) {
    return null;
  }
  final kg = unitToKg(value, unit);
  return unit == WeightUnit.lb
      ? (kg * 10000).round() / 10000
      : (kg * 100).round() / 100;
}

/// Bar and plates of the user's gym, in kilograms.
class GymSetup {
  const GymSetup({required this.barKg, required this.platesKg});

  final double barKg;

  /// Plate weights, heaviest first. Each one is assumed to come in pairs.
  final List<double> platesKg;

  static const kilograms = GymSetup(
    barKg: 20,
    platesKg: [25, 20, 15, 10, 5, 2.5, 1.25],
  );

  /// 45 lb bar and 45, 35, 25, 10, 5 and 2.5 lb plates.
  static final pounds = GymSetup(
    barKg: unitToKg(45, WeightUnit.lb),
    platesKg: [
      for (final lb in const <double>[45, 35, 25, 10, 5, 2.5])
        unitToKg(lb, WeightUnit.lb),
    ],
  );

  static GymSetup defaultsFor(WeightUnit unit) =>
      unit == WeightUnit.lb ? pounds : kilograms;

  bool sameAs(GymSetup other) {
    if ((barKg - other.barKg).abs() > 0.001 ||
        platesKg.length != other.platesKg.length) {
      return false;
    }
    for (var i = 0; i < platesKg.length; i++) {
      if ((platesKg[i] - other.platesKg[i]).abs() > 0.001) {
        return false;
      }
    }
    return true;
  }
}

/// Default weight increment for a new exercise: 2.5 kg or 5 lb.
double defaultIncrementKg(WeightUnit unit) =>
    unit == WeightUnit.lb ? unitToKg(5, WeightUnit.lb) : 2.5;

/// "25,20,2.5" → [25, 20, 2.5], heaviest first. Bad entries are dropped.
List<double> parsePlates(String text) {
  final plates = <double>[
    for (final part in text.split(','))
      if (double.tryParse(part.trim()) case final value? when value > 0) value,
  ]..sort((a, b) => b.compareTo(a));
  return plates;
}

String encodePlates(List<double> platesKg) =>
    platesKg.map((plate) => '${(plate * 10000).round() / 10000}').join(',');
