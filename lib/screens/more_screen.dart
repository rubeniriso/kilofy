import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/locale_controller.dart';
import 'package:gym_app/rest_alerts/rest_alert_providers.dart';
import 'package:gym_app/theme_mode_controller.dart';
import 'package:gym_app/widgets/advanced_mode_tile.dart';
import 'package:gym_app/widgets/bottom_sheet.dart';
import 'package:gym_app/widgets/list_card.dart';
import 'package:gym_app/widgets/screen_bar.dart';
import 'package:gym_app/widgets/update_notice.dart';

/// The More tab: what is not today, the plan or the progress.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key, required this.themeMode, required this.locale});

  final ThemeModeController themeMode;
  final LocaleController locale;

  static String _themeName(ThemeMode mode) => switch (mode) {
    ThemeMode.system => 'System',
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
  };

  static String _languageName(AppLanguage language) => switch (language) {
    AppLanguage.system => 'System',
    AppLanguage.english => 'English',
    AppLanguage.spanish => 'Spanish',
  };

  Future<void> _pickTheme(BuildContext context) async {
    final picked = await _pick(
      context,
      title: 'Theme',
      selected: themeMode.mode,
      options: {for (final mode in ThemeMode.values) mode: _themeName(mode)},
      keyOf: (mode) => 'theme-${mode.name}',
    );
    if (picked != null) {
      themeMode.setMode(picked);
    }
  }

  Future<void> _pickLanguage(BuildContext context) async {
    final picked = await _pick(
      context,
      title: 'Language',
      selected: locale.language,
      options: {
        for (final language in AppLanguage.values)
          language: _languageName(language),
      },
      keyOf: (language) => 'language-${language.name}',
    );
    if (picked != null) {
      locale.setLanguage(picked);
    }
  }

  Future<T?> _pick<T>(
    BuildContext context, {
    required String title,
    required T selected,
    required Map<T, String> options,
    required String Function(T option) keyOf,
  }) {
    return showAppBottomSheet<T>(
      context: context,
      showDragHandle: true,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.s.text(title),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final MapEntry(key: option, value: label) in options.entries)
            ListTile(
              key: Key(keyOf(option)),
              leading: Icon(
                option == selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
              ),
              title: Text(context.s.text(label)),
              onTap: () => Navigator.pop(context, option),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  void _restAlerts(BuildContext context) {
    showAppBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.s.text('Rest alerts'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const RestAlertSettingsTiles(),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    Widget link(
      String key,
      IconData icon,
      String title,
      String path, [
      String? subtitle,
    ]) => ListRow(
      key: Key('more-$key'),
      icon: Icon(icon),
      title: s.text(title),
      subtitle: subtitle == null ? null : s.text(subtitle),
      onTap: () => context.push(path),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TabHeading(s.text('More')),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              const UpdateTile(),
              SectionLabel(s.text('Training')),
              ListCard(
                indent: 56,
                children: [
                  link(
                    'exercises',
                    Icons.fitness_center,
                    'Exercises',
                    '/exercises',
                    'Catalog and history',
                  ),
                  link(
                    'equipment',
                    Icons.precision_manufacturing_outlined,
                    'My equipment',
                    '/equipment',
                    'Machines that weigh differently',
                  ),
                  link(
                    'weights',
                    Icons.scale_outlined,
                    'Weights and progression',
                    '/weights',
                    'Unit, bar, plates and increments',
                  ),
                ],
              ),
              SectionLabel(s.text('Your data')),
              ListCard(
                indent: 56,
                children: [
                  link('backup', Icons.backup_outlined, 'Backup', '/backup'),
                  link(
                    'health',
                    Icons.favorite_border,
                    'Widget and Health Connect',
                    '/health',
                  ),
                ],
              ),
              SectionLabel(s.text('Preferences')),
              ListenableBuilder(
                listenable: Listenable.merge([themeMode, locale]),
                builder: (context, _) => ListCard(
                  indent: 56,
                  children: [
                    ListRow(
                      key: const Key('more-theme'),
                      icon: const Icon(Icons.palette_outlined),
                      title: s.text('Theme'),
                      value: s.text(_themeName(themeMode.mode)),
                      onTap: () => _pickTheme(context),
                    ),
                    ListRow(
                      key: const Key('more-language'),
                      icon: const Icon(Icons.language),
                      title: s.text('Language'),
                      value: s.text(_languageName(locale.language)),
                      onTap: () => _pickLanguage(context),
                    ),
                    ListRow(
                      key: const Key('more-rest-alerts'),
                      icon: const Icon(Icons.volume_up_outlined),
                      title: s.text('Rest alerts'),
                      subtitle: s.text('Sound, vibration and preparation'),
                      onTap: () => _restAlerts(context),
                    ),
                    const AdvancedModeTile(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
