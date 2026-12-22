import 'dart:async';

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/backup/backup_providers.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/routine_kind.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/schedule.dart';
import 'package:gym_app/domain/template_file.dart';
import 'package:gym_app/theme.dart';
import 'package:gym_app/widgets/bottom_sheet.dart';
import 'package:gym_app/widgets/database_view.dart';
import 'package:gym_app/widgets/routine_kind_picker.dart';
import 'package:gym_app/widgets/ui.dart';

class RoutinesScreen extends ConsumerWidget {
  const RoutinesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routines = ref.watch(routinesProvider);
    return DatabaseView(
      value: routines,
      builder: (context, items) {
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          itemCount: items.length + 2,
          separatorBuilder: (context, index) =>
              SizedBox(height: index == 0 ? 16 : 12),
          itemBuilder: (context, index) {
            if (index == 0) {
              final theme = Theme.of(context);
              return Text(
                context.s.text(
                  items.isEmpty
                      ? 'No routines yet.'
                      : 'Tap the star to make a routine current.',
                ),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              );
            }
            if (index == items.length + 1) {
              return const NewRoutineButton();
            }
            final item = items[index - 1];
            return item.isCurrent
                ? _CurrentRoutineCard(
                    item: item,
                    onDelete: () => _delete(context, ref, item.id),
                  )
                : _RoutineCard(
                    item: item,
                    onMakeCurrent: () => ref.mutate(
                      (repository) => repository.setCurrentRoutine(item.id),
                    ),
                    onDelete: () => _delete(context, ref, item.id),
                  );
          },
        );
      },
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(context.s.text('Delete this routine?')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.s.text('Cancel')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.s.text('Delete')),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    await ref.mutate((repository) => repository.deleteRoutine(id));
  }
}

/// "New routine" button that sits right below the last routine (or alone
/// when there are none) and opens [showCreateRoutineSheet].
class NewRoutineButton extends ConsumerWidget {
  const NewRoutineButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    return Tooltip(
      message: s.text('Create routine'),
      child: OutlinedButton.icon(
        key: const Key('new-routine'),
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        onPressed: () => showCreateRoutineSheet(context, ref),
        icon: const Icon(Icons.add),
        label: Text(s.text('New routine')),
      ),
    );
  }
}

/// Opens the create-routine sheet: empty, from a template or imported.
Future<void> showCreateRoutineSheet(BuildContext context, WidgetRef ref) {
  return showAppBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(sheetContext.s.text('Empty routine')),
              onTap: () {
                Navigator.pop(sheetContext);
                unawaited(createEmptyRoutine(context, ref));
              },
            ),
            ListTile(
              key: const ValueKey('create-from-template'),
              title: Text(sheetContext.s.text('From a template')),
              subtitle: Text(
                sheetContext.s.text('5×5, 5/3/1, PPL, full body, upper/lower'),
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                context.push('/routines/new');
              },
            ),
            ListTile(
              title: Text(sheetContext.s.text('Import template')),
              onTap: () {
                Navigator.pop(sheetContext);
                unawaited(importRoutine(context, ref));
              },
            ),
          ],
        ),
      );
    },
  );
}

/// Asks for a name and a type, and creates a routine without workouts.
Future<void> createEmptyRoutine(BuildContext context, WidgetRef ref) async {
  final draft = await showDialog<_DraftRoutine>(
    context: context,
    builder: (context) => const _NewRoutineDialog(),
  );
  if (draft == null || !context.mounted) {
    return;
  }
  final id = await ref.mutate((repository) async {
    final id = await repository.createRoutine(
      draft.name,
      kind: draft.kind,
      patternStart: draft.kind == RoutineKind.customPattern
          ? ref.read(clockProvider)()
          : null,
    );
    await _followIfNone(repository, id);
    return id;
  });
  if (!context.mounted) {
    return;
  }
  final editor = '/routines/$id?tab=3';
  if (GoRouterState.of(context).matchedLocation == '/routines/new') {
    // Back goes to where the new routine started, not to its steps.
    context.pushReplacement(editor);
  } else {
    unawaited(context.push(editor));
  }
}

