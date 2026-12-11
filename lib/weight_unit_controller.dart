import 'package:flutter/foundation.dart';
import 'package:gym_app/domain/units.dart';

/// kg or lb. AppPreferences saves it to disk, same as the language.
class WeightUnitController extends ChangeNotifier {
  WeightUnit _unit = WeightUnit.kg;

  WeightUnit get unit => _unit;

  void setUnit(WeightUnit unit) {
    if (_unit == unit) {
      return;
    }
    _unit = unit;
    notifyListeners();
  }
}
