import 'package:flutter/foundation.dart';

/// The update the user put off, so Home doesn't insist until the next one.
/// AppPreferences saves it to disk.
class UpdateSettings extends ChangeNotifier {
  int? _dismissed;

  /// Version code of the update answered with "Not now".
  int? get dismissed => _dismissed;

  void dismiss(int version) {
    if (_dismissed == version) {
      return;
    }
    _dismissed = version;
    notifyListeners();
  }

  Map<String, dynamic> toJson() => {'dismissed': _dismissed};

  void apply(Map<String, dynamic> data) {
    if (data['dismissed'] case final int version) {
      _dismissed = version;
    }
  }
}
