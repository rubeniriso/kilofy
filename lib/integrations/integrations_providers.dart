import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/integrations/health_gateway.dart';
import 'package:gym_app/integrations/health_settings.dart';
import 'package:gym_app/integrations/health_sync.dart';
import 'package:gym_app/integrations/home_widget_gateway.dart';
import 'package:gym_app/providers.dart';

/// Whether the plugins that only exist on Android can be used.
bool get onPhone =>
    Platform.isAndroid && !Platform.environment.containsKey('FLUTTER_TEST');

final healthSettingsProvider = Provider<HealthSettings>((ref) {
  final settings = HealthSettings();
  ref.onDispose(settings.dispose);
  return settings;
});

/// Health Connect on Android, nothing elsewhere. Tests pass a fake.
final healthGatewayProvider = Provider<HealthGateway>(
  (ref) => onPhone ? HealthConnectGateway() : const NoHealthGateway(),
);

final homeWidgetProvider = Provider<HomeWidgetGateway>(
  (ref) => onPhone ? const AndroidHomeWidget() : const NoHomeWidget(),
);

final healthSyncProvider = FutureProvider<HealthSync>((ref) async {
  final repository = await ref.watch(repositoryProvider.future);
  return HealthSync(
    repository: repository,
    settings: ref.watch(healthSettingsProvider),
    gateway: ref.watch(healthGatewayProvider),
    clock: ref.watch(clockProvider),
  );
});
