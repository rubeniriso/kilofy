import 'package:flutter/foundation.dart';

/// In-memory choice for the rest alerts. It lasts for the process only, same
/// as theme and language.
class RestAlertSettings extends ChangeNotifier {
  var _sound = true;
  var _vibration = true;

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