/// A routine is current from the start when no other one is.
Future<void> _followIfNone(GymRepository repository, int id) async {
  final routines = await repository.listRoutines();
  if (!routines.any((routine) => routine.isCurrent)) {
    await repository.setCurrentRoutine(id);
  }
}

/// Asks for a shared template, as a .json file or as text, and creates its
/// routine.
Future<void> importRoutine(BuildContext context, WidgetRef ref) async {
  final source = await showDialog<String>(
    context: context,
    builder: (context) => const _ImportDialog(),
  );
  if (source == null || !context.mounted) {
    return;
  }
  try {
    final id = await ref.mutate((repository) async {
      final id = await repository.importRoutine(source);
      await _followIfNone(repository, id);
      return id;
    });
    if (!context.mounted) {
      return;
    }
    context.push('/routines/$id');
  } on FormatException {
    if (!context.mounted) {
      return;
    }
    _showMessage(context, context.s.text('That file is not a template.'));
  } on ArgumentError catch (error) {
    if (!context.mounted) {
      return;
    }
    _showMessage(context, context.s.errorMessage(error));
  }
}

class _DraftRoutine {
  const _DraftRoutine(this.name, this.kind);

  final String name;
  final RoutineKind kind;
}

class _NewRoutineDialog extends StatefulWidget {
  const _NewRoutineDialog();

  @override
  State<_NewRoutineDialog> createState() => _NewRoutineDialogState();
}

class _NewRoutineDialogState extends State<_NewRoutineDialog> {
  final _name = TextEditingController();
  var _kind = RoutineKind.staticWeek;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Enter a name.');
      return;
    }
    Navigator.pop(context, _DraftRoutine(name, _kind));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return AlertDialog(
      title: Text(s.text('New routine')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _name,
              autofocus: true,
              decoration: InputDecoration(
                labelText: s.text('Name'),
                errorText: _error == null ? null : s.text(_error!),
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 16),
            Text(s.text('Type'), style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            RoutineKindPicker(
              selected: _kind,
              onChanged: (kind) => setState(() => _kind = kind),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.text('Cancel')),
        ),
        TextButton(onPressed: _submit, child: Text(s.text('Create'))),
      ],
    );
  }
}

class _ImportDialog extends ConsumerStatefulWidget {
  const _ImportDialog();

  @override
  ConsumerState<_ImportDialog> createState() => _ImportDialogState();
}

class _ImportDialogState extends ConsumerState<_ImportDialog> {
  final _source = TextEditingController();
  String? _error;
  String? _fileError;

  @override
  void dispose() {
    _source.dispose();
    super.dispose();
  }

  /// Imports the chosen file right away. A wrong one leaves the dialog open.
  Future<void> _pickFile() async {
    setState(() {
      _error = null;
      _fileError = null;
    });
    try {
      final file = await ref.read(backupFilesProvider).pickBackup();
      if (file == null || !mounted) {
        return;
      }
      final source = utf8.decode(file.bytes);
      decodeTemplate(source);
      Navigator.pop(context, source);
    } on FormatException {
      _failFile('That file is not a template.');
    } on ArgumentError {
      _failFile('That file is not a template.');
    } on Exception {
      _failFile("The file couldn't be opened.");
    }
  }

  void _failFile(String message) {
    if (mounted) {
      setState(() => _fileError = message);
    }
  }

