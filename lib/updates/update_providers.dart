import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/integrations/integrations_providers.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/updates/update_gateway.dart';
import 'package:gym_app/updates/update_settings.dart';

/// Google Play on Android, nothing elsewhere. Tests pass a fake.
final updateGatewayProvider = Provider<UpdateGateway>(
  (ref) => onPhone ? const PlayUpdates() : const NoUpdates(),
);

/// The update the user put off. The app overrides it with the saved one.
final updateSettingsProvider = Provider<UpdateSettings>((ref) {
  final settings = UpdateSettings();
  ref.onDispose(settings.dispose);
  return settings;
});

/// Version code of the update waiting in the store, or null.
final availableUpdateProvider = NotifierProvider<AvailableUpdate, int?>(
  AvailableUpdate.new,
);

/// Looks for an update when the app opens and when it comes back to the
/// front, at most once every [_pause].
class AvailableUpdate extends Notifier<int?> {
  static const _pause = Duration(hours: 6);

  DateTime? _checkedAt;

  @override
  int? build() {
    final lifecycle = AppLifecycleListener(onResume: _check);
    ref.onDispose(lifecycle.dispose);
    unawaited(Future.microtask(_check));
    return null;
  }

  Future<void> _check() async {
    final now = ref.read(clockProvider)();
    final last = _checkedAt;
    if (last != null && now.difference(last) < _pause) {
      return;
    }
    _checkedAt = now;
    final version = await ref.read(updateGatewayProvider).availableVersion();
    if (ref.mounted) {
      state = version;
    }
  }
}
