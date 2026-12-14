import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/data/stats_queries.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/l10n/train_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/bottom_sheet.dart';
import 'package:gym_app/widgets/plate_view.dart';

/// The last session of an exercise before a day, same rep target.
final lastTimeProvider =
    FutureProvider.family<
      LastTime?,
      ({String exerciseKey, int? targetReps, String iso, int? equipmentId})
    >((ref, key) async {
      ref.watch(dataRevisionProvider);
      final repository = await ref.watch(repositoryProvider.future);
      return repository.lastTime(
        Exercise.fromStorage(key.exerciseKey),
        targetReps: key.targetReps,
        before: parseIsoDate(key.iso),
        equipmentId: key.equipmentId,
      );
    });

/// Fixed notes of a workout's exercises.
final workoutNotesProvider = FutureProvider.family<Map<Exercise, String>, int>((
  ref,
  workoutId,
) async {
  ref.watch(dataRevisionProvider);
  final repository = await ref.watch(repositoryProvider.future);
  final workout = await repository.workoutDetails(workoutId);
  return {
    for (final exercise in workout.exercises)
      if (exercise.note != null) exercise.exercise: exercise.note!,
  };
});

/// Notes of a day's session, by exercise key ('' for the whole session).
final sessionNotesProvider =
    FutureProvider.family<Map<String, String>, ({int routineId, String iso})>((
      ref,
      key,
    ) async {
      ref.watch(dataRevisionProvider);
      final repository = await ref.watch(repositoryProvider.future);
      return repository.sessionNotes(key.routineId, parseIsoDate(key.iso));
    });

/// Opens the history of [exercise].
void openExerciseHistory(BuildContext context, Exercise exercise) {
  context.push('/exercises/${exercise.storageKey}/history');
}

/// Help under an exercise while training or logging: plates for the bar,
/// what was done last time, and its notes.
class ExerciseAids extends ConsumerWidget {
  const ExerciseAids({
    super.key,
    required this.routineId,
    required this.workoutId,
    required this.day,
    required this.exercise,
    this.targetReps,
    this.weightKg,
    this.equipmentId,
  });

  /// "Last time" shows the last session with this equipment item.
  final int? equipmentId;
  final int routineId;
  final int workoutId;
  final DateTime day;
  final Exercise exercise;
  final int? targetReps;

