import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/integrations/home_widget_data.dart';
import 'package:gym_app/integrations/home_widget_gateway.dart';
import 'package:gym_app/integrations/integrations_providers.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';

/// Keeps the home screen widgets and Health Connect up to date: when the
/// app opens, comes back to the front, and after every change to the data.
/// Opens Train when the widget's button is tapped.
class IntegrationsBinder extends ConsumerStatefulWidget {
  const IntegrationsBinder({
    super.key,
    required this.router,
    required this.child,
  });

  final GoRouter router;
  final Widget child;

  @override
  ConsumerState<IntegrationsBinder> createState() => _IntegrationsBinderState();
}

class _IntegrationsBinderState extends ConsumerState<IntegrationsBinder>
    with WidgetsBindingObserver {
  StreamSubscription<Uri?>? _clicks;
  Timer? _debounce;
  var _syncing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final widgets = ref.read(homeWidgetProvider);
    _clicks = widgets.clicks.listen(_open);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _open(await widgets.launchedFrom());
      _schedule();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_clicks?.cancel());
    _debounce?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _schedule();
    }
  }

  void _open(Uri? uri) {
    if (uri == null || uri.host != trainUri.host) {
      return;
    }
    widget.router.go('/autopilot');
  }

  void _schedule() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      unawaited(_sync());
    });
  }

  Future<void> _sync() async {
    if (_syncing || !mounted) {
      return;
    }
    final widgets = ref.read(homeWidgetProvider);
    final settings = ref.read(healthSettingsProvider);
    if (widgets is NoHomeWidget &&
        !settings.sendWorkouts &&
        !settings.readWeight) {
      return;
    }
    _syncing = true;
    try {
      if (widgets is! NoHomeWidget) {
        final repository = await ref.read(repositoryProvider.future);
        final now = ref.read(clockProvider)();
        final tomorrow = addCalendarDays(dateOnly(now), 1);
        final s = mounted ? context.s : null;
        if (s != null) {
          final snapshot = buildWidgetSnapshot(
            today: await repository.loadHome(now),
            tomorrow: await repository.loadHome(tomorrow),
            week: await repository.weekProgress(now),
            s: s,
          );
          await widgets.publish(snapshot, nextDay: tomorrow);
        }
      }
      final health = await ref.read(healthSyncProvider.future);
      final result = await health.run();
      if (result.weights > 0) {
        ref.read(dataRevisionProvider.notifier).bump();
      }
    } on Object catch (error) {
      debugPrint('Widget or Health Connect sync failed: $error');
    } finally {
      _syncing = false;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Language or unit changed: the widget text changes too.
    _schedule();
  }

  @override
  Widget build(BuildContext context) {
    // Registers the dependency on the language and unit.
    context.s;
    // Every data change refreshes the widget and sends new workouts.
    ref.listen(dataRevisionProvider, (_, _) => _schedule());
    return widget.child;
  }
}
