import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/autopilot/autopilot_header.dart';
import 'package:gym_app/widgets/advanced_mode_tile.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/locale_controller.dart';
import 'package:gym_app/rest_alerts/rest_alert_providers.dart';
import 'package:gym_app/theme_mode_controller.dart';

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.themeMode,
    required this.locale,
    required this.child,
  });

  final ThemeModeController themeMode;
  final LocaleController locale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final location = GoRouterState.of(context).matchedLocation;
    final onHome = location == '/';
    final onRoutines = location.startsWith('/routines');
    final onExercises = location == '/exercises';
    final showMenu =
        location == '/' || location == '/routines' || location == '/exercises';

    // These draw their own top row, with the day and its actions.
    final ownBar = location.endsWith('/autopilot');

    return Scaffold(
      appBar: ownBar ? null : AppBar(
        title: onHome ? const _Brand() : Text(_title(s, location)),
        centerTitle: onHome ? false : null,
        titleSpacing: onHome ? 0 : null,
        leading: showMenu
            ? Builder(
                builder: (context) {
                  return IconButton(
                    icon: const Icon(Icons.menu),
                    tooltip: s.text('Open menu'),
                    onPressed: () => Scaffold.of(context).openDrawer(),
                  );
                },
              )
            : const BackButton(),
      ),
      drawer: Drawer(
        child: SafeArea(
          child: ListenableBuilder(
            listenable: Listenable.merge([themeMode, locale]),
            builder: (context, _) {
              final copy = context.s;
              final theme = Theme.of(context);
              final scheme = theme.colorScheme;
              Widget section(String label) => Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                child: Text(
                  label,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              );
              return ListTileTheme.merge(
                selectedColor: scheme.onPrimaryContainer,
                selectedTileColor: scheme.primaryContainer,
                iconColor: scheme.onSurfaceVariant,
                shape: const StadiumBorder(),
                minTileHeight: 56,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(12, 16, 12, 24),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                      child: Row(
                        children: [
                          const BrandLogo(
                            key: Key('drawer-logo'),
                            size: 40,
                          ),
                          const SizedBox(width: 12),
                          Text('Kilofy', style: theme.textTheme.headlineSmall),
                        ],
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.home_outlined),
                      title: Text(copy.text('Home')),
                      selected: onHome,
                      onTap: () {
                        final router = GoRouter.of(context);
                        Navigator.pop(context);
                        if (onHome) {
                          return;
                        }
                        router.go('/');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.fitness_center),
                      title: Text(copy.text('Exercises')),
                      selected: onExercises,
                      onTap: () {
                        final router = GoRouter.of(context);
                        Navigator.pop(context);
                        if (onExercises) {
                          return;
                        }
                        if (location == '/') {
                          router.push('/exercises');
                        } else {
                          router.go('/exercises');
                        }
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.calendar_month_outlined),
                      title: Text(copy.text('Routines')),
                      selected: onRoutines,
                      onTap: () {
                        final router = GoRouter.of(context);
                        Navigator.pop(context);
                        if (location == '/routines') {
                          return;
                        }
                        if (location == '/') {
                          router.push('/routines');
                        } else {
                          router.go('/routines');
                        }
                      },
                    ),
                    ListTile(
                      key: const Key('drawer-backup'),
                      leading: const Icon(Icons.backup_outlined),
                      title: Text(copy.text('Backup')),
                      onTap: () {
                        final router = GoRouter.of(context);
                        Navigator.pop(context);
                        router.push('/backup');
                      },
                    ),
                    ListTile(
                      key: const Key('drawer-body-weight'),
                      leading: const Icon(Icons.monitor_weight_outlined),
                      title: Text(copy.text('Body weight')),
                      onTap: () {
                        final router = GoRouter.of(context);
                        Navigator.pop(context);
                        router.push('/bodyweight');
                      },
                    ),
                    ListTile(
                      key: const Key('drawer-health'),
                      leading: const Icon(Icons.favorite_border),
                      title: Text(copy.text('Widget and Health Connect')),
                      onTap: () {
                        final router = GoRouter.of(context);
                        Navigator.pop(context);
                        router.push('/health');
                      },
                    ),
                    ListTile(
                      key: const Key('drawer-equipment'),
                      leading: const Icon(
                        Icons.precision_manufacturing_outlined,
                      ),
                      title: Text(copy.text('My equipment')),
                      onTap: () {
                        final router = GoRouter.of(context);
                        Navigator.pop(context);
                        router.push('/equipment');
                      },
                    ),
                    ListTile(
                      key: const Key('drawer-weights'),
                      leading: const Icon(Icons.fitness_center),
                      title: Text(copy.text('Weights and progression')),
                      onTap: () {
                        final router = GoRouter.of(context);
                        Navigator.pop(context);
                        router.push('/weights');
                      },
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: Divider(height: 1),
                    ),
                    section(copy.text('Theme')),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SegmentedButton<ThemeMode>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(
                            value: ThemeMode.system,
                            label: Text(
                              copy.text('System'),
                              key: const Key('theme-system'),
                            ),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            label: Text(
                              copy.text('Light'),
                              key: const Key('theme-light'),
                            ),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text(
                              copy.text('Dark'),
                              key: const Key('theme-dark'),
                            ),
                          ),
                        ],
                        selected: {themeMode.mode},
                        onSelectionChanged: (selection) {
                          themeMode.setMode(selection.first);
                        },
                      ),
                    ),
                    section(copy.text('Language')),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SegmentedButton<AppLanguage>(
                        showSelectedIcon: false,
                        style: const ButtonStyle(
                          visualDensity: VisualDensity.compact,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        segments: [
                          ButtonSegment(
                            value: AppLanguage.system,
                            label: Text(
                              copy.text('System'),
                              key: const Key('language-system'),
                            ),
                          ),
                          ButtonSegment(
                            value: AppLanguage.english,
                            label: Text(
                              copy.text('English'),
                              key: const Key('language-english'),
                            ),
                          ),
                          ButtonSegment(
                            value: AppLanguage.spanish,
                            label: Text(
                              copy.text('Spanish'),
                              key: const Key('language-spanish'),
                            ),
                          ),
                        ],
                        selected: {locale.language},
                        onSelectionChanged: (selection) {
                          locale.setLanguage(selection.first);
                        },
                      ),
                    ),
                    section(copy.text('Rest alerts')),
                    const RestAlertSettingsTiles(),
                    section(copy.text('Advanced')),
                    const AdvancedModeTile(),
                  ],
                ),
              );
            },
          ),
        ),
      ),
      // Every screen ends above the phone's navigation bar (Android buttons
      // or gestures), so no list or button stays under it. Screens don't
      // need their own bottom SafeArea.
      body: SafeArea(
        top: ownBar,
        child: Column(
          children: [
            AutopilotHeader(location: location),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

/// Logo and name, as the title of Home.
class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const BrandLogo(size: 30),
        const SizedBox(width: 10),
        Text('Kilofy', semanticsLabel: 'Kilofy, ${context.s.text('Home')}'),
      ],
    );
  }
}

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 4),
      child: Image.asset(
        'assets/branding/logo.png',
        width: size,
        height: size,
        cacheWidth: 160,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}

String _title(AppStrings s, String location) {
  if (location == '/log' || location.endsWith('/log')) {
    return s.text('Log session');
  }
  if (location == '/autopilot' || location.endsWith('/autopilot')) {
    return s.text('Train');
  }
  if (location.contains('/days/')) {
    return s.text('Day');
  }
  if (location.contains('/workouts/')) {
    return s.text('Workout');
  }
  if (location.contains('/progress')) {
    return s.text('Progress');
  }
  if (location.endsWith('/history')) {
    return s.text('History');
  }
  if (location == '/summary') {
    return s.text('Summary');
  }
  if (location == '/backup') {
    return s.text('Backup');
  }
  if (location == '/bodyweight') {
    return s.text('Body weight');
  }
  if (location == '/equipment') {
    return s.text('My equipment');
  }
  if (location == '/weights') {
    return s.text('Weights and progression');
  }
  if (location == '/exercises') {
    return s.text('Exercises');
  }
  if (location == '/health') {
    return s.text('Widget and Health Connect');
  }
  if (location == '/routines/new') {
    return s.text('New routine');
  }
  if (location.startsWith('/routines')) {
    return s.text('Routines');
  }
  return 'Kilofy';
}
