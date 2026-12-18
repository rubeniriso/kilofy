import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/backup/backup.dart';
import 'package:gym_app/backup/backup_providers.dart';
import 'package:gym_app/backup/backup_service.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/bottom_sheet.dart';

/// Drawer › Backup: save everything to a file, restore it, weekly backups.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _busy = false;

  void _say(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _run(Future<void> Function(BackupService service) action) async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      await action(await ref.read(backupServiceProvider.future));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _backUp() async {
    final s = context.s;
    final choice = await showAppBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const Key('backup-save'),
              leading: const Icon(Icons.save_alt),
              title: Text(s.text('Save to a file')),
              onTap: () => Navigator.pop(context, 'save'),
            ),
            ListTile(
              key: const Key('backup-share'),
              leading: const Icon(Icons.share_outlined),
              title: Text(s.text('Share')),
              onTap: () => Navigator.pop(context, 'share'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (choice == null) {
      return;
    }
    await _run((service) async {
      try {
        if (choice == 'share') {
          await service.share();
        } else if (!await service.saveAs()) {
          return;
        }
        _say(s.text('Backup saved'));
      } on Object catch (error) {
        debugPrint('Backup failed: $error');
        _say(s.text('Could not save the backup.'));
      }
    });
  }

  Future<void> _restore() async {
    final s = context.s;
    await _run((service) async {
      final ({String name, BackupFile backup})? picked;
      try {
        picked = await service.pick();
      } on BackupException catch (error) {
        _say(_problem(s, error.problem));
        return;
      }
      if (picked == null || !mounted) {
        return;
      }
      final summary = picked.backup.summary;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(s.restoreQuestion(picked!.name)),
          content: Text(s.restoreWarning(summary.routines, summary.sessions)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(s.text('Cancel')),
            ),
            FilledButton(
              key: const Key('restore-confirm'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(s.text('Restore')),
            ),
          ],
        ),
      );
      if (confirmed != true) {
        return;
      }
      try {
        await service.restore(picked.backup);
      } on BackupException catch (error) {
        _say(_problem(s, error.problem));
        return;
      }
      ref.invalidate(repositoryProvider);
      ref.read(dataRevisionProvider.notifier).bump();
      if (!mounted) {
        return;
      }
      _say(context.s.text('Data restored'));
      context.go('/');
    });
  }

  Future<void> _chooseFolder() async {
    await _run((service) async {
      if (await service.chooseFolder()) {
        await service.runWeeklyIfDue();
      }
    });
  }

  Future<void> _toggleWeekly(bool on) async {
    final settings = ref.read(backupSettingsProvider);
    if (on && (settings.folderUri == null || settings.folderLost)) {
      await _chooseFolder();
      return;
    }
    settings.setWeekly(on);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final settings = ref.watch(backupSettingsProvider);
    final now = ref.watch(clockProvider)();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final last = settings.lastAt;
        final summary = settings.lastSummary;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Card(
              elevation: 0,
              color: scheme.primaryContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.text('Last backup'),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      last == null
                          ? s.text('No backup yet')
                          : s.daysAgo(last, now),
                      key: const Key('backup-last'),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (last != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        [s.dayAndTime(last), ?settings.lastName].join(' · '),
                        style: TextStyle(color: scheme.onPrimaryContainer),
                      ),
                    ],
                    if (summary != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        s.backupTotals(
                          summary.routines,
                          summary.sessions,
                          summary.sets,
                        ),
                        key: const Key('backup-totals'),
                        style: TextStyle(color: scheme.onPrimaryContainer),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const Key('backup-now'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: _busy ? null : _backUp,
              icon: const Icon(Icons.download),
              label: Text(s.text('Back up now')),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 6, 6, 12),
              child: Text(
                s.text(
                  'Saves a file with all your routines, logs and settings. Keep it in Downloads, upload it to Drive or share it.',
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            OutlinedButton.icon(
              key: const Key('backup-restore'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: _busy ? null : _restore,
              icon: const Icon(Icons.upload),
              label: Text(s.text('Restore from file')),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
              child: Text(
                s.text('Automatic backup'),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            if (settings.folderLost)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  elevation: 0,
                  color: scheme.errorContainer,
                  child: ListTile(
                    key: const Key('backup-folder-lost'),
                    leading: Icon(
                      Icons.warning_amber,
                      color: scheme.onErrorContainer,
                    ),
                    title: Text(
                      s.text(
                        'The backup folder can no longer be used. Choose it again.',
                      ),
                      style: TextStyle(color: scheme.onErrorContainer),
                    ),
                  ),
                ),
              ),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                side: BorderSide(color: scheme.outlineVariant),
                borderRadius: BorderRadius.circular(20),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  SwitchListTile(
                    key: const Key('backup-weekly'),
                    title: Text(s.text('Every week')),
                    subtitle: Text(s.text('Once a week, if you have trained')),
                    value: settings.weekly && !settings.folderLost,
                    onChanged: _busy ? null : _toggleWeekly,
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    key: const Key('backup-folder'),
                    title: Text(s.text('Folder')),
                    subtitle: Text(
                      settings.folderName == null
                          ? s.text('Choose a folder')
                          : s.keepsLast(
                              settings.folderName!,
                              keptWeeklyBackups,
                            ),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _busy ? null : _chooseFolder,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

String _problem(AppStrings s, BackupProblem problem) {
  return switch (problem) {
    BackupProblem.tooNew => s.text(
      'This backup comes from a newer version of Kilofy. Update the app to restore it.',
    ),
    BackupProblem.invalid => s.text(
      'This file is not a Kilofy backup, or it is damaged. Nothing was changed.',
    ),
  };
}
