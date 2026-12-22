import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/l10n/home_strings.dart';
import 'package:gym_app/l10n/start_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/screens/routines_screen.dart';
import 'package:gym_app/widgets/home_today.dart';
import 'package:gym_app/widgets/ui.dart';

/// Home without a current routine: what a routine is, how it will look and
/// how to create one. With routines but none current, it asks to pick one.
class HomeEmpty extends ConsumerWidget {
  const HomeEmpty({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routines = ref.watch(routinesProvider).value;
    if (routines == null) {
      return const SizedBox.shrink();
    }
    final s = context.s;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final first = routines.isEmpty;
    if (first) {
      // Whoever sees this gets the tips once there is a workout to show.
      final tips = ref.read(homeTipsProvider);
      WidgetsBinding.instance.addPostFrameCallback((_) => tips.arm());
    }
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            children: [
              Text(
                first ? s.firstRoutineTitle() : s.noCurrentRoutineTitle(),
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                first ? s.firstRoutineBody() : s.noCurrentRoutineBody(),
                style: muted,
              ),
              if (first) ...[
                const SizedBox(height: 20),
                const _Example(),
                const SizedBox(height: 24),
                Text(s.howItWorks(), style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                for (final (index, (title, detail))
                    in s.creationSteps().indexed)
                  NumberedStep(number: index + 1, title: title, detail: detail),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!first) ...[
                FilledButton(
                  key: const Key('home-routines'),
                  style: _tall,
                  onPressed: () => context.push('/routines'),
                  child: Text(s.seeRoutines()),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  key: const Key('new-routine'),
                  style: _tall,
                  onPressed: () => context.push('/routines/new'),
                  icon: const Icon(Icons.add),
                  label: Text(s.createRoutine()),
                ),
              ] else ...[
                FilledButton.icon(
                  key: const Key('new-routine'),
                  style: _tall,
                  onPressed: () => context.push('/routines/new'),
                  icon: const Icon(Icons.add),
                  label: Text(s.createRoutine()),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        key: const Key('home-import'),
                        onPressed: () => importRoutine(context, ref),
                        child: Text(
                          s.importRoutine(),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    Expanded(
                      child: TextButton(
                        key: const Key('home-restore'),
                        onPressed: () => context.push('/backup'),
                        child: Text(
                          s.restoreBackup(),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  static final _tall = FilledButton.styleFrom(
    minimumSize: const Size.fromHeight(52),
  );
}

/// What Home will look like, clearly marked as an example.
class _Example extends StatelessWidget {
  const _Example();

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Widget row(Exercise exercise, String sets, double kg) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              s.exerciseName(exercise),
              style: theme.textTheme.titleSmall,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              '$sets · ${s.weightWithUnit(kg)}',
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s.todayIs(s.exampleWorkout()),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InfoPill(s.example()),
            ],
          ),
          const SizedBox(height: 10),
          HeroPanel(
            children: [
              row(Exercise.squat, '4 × 5–6', 72.5),
              row(Exercise.barbellLunge, '3 × 10–12', 40),
            ],
          ),
        ],
      ),
    );
  }
}

/// A numbered line of a short explanation, or a tick once it is done.
class NumberedStep extends StatelessWidget {
  const NumberedStep({
    super.key,
    required this.number,
    required this.title,
    required this.detail,
    this.done = false,
  });

  final int number;
  final String title;
  final String detail;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: done ? scheme.primary : scheme.secondaryContainer,
            foregroundColor: done
                ? scheme.onPrimary
                : scheme.onSecondaryContainer,
            child: done
                ? const Icon(Icons.check, size: 18)
                : Text(
                    '$number',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                Text(
                  detail,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
