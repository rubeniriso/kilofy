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

/// What was done the last time with an exercise, and the note of that day.
class LastTimeCard extends ConsumerWidget {
  const LastTimeCard({
    super.key,
    required this.day,
    required this.exercise,
    this.targetReps,
    this.equipmentId,
  });

  final DateTime day;
  final Exercise exercise;
  final int? targetReps;

  /// Shows the last session with this equipment item.
  final int? equipmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final last = ref
        .watch(
          lastTimeProvider((
            exerciseKey: exercise.storageKey,
            targetReps: targetReps,
            iso: formatIsoDate(day),
            equipmentId: equipmentId,
          )),
        )
        .value;
    if (last == null) {
      return const SizedBox.shrink();
    }
    return Container(
      key: Key('last-time-${exercise.storageKey}'),
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // On one line while it fits, else the sets go below.
          Wrap(
            spacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                s.lastTimeOn(last.day),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                s.setsLine(last.sets),
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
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
    );
  }
}

/// The fixed note of an exercise and the one of [day]. Tap to edit them.
class ExerciseNotes extends ConsumerWidget {
  const ExerciseNotes({
    super.key,
    required this.routineId,
    required this.workoutId,
    required this.day,
    required this.exercise,
    this.hideEmpty = false,
  });

  final int routineId;
  final int workoutId;
  final DateTime day;
  final Exercise exercise;

  /// Shows nothing without notes: the screen has its own button to add one.
  final bool hideEmpty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fixed = ref.watch(workoutNotesProvider(workoutId)).value?[exercise];
    final today = ref
        .watch(
          sessionNotesProvider((routineId: routineId, iso: formatIsoDate(day))),
        )
        .value?[exercise.storageKey];
    final empty = fixed == null && today == null;
    if (empty && hideEmpty) {
      return const SizedBox.shrink();
    }
    final noteColors = _NoteColors.of(theme.brightness);
    final foreground = empty ? scheme.onSurfaceVariant : noteColors.foreground;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Material(
        key: Key('notes-${exercise.storageKey}'),
        color: empty ? Colors.transparent : noteColors.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: empty ? scheme.outlineVariant : noteColors.border,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => editExerciseNotes(
            context,
            ref,
            routineId: routineId,
            workoutId: workoutId,
            day: day,
            exercise: exercise,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
              child: Row(
                children: [
                  Icon(
                    Icons.sticky_note_2_outlined,
                    size: 20,
                    color: foreground,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (empty)
                          Text(
                            s.text('Add a note'),
                            style: TextStyle(color: foreground),
                          ),
                        if (fixed != null)
                          Text(
                            fixed,
                            key: const Key('fixed-note'),
                            style: TextStyle(color: foreground),
                          ),
                        if (today != null)
                          Text(
                            '${s.text('Today')}: $today',
                            style: TextStyle(
                              color: foreground,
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
                    color: foreground,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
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

/// Opens the notes sheet of [exercise] and saves what comes back.
Future<void> editExerciseNotes(
  BuildContext context,
  WidgetRef ref, {
  required int routineId,
  required int workoutId,
  required DateTime day,
  required Exercise exercise,
}) async {
  final repository = await ref.read(repositoryProvider.future);
  final workout = await repository.workoutDetails(workoutId);
  final notes = await repository.sessionNotes(routineId, day);
  if (!context.mounted) {
    return;
  }
  final result = await showNotesSheet(
    context,
    title: context.s.exerciseName(exercise),
    fixed: [
      for (final entry in workout.exercises)
        if (entry.exercise == exercise) entry.note,
    ].firstOrNull,
    today: notes[exercise.storageKey],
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
