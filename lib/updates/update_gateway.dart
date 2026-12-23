import 'package:flutter/foundation.dart';
import 'package:in_app_update/in_app_update.dart';

/// New versions of the app in its store. Tests and desktop use [NoUpdates].
abstract class UpdateGateway {
  /// Version code of the update waiting in the store. Null when the app is
  /// up to date or the store can't tell.
  Future<int?> availableVersion();

  /// Downloads and installs the update; the app then restarts. False when it
  /// failed, true when it went on or the user backed out.
  Future<bool> update();
}

class NoUpdates implements UpdateGateway {
  const NoUpdates();

  @override
  Future<int?> availableVersion() async => null;

  @override
  Future<bool> update() async => false;
}

/// Asks the Play Store app, so Kilofy itself needs no Internet permission.
/// A copy installed by hand gets an error from Play, taken as no update.
class PlayUpdates implements UpdateGateway {
  const PlayUpdates();

  @override
  Future<int?> availableVersion() async {
    try {
      final info = await InAppUpdate.checkForUpdate();
      final waiting = switch (info.updateAvailability) {
        UpdateAvailability.updateAvailable ||
        // Left half way the last time the app was open.
        UpdateAvailability.developerTriggeredUpdateInProgress => true,
        _ => false,
      };
      return waiting && info.immediateUpdateAllowed
          ? info.availableVersionCode
          : null;
    } on Object catch (error) {
      debugPrint('Update check failed: $error');
      return null;
    }
  }

  @override
  Future<bool> update() async {
    // Play accepts each answer to a check only once.
    if (await availableVersion() == null) {
      return false;
    }
    try {
      final result = await InAppUpdate.performImmediateUpdate();
      return result != AppUpdateResult.inAppUpdateFailed;
    } on Object catch (error) {
      debugPrint('Update failed: $error');
      return false;
    }
  }
}