  /// Shows the plates for this weight on a barbell exercise.
  final double? weightKg;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final iso = formatIsoDate(day);
    final last = ref
        .watch(
          lastTimeProvider((
            exerciseKey: exercise.storageKey,
            targetReps: targetReps,
            iso: iso,
            equipmentId: equipmentId,
          )),
        )
        .value;
    final fixed = ref.watch(workoutNotesProvider(workoutId)).value?[exercise];
    final today = ref
        .watch(sessionNotesProvider((routineId: routineId, iso: iso)))
        .value?[exercise.storageKey];
    final weight = weightKg;
    final noteColors = _NoteColors.of(theme.brightness);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (weight != null && exercise.equipment == Equipment.barbell) ...[
          const SizedBox(height: 12),
          GymPlateView(targetKg: weight),
        ],
        if (last != null) ...[
          const SizedBox(height: 10),
          Container(
            key: Key('last-time-${exercise.storageKey}'),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.lastTimeOn(last.day),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  s.setsLine(last.sets),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (last.note != null)
                  Text(
                    '«${last.note}»',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        Material(
          key: Key('notes-${exercise.storageKey}'),
          color: fixed == null && today == null
              ? Colors.transparent
              : noteColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: fixed == null && today == null
                  ? scheme.outlineVariant
                  : noteColors.border,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _editNotes(context, ref, fixed, today),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
              child: Row(
                children: [
                  Icon(
                    Icons.sticky_note_2_outlined,
                    size: 20,
                    color: fixed == null && today == null
                        ? scheme.onSurfaceVariant
                        : noteColors.foreground,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: fixed == null && today == null
                        ? Text(
                            s.text('Add a note'),
                            style: TextStyle(color: scheme.onSurfaceVariant),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (fixed != null)
                                Text(
                                  fixed,
                                  key: const Key('fixed-note'),
                                  style: TextStyle(
                                    color: noteColors.foreground,
                                  ),
                                ),
                              if (today != null)
                                Text(
                                  '${s.text('Today')}: $today',
                                  style: TextStyle(
                                    color: noteColors.foreground,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                            ],
                          ),
                  ),
                  Icon(
                    Icons.edit_outlined,
                    size: 18,
                    semanticLabel: s.text('Edit note'),
                    color: fixed == null && today == null
                        ? scheme.onSurfaceVariant
                        : noteColors.foreground,
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _editNotes(
    BuildContext context,
    WidgetRef ref,
    String? fixed,
    String? today,
  ) async {
    final result = await showNotesSheet(
      context,
      title: context.s.exerciseName(exercise),
      fixed: fixed,
      today: today,
    );
    if (result == null) {
      return;
    }
    await ref.mutate((repository) async {
      await repository.setExerciseNote(
        workoutId: workoutId,
        exercise: exercise,
        note: result.fixed,
      );
      await repository.setSessionNote(
        routineId: routineId,
        day: day,
        exercise: exercise,
        note: result.today,
      );
    });
  }
}

class _NoteColors {
  const _NoteColors(this.background, this.border, this.foreground);

  final Color background;
  final Color border;
  final Color foreground;

  static _NoteColors of(Brightness brightness) => brightness == Brightness.dark
      ? const _NoteColors(
          Color(0xFF3A2C10),
          Color(0xFF8A6A2A),
          Color(0xFFFFDDB0),
        )
      : const _NoteColors(
          Color(0xFFFFF8E6),
          Color(0xFFE8C77A),
          Color(0xFF4A2800),
        );
}

/// Edits the fixed note of an exercise and its note for today.
Future<({String fixed, String today})?> showNotesSheet(
  BuildContext context, {
  required String title,
  String? fixed,
  String? today,
}) {
  return showAppBottomSheet<({String fixed, String today})>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (context) => _NotesSheet(title: title, fixed: fixed, today: today),
  );
}

class _NotesSheet extends StatefulWidget {
  const _NotesSheet({required this.title, this.fixed, this.today});

  final String title;
  final String? fixed;
  final String? today;

  @override
  State<_NotesSheet> createState() => _NotesSheetState();
}

class _NotesSheetState extends State<_NotesSheet> {
  late final _fixed = TextEditingController(text: widget.fixed);
  late final _today = TextEditingController(text: widget.today);

  @override
  void dispose() {
    _fixed.dispose();
    _today.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
            key: const Key('note-fixed'),
            controller: _fixed,
            maxLines: 2,
            minLines: 1,
            decoration: InputDecoration(
              labelText: s.text('Every session'),
              hintText: s.text('Rack on hole 12'),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('note-today'),
            controller: _today,
            maxLines: 2,
            minLines: 1,
            decoration: InputDecoration(
              labelText: s.text('Only today'),
              hintText: s.text('Slept badly'),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('note-save'),
            onPressed: () => Navigator.pop(context, (
              fixed: _fixed.text,
              today: _today.text,
            )),
            child: Text(s.text('Save')),
          ),
        ],
      ),
    );
  }
}

/// The note of a whole session, saved as it is typed.
class SessionNoteField extends ConsumerStatefulWidget {
  const SessionNoteField({
    super.key,
    required this.routineId,
    required this.day,
  });

  final int routineId;
  final DateTime day;

  @override
  ConsumerState<SessionNoteField> createState() => _SessionNoteFieldState();
}

class _SessionNoteFieldState extends ConsumerState<SessionNoteField> {
  final _controller = TextEditingController();
  var _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repository = await ref.read(repositoryProvider.future);
    final notes = await repository.sessionNotes(widget.routineId, widget.day);
    if (!mounted) {
      return;
    }
    _controller.text = notes[''] ?? '';
    setState(() => _loaded = true);
  }

  Future<void> _save(String text) async {
    final repository = await ref.read(repositoryProvider.future);
    await repository.setSessionNote(
      routineId: widget.routineId,
      day: widget.day,
      note: text,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: TextField(
        key: const Key('session-note'),
        controller: _controller,
        enabled: _loaded,
        minLines: 1,
        maxLines: 3,
        onChanged: _save,
        decoration: InputDecoration(
          labelText: s.text('Workout note'),
          hintText: s.text('How did it feel?'),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
