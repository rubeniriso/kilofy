import 'package:flutter/foundation.dart';

/// Choices for the rest alerts. AppPreferences saves them to disk, same
/// as theme and language.
class RestAlertSettings extends ChangeNotifier {
  var _sound = true;
  var _vibration = true;
  final _warnings = <int>{5};

  /// Seconds before the end of a rest that each get a short heads-up.
  Set<int> get warnings => Set.unmodifiable(_warnings);

  void setWarning(int seconds, bool on) {
    final changed = on ? _warnings.add(seconds) : _warnings.remove(seconds);
    if (changed) {
      notifyListeners();
    }
  }

  var _prepSeconds = 3;

  /// Get-ready seconds before an automatic timed set. 0 starts it at once.
  int get prepSeconds => _prepSeconds;

  void setPrepSeconds(int seconds) {
    final clean = seconds.clamp(0, 30);
    if (_prepSeconds == clean) {
      return;
    }
    _prepSeconds = clean;
    notifyListeners();
  }

  bool get sound => _sound;
  bool get vibration => _vibration;

  void setSound(bool value) {
    if (_sound == value) {
      return;
    }
    _sound = value;
    notifyListeners();
  }

  void setVibration(bool value) {
    if (_vibration == value) {
      return;
    }
    _vibration = value;
    notifyListeners();
  }
}
