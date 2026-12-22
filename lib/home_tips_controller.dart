import 'package:flutter/foundation.dart';

/// Whether Home still owes the user its three first tips. AppPreferences
/// saves it to disk, so they show once.
class HomeTipsController extends ChangeNotifier {
  var _armed = false;
  var _seen = false;

  /// True from the first time Home had no routines until the tips are read.
  bool get pending => _armed && !_seen;

  /// Home is empty: explain it once there is a routine. Does nothing for
  /// people who already read the tips.
  void arm() {
    if (_armed || _seen) {
      return;
    }
    _armed = true;
    notifyListeners();
  }

  void finish() {
    if (_seen) {
      return;
    }
    _seen = true;
    notifyListeners();
  }

  Map<String, dynamic> toJson() => {'armed': _armed, 'seen': _seen};

  void apply(Map<String, dynamic> data) {
    _armed = data['armed'] == true;
    _seen = data['seen'] == true;
  }
}
