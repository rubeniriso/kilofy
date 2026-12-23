import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/backup/auto_backup_binder.dart';
import 'package:gym_app/backup/backup_files.dart';
import 'package:gym_app/backup/backup_providers.dart';
import 'package:gym_app/backup/backup_settings.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/home_tips_controller.dart';
import 'package:gym_app/integrations/health_gateway.dart';
import 'package:gym_app/integrations/health_settings.dart';
import 'package:gym_app/integrations/integrations_binder.dart';
import 'package:gym_app/integrations/integrations_providers.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/locale_controller.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/rest_alerts/rest_alert_providers.dart';
import 'package:gym_app/rest_alerts/rest_alert_settings.dart';
import 'package:gym_app/rest_alerts/rest_alerts.dart';
import 'package:gym_app/rest_alerts/rest_alerts_binder.dart';
import 'package:gym_app/router.dart';
import 'package:gym_app/theme.dart';
import 'package:gym_app/theme_mode_controller.dart';
import 'package:gym_app/updates/update_gateway.dart';
import 'package:gym_app/updates/update_providers.dart';
import 'package:gym_app/updates/update_settings.dart';
import 'package:gym_app/weight_unit_controller.dart';

class GymApp extends StatelessWidget {
  const GymApp({
    super.key,
    this.themeMode,
    this.locale,
    this.weightUnit,
    this.database,
    this.clock,
    this.restAlerts,
    this.restAlertSettings,
    this.backupSettings,
    this.backupFiles,
    this.healthSettings,
    this.health,
    this.homeTips,
    this.updateSettings,
    this.updates,
  });

  final ThemeModeController? themeMode;
  final LocaleController? locale;

  /// kg or lb, saved with the preferences.
  final WeightUnitController? weightUnit;
  final AppDatabase? database;
  final DateTime Function()? clock;

  /// Notifications for the rest timer. Tests pass a fake.
  final RestAlerts? restAlerts;

  /// Saved sound, vibration and heads-up choices for rest alerts.
  final RestAlertSettings? restAlertSettings;

  /// Last backup and weekly backup choice, saved with the preferences.
  final BackupSettings? backupSettings;

  /// File pickers and the share sheet. Tests pass a fake.
  final BackupFiles? backupFiles;

  /// Health Connect choices, saved with the preferences.
  final HealthSettings? healthSettings;

  /// Health Connect itself. Tests pass a fake.
  final HealthGateway? health;

  /// Whether the first tips are still to be shown, saved with the preferences.
  final HomeTipsController? homeTips;

  /// The update the user put off, saved with the preferences.
  final UpdateSettings? updateSettings;

  /// The store the app updates from. Tests pass a fake.
  final UpdateGateway? updates;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        if (themeMode != null)
          themeModeControllerProvider.overrideWithValue(themeMode!),
        if (locale != null) localeControllerProvider.overrideWithValue(locale!),
        if (weightUnit != null)
          weightUnitControllerProvider.overrideWithValue(weightUnit!),
        if (database != null) databaseProvider.overrideWith((ref) => database!),
        if (clock != null) clockProvider.overrideWithValue(clock!),
        if (restAlerts != null)
          restAlertsProvider.overrideWithValue(restAlerts!),
        if (restAlertSettings != null)
          restAlertSettingsProvider.overrideWithValue(restAlertSettings!),
        if (backupSettings != null)
          backupSettingsProvider.overrideWithValue(backupSettings!),
        if (backupFiles != null)
          backupFilesProvider.overrideWithValue(backupFiles!),
        if (healthSettings != null)
          healthSettingsProvider.overrideWithValue(healthSettings!),
        if (health != null) healthGatewayProvider.overrideWithValue(health!),
        if (homeTips != null) homeTipsProvider.overrideWithValue(homeTips!),
        if (updateSettings != null)
          updateSettingsProvider.overrideWithValue(updateSettings!),
        if (updates != null) updateGatewayProvider.overrideWithValue(updates!),
      ],
      child: const GymScaffold(),
    );
  }
}

class GymScaffold extends ConsumerStatefulWidget {
  const GymScaffold({super.key});

  @override
  ConsumerState<GymScaffold> createState() => _GymScaffoldState();
}

class _GymScaffoldState extends ConsumerState<GymScaffold>
    with WidgetsBindingObserver {
  late final ThemeModeController _themeMode;
  late final LocaleController _locale;
  late final WeightUnitController _unit;
  late final GoRouter _router;
  late Locale _platform;

  @override
  void initState() {
    super.initState();
    _themeMode = ref.read(themeModeControllerProvider);
    _locale = ref.read(localeControllerProvider);
    _unit = ref.read(weightUnitControllerProvider);
    _router = createRouter(_themeMode, _locale);
    _platform = WidgetsBinding.instance.platformDispatcher.locale;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    super.dispose();
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    final next = locales != null && locales.isNotEmpty
        ? locales.first
        : WidgetsBinding.instance.platformDispatcher.locale;
    if (next == _platform) {
      return;
    }
    setState(() => _platform = next);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_themeMode, _locale, _unit]),
      builder: (context, _) {
        final locale = _locale.resolve(_platform);
        return MaterialApp.router(
          onGenerateTitle: (context) => 'Kilofy',
          locale: locale,
          supportedLocales: const [Locale('en'), Locale('es')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          themeMode: _themeMode.mode,
          theme: buildAppTheme(Brightness.light),
          darkTheme: buildAppTheme(Brightness.dark),
          routerConfig: _router,
          builder: (context, child) {
            return AppStringsScope(
              strings: AppStrings(
                Localizations.localeOf(context),
                unit: _unit.unit,
              ),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: RestAlertsBinder(
                  child: AutoBackupBinder(
                    router: _router,
                    child: IntegrationsBinder(
                      router: _router,
                      child: child ?? const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
