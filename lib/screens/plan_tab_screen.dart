import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/screens/routine_editor_screen.dart';
import 'package:gym_app/screens/routines_screen.dart';
import 'package:gym_app/theme.dart';
import 'package:gym_app/widgets/database_view.dart';
import 'package:gym_app/widgets/screen_bar.dart';

/// The Plan tab: the current routine, or the list to pick one from.
class PlanTabScreen extends ConsumerWidget {
  const PlanTabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DatabaseView(
      value: ref.watch(routinesProvider),
      builder: (context, routines) {
        final current = routines.where((item) => item.isCurrent).firstOrNull;
        if (current == null) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TabHeading(context.s.text('Plan')),
              const Expanded(child: RoutinesScreen()),
            ],
          );
        }
        return RoutineEditorScreen(
          // Another routine starts on its own first view.
          key: ValueKey(current.id),
          routineId: current.id,
          inTab: true,
        );
      },
    );
  }
}

/// The routine the Plan tab shows, and the way to the others.
class CurrentRoutineButton extends StatelessWidget {
  const CurrentRoutineButton({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(AppRadius.tile),
      child: InkWell(
        key: const Key('plan-change-routine'),
        borderRadius: BorderRadius.circular(AppRadius.tile),
        onTap: () => context.push('/routines'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          child: Row(
            children: [
              Icon(Icons.star, size: 20, color: scheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                context.s.text('Change routine'),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: scheme.primary,
                ),
              ),
              Icon(Icons.expand_more, size: 20, color: scheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}
