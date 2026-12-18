import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/integrations/health_gateway.dart';
import 'package:gym_app/integrations/integrations_providers.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';

/// Settings › Health Connect, and how to add the home screen widgets.
class HealthScreen extends ConsumerStatefulWidget {
  const HealthScreen({super.key});

  @override
  ConsumerState<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends ConsumerState<HealthScreen> {
  HealthAvailability? _availability;
  String? _message;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(_check());
  }

  Future<void> _check() async {
    final availability = await ref.read(healthGatewayProvider).availability();
    if (!mounted) {
      return;
    }
    setState(() => _availability = availability);
  }

  Future<void> _sync() async {
    final sync = await ref.read(healthSyncProvider.future);
    final result = await sync.run();
    if (result.weights > 0) {
      ref.read(dataRevisionProvider.notifier).bump();
    }
  }

  Future<void> _setSend(bool value) async {
    final settings = ref.read(healthSettingsProvider);
    final now = ref.read(clockProvider)();
    if (!value) {
      settings.setSendWorkouts(false, now: now);
      return;
    }
    setState(() => _busy = true);
    final granted = await ref.read(healthGatewayProvider).allowWorkouts();
    if (!mounted) {
      return;
    }
    setState(() {
      _busy = false;
      _message = granted ? null : 'Kilofy has no permission to write workouts. Allow it in Health Connect.';
    });
    if (granted) {
      settings.setSendWorkouts(true, now: now);
    }
  }

  Future<void> _setRead(bool value) async {
    final settings = ref.read(healthSettingsProvider);
    if (!value) {
      settings.setReadWeight(false);
      return;
    }
    setState(() => _busy = true);
    final granted = await ref.read(healthGatewayProvider).allowWeight();
    if (!mounted) {
      return;
    }
    setState(() {
      _busy = false;
      _message = granted ? null : 'Kilofy has no permission to read weight. Allow it in Health Connect.';
    });
    if (granted) {
      settings.setReadWeight(true);
      await _sync();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final settings = ref.watch(healthSettingsProvider);
    final availability = _availability;
    final usable = availability == HealthAvailability.available && !_busy;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                s.text('Health Connect'),
                style: theme.textTheme.headlineSmall,
              ),
            ),
            if (availability == null)
              const Padding(
                padding: EdgeInsets.all(16),
                child: LinearProgressIndicator(),
              )
            else if (availability != HealthAvailability.available)
              _Notice(
                key: const Key('health-unavailable'),
                text: s.text(
                  availability == HealthAvailability.needsInstall
                      ? 'Health Connect is not installed or needs an update.'
                      : 'Health Connect is not available on this device.',
                ),
                action: availability == HealthAvailability.needsInstall
                    ? TextButton(
                        onPressed: () async {
                          await ref.read(healthGatewayProvider).install();
                          await _check();
                        },
                        child: Text(s.text('Install Health Connect')),
                      )
                    : null,
              ),
            SwitchListTile(
              key: const Key('health-send-workouts'),
              title: Text(s.text('Send workouts')),
              subtitle: Text(s.text('Duration and type of each session')),
              value: settings.sendWorkouts,
              onChanged: usable || settings.sendWorkouts ? _setSend : null,
            ),
            SwitchListTile(
              key: const Key('health-read-weight'),
              title: Text(s.text('Read body weight')),
              subtitle: Text(s.text('From your scale or another app')),
              value: settings.readWeight,
              onChanged: usable || settings.readWeight ? _setRead : null,
            ),
            if (_message != null) _Notice(text: s.text(_message!), error: true),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                s.text(
                  'A day you typed in Kilofy keeps its weight. Only workouts finished in Train after turning this on are sent.',
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Divider(height: 1),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                s.text('Home screen widgets'),
                style: theme.textTheme.titleMedium,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                s.text(
                  'Touch and hold an empty spot on your home screen, tap Widgets and look for Kilofy. «Today» shows the workout with its weights and a Train button; «Week» shows workouts this week and your streak.',
                ),
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    super.key,
    required this.text,
    this.action,
    this.error = false,
  });

  final String text;
  final Widget? action;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: error ? scheme.errorContainer : scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text,
                style: TextStyle(
                  color: error ? scheme.onErrorContainer : scheme.onSurface,
                ),
              ),
              ?action,
            ],
          ),
        ),
      ),
    );
  }
}