  void _submit() {
    final source = _source.text.trim();
    if (source.isEmpty) {
      setState(() {
        _error = 'Paste a template.';
        _fileError = null;
      });
      return;
    }
    try {
      jsonDecode(source);
    } on FormatException {
      setState(() {
        _error = 'That text is not a template.';
        _fileError = null;
      });
      return;
    }
    Navigator.pop(context, source);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(s.text('Import template')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.tonalIcon(
              key: const Key('import-file'),
              onPressed: _pickFile,
              icon: const Icon(Icons.upload_file),
              label: Text(s.text('Choose .json file')),
            ),
            if (_fileError != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  s.text(_fileError!),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Text(
              s.text('Or paste the text'),
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('import-text'),
              controller: _source,
              minLines: 4,
              maxLines: 8,
              decoration: InputDecoration(
                labelText: s.text('Template JSON'),
                errorText: _error == null ? null : s.text(_error!),
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.text('Cancel')),
        ),
        TextButton(onPressed: _submit, child: Text(s.text('Import'))),
      ],
    );
  }
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

String? _routineSubtitle(BuildContext context, RoutineListItem item) {
  final s = context.s;
  if (item.isTemplate) {
    return s.text('12-week plan');
  }
  if (item.kind == RoutineKind.dynamicDay ||
      item.kind == RoutineKind.customPattern) {
    return s.routineKind(item.kind);
  }
  return null;
}

class _CurrentRoutineCard extends StatelessWidget {
  const _CurrentRoutineCard({required this.item, required this.onDelete});

  final RoutineListItem item;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = context.s;
    final subtitle = _routineSubtitle(context, item);
    return Material(
      color: scheme.primaryContainer,
      borderRadius: BorderRadius.circular(AppRadius.hero),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/routines/${item.id}'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 8, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  InfoPill(s.text('Current'), tone: PillTone.primary),
                  const Spacer(),
                  IconButton(
                    onPressed: null,
                    style: IconButton.styleFrom(
                      disabledForegroundColor: scheme.primary,
                    ),
                    icon: const Icon(Icons.star),
                  ),
                  IconButton(
                    tooltip: s.text('Delete routine'),
                    color: scheme.onPrimaryContainer,
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onPrimaryContainer.withValues(
                            alpha: 0.8,
                          ),
                        ),
                      ),
                    if (item.isTemplate) _TemplateProgress(routineId: item.id),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Week of the plan and how many of its sessions are logged.
class _TemplateProgress extends ConsumerWidget {
  const _TemplateProgress({required this.routineId});

  final int routineId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = ref.watch(planDaysProvider(routineId)).value;
    final anchor = ref
        .watch(routineDetailsProvider(routineId))
        .value
        ?.anchorMonday;
    if (days == null || anchor == null) {
      return const SizedBox.shrink();
    }
    final sessions = days.where((day) => !day.isRest).toList();
    final logged = sessions.where((day) => day.logged).length;
    final today = dateOnly(ref.watch(clockProvider)());
    final week = templateWeekOf(anchor, today);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final style = theme.textTheme.labelMedium?.copyWith(
      color: scheme.onPrimaryContainer.withValues(alpha: 0.85),
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final s = context.s;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: sessions.isEmpty ? 0 : logged / sessions.length,
              minHeight: 8,
              color: scheme.primary,
              backgroundColor: scheme.surface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (week != null)
                Expanded(
                  child: Text(
                    s.weekOf(week, templateWeeks),
                    style: style,
                    overflow: TextOverflow.ellipsis,
                  ),
                )
              else
                const Spacer(),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  s.sessionsOf(logged, sessions.length),
                  style: style,
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoutineCard extends StatelessWidget {
  const _RoutineCard({
    required this.item,
    required this.onMakeCurrent,
    required this.onDelete,
  });

  final RoutineListItem item;
  final VoidCallback onMakeCurrent;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = context.s;
    final subtitle = _routineSubtitle(context, item);
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        onTap: () => context.push('/routines/${item.id}'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 6, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: s.text('Make current'),
                onPressed: onMakeCurrent,
                icon: const Icon(Icons.star_border),
              ),
              IconButton(
                tooltip: s.text('Delete routine'),
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
