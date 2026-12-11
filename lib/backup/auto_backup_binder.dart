import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/backup/backup_providers.dart';
import 'package:gym_app/backup/backup_service.dart';
import 'package:gym_app/l10n/app_strings.dart';

/// Runs the weekly backup when the app opens or comes back to the front,
/// and says so when the backup folder can't be used any more.
class AutoBackupBinder extends ConsumerStatefulWidget {
  const AutoBackupBinder({
    super.key,
    required this.router,
    required this.child,
  });

  final GoRouter router;
  final Widget child;

  @override
  ConsumerState<AutoBackupBinder> createState() => _AutoBackupBinderState();
}

class _AutoBackupBinderState extends ConsumerState<AutoBackupBinder>
    with WidgetsBindingObserver {
  bool _running = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_check()));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_check());
    }
  }

  Future<void> _check() async {
    final settings = ref.read(backupSettingsProvider);
    if (_running || !settings.weekly || settings.folderUri == null) {
      return;
    }
    _running = true;
    try {
      final service = await ref.read(backupServiceProvider.future);
      final result = await service.runWeeklyIfDue();
      if (result == WeeklyResult.folderLost && mounted) {
        final s = context.s;
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text(
              s.text(
                'The backup folder can no longer be used. Choose it again.',
              ),
            ),
            action: SnackBarAction(
              label: s.text('Choose'),
              onPressed: () => widget.router.push('/backup'),
            ),
          ),
        );
      }
    } on Object catch (error) {
      debugPrint('Weekly backup failed: $error');
    } finally {
      _running = false;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
