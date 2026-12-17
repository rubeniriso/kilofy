import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/domain/duration_estimate.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/l10n/train_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/bottom_sheet.dart';

/// Asks how full the gym was when a workout ends. Null when skipped.
Future<GymCrowd?> askGymCrowd(BuildContext context, {GymCrowd? current}) {
  return showAppBottomSheet<GymCrowd>(
    context: context,
    builder: (context) => GymCrowdPicker(current: current),
  );
}

/// Asks how full the gym was and saves the answer on the session of
/// [routineId] on [day]. A skipped question leaves it as it was.
Future<GymCrowd?> askAndSaveGymCrowd(
  BuildContext context,
  WidgetRef ref,
  int routineId,
  DateTime day, {
  GymCrowd? current,
}) async {
  final crowd = await askGymCrowd(context, current: current);
  if (crowd == null) {
    return null;
  }
  await ref.mutate(
    (repository) =>
        repository.setGymCrowd(routineId: routineId, day: day, crowd: crowd),
  );
  return crowd;
}

class GymCrowdPicker extends StatelessWidget {
  const GymCrowdPicker({super.key, this.current});

  final GymCrowd? current;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    return Padding(
      key: const Key('gym-crowd-sheet'),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.gymCrowdQuestion, style: theme.textTheme.titleMedium),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final crowd in GymCrowd.values)
                ChoiceChip(
                  key: Key('gym-crowd-${crowd.name}'),
                  label: Text(s.gymCrowd(crowd)),
                  selected: crowd == current,
                  onSelected: (_) => Navigator.pop(context, crowd),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              key: const Key('gym-crowd-skip'),
              onPressed: () => Navigator.pop(context),
              child: Text(s.text('Skip')),
            ),
          ),
        ],
      ),
    );
  }
}
