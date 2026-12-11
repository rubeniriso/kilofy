import 'package:flutter/foundation.dart';

/// Health Connect choices. Saved in preferences.json under `health`.
class HealthSettings extends ChangeNotifier {
  bool _sendWorkouts = false;
  bool _readWeight = false;
  DateTime? _sentUpTo;
  DateTime? _weightReadAt;

  /// Write each finished workout to Health Connect.
  bool get sendWorkouts => _sendWorkouts;

  /// Import body weights from Health Connect.
  bool get readWeight => _readWeight;

  /// Workouts finished up to here were sent. Set to the moment sending was
  /// turned on, so old history is not sent.
  DateTime? get sentUpTo => _sentUpTo;

  /// Last time body weights were read.
  DateTime? get weightReadAt => _weightReadAt;

  void setSendWorkouts(bool value, {required DateTime now}) {
    if (_sendWorkouts == value) {
      return;
    }
    _sendWorkouts = value;
    if (value) {
      _sentUpTo = now;
    }
    notifyListeners();
  }

  void setReadWeight(bool value) {
    if (_readWeight == value) {
      return;
    }
    _readWeight = value;
    notifyListeners();
  }

  void markSent(DateTime upTo) {
    _sentUpTo = upTo;
    notifyListeners();
  }

  void markWeightRead(DateTime at) {
    _weightReadAt = at;
    notifyListeners();
  }

  Map<String, dynamic> toJson() => {
    'sendWorkouts': _sendWorkouts,
    'readWeight': _readWeight,
    'sentUpTo': _sentUpTo?.toIso8601String(),
    'weightReadAt': _weightReadAt?.toIso8601String(),
  };

  void apply(Map<String, dynamic> data) {
    _sendWorkouts = data['sendWorkouts'] == true;
    _readWeight = data['readWeight'] == true;
    _sentUpTo = DateTime.tryParse('${data['sentUpTo']}');
    _weightReadAt = DateTime.tryParse('${data['weightReadAt']}');
    notifyListeners();
  }
}
