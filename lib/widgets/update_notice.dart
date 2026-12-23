import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/autopilot/autopilot_controller.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/l10n/update_strings.dart';
import 'package:gym_app/updates/update_providers.dart';
import 'package:gym_app/widgets/list_card.dart';

/// Opens the store's update screen, and says so if it could not.
Future<void> _update(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final failed = context.s.updateFailed();
  if (!await ref.read(updateGatewayProvider).update()) {
    messenger.showSnackBar(SnackBar(content: Text(failed)));
  }
}

/// On Home, tells that the store has a new version. "Not now" hides it until
/// the next version. It waits while a workout runs, since updating restarts
/// the app.
class UpdateNotice extends ConsumerWidget {
  const UpdateNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final version = ref.watch(availableUpdateProvider);
    final training = ref.watch(autopilotProvider) != null;
    if (version == null || training) {
      return const SizedBox.shrink();
    }
    final settings = ref.watch(updateSettingsProvider);
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        if (settings.dismissed == version) {
          return const SizedBox.shrink();
        }
        final s = context.s;
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        return Card(
          key: const Key('update-notice'),
          margin: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          color: scheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.system_update_outlined,
                      color: scheme.onSecondaryContainer,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        s.updateTitle(),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: scheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                OverflowBar(
                  alignment: MainAxisAlignment.end,
                  spacing: 8,
                  children: [
                    TextButton(
                      key: const Key('update-later'),
                      onPressed: () => settings.dismiss(version),
                      child: Text(s.updateLater()),
                    ),
                    FilledButton(
                      key: const Key('update-now'),
                      onPressed: () => _update(context, ref),
                      child: Text(s.updateNow()),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// On More, the same update for whoever put it off.
class UpdateTile extends ConsumerWidget {
  const UpdateTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(availableUpdateProvider) == null) {
      return const SizedBox.shrink();
    }
    final s = context.s;
    return ListCard(
      children: [
        ListRow(
          key: const Key('more-update'),
          icon: const Icon(Icons.system_update_outlined),
          title: s.updateRow(),
          subtitle: s.updateRowDetail(),
          onTap: () => _update(context, ref),
        ),
      ],
    );
  }
}
