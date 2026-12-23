import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';

/// Switch, on More, for advanced mode.
class AdvancedModeTile extends ConsumerWidget {
  const AdvancedModeTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final enabled = ref.watch(advancedModeProvider).value ?? false;
    return SwitchListTile(
      key: const Key('advanced-mode'),
      secondary: const Icon(Icons.tune),
      contentPadding: const EdgeInsets.fromLTRB(16, 0, 12, 0),
      title: Text(s.text('Advanced mode')),
      subtitle: Text(s.text('RPE per set and RPE progression.')),
      value: enabled,
      onChanged: (value) {
        ref.mutate((repository) => repository.setAdvancedMode(value));
      },
    );
  }
}
