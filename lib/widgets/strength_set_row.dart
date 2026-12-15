import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/progression.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/domain/units.dart';
import 'package:gym_app/widgets/bottom_sheet.dart';
import 'package:gym_app/widgets/load_mode.dart';
import 'package:gym_app/widgets/plate_view.dart';
import 'package:gym_app/widgets/record_badge.dart';
import 'package:gym_app/widgets/rep_range.dart';
import 'package:gym_app/theme.dart';

/// The set the lifter just finished, with edit and done controls.
class StrengthSetRow extends StatelessWidget {
  const StrengthSetRow({
    super.key,
    required this.exerciseKey,
    required this.setIndex,
    required this.label,
    required this.placeholder,
    required this.done,
    required this.onEdit,
    required this.onToggle,
    this.caption,
    this.suggested,
    this.warmup = false,
    this.onWarmup,
    this.record = false,
    this.range,
    this.reps,
  });

  /// The set beat a personal record.
  final bool record;

  /// The rep range the set aims at, and the [reps] it took. A bar beside
  /// [label] shows where they landed.
  final RepRange? range;
  final int? reps;

  /// Whether the set is a warm-up. With [onWarmup] a button turns it into
  /// one, or back into a work set.
  final bool warmup;
  final VoidCallback? onWarmup;

  final String exerciseKey;
  final int setIndex;
  final String label;
  final bool placeholder;
  final bool done;
  final VoidCallback onEdit;
  final VoidCallback onToggle;

  /// Small line above [label], such as the exercise and set number.
  final String? caption;

  /// What progression suggested, shown when the user changed it.
  final String? suggested;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = context.s;
    return Material(
      color: scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 10, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (caption != null)
                    Text(
                      caption!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          label,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: placeholder ? scheme.onSurfaceVariant : null,
                          ),
                        ),
                      ),
                      if (range != null) ...[
                        const SizedBox(width: 10),
                        RepRangeBar(
                          key: Key('range-bar-$exerciseKey-$setIndex'),
                          range: range!,
                          reps: done || !placeholder ? reps : null,
                        ),
                      ],
                      if (record) ...[
                        const SizedBox(width: 8),
                        const RecordBadge(),
                      ],
                    ],
                  ),
                  if (suggested != null)
                    Row(
                      key: Key('override-$exerciseKey-$setIndex'),
                      children: [
                        Icon(Icons.tune, size: 14, color: scheme.tertiary),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            s.suggestedValue(suggested!),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.tertiary,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            if (onWarmup != null)
              IconButton(
                key: const Key('autopilot-mark-warmup'),
                tooltip: s.text('Warm-up set'),
                isSelected: warmup,
                onPressed: onWarmup,
                style: IconButton.styleFrom(
                  backgroundColor: warmup
                      ? WarmupPalette.background(theme.brightness)
                      : null,
                ),
                color: WarmupPalette.border(theme.brightness),
                icon: const Icon(Icons.local_fire_department_outlined),
                selectedIcon: const Icon(Icons.local_fire_department),
              ),
            IconButton(
              key: Key('edit-set-$exerciseKey-$setIndex'),
              tooltip: s.text('Edit set'),
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
            const SizedBox(width: 4),
            IconButton(
              key: Key('set-$exerciseKey-$setIndex'),
              tooltip: s.text('Set done'),
              isSelected: done,
              onPressed: onToggle,
              style: IconButton.styleFrom(
                fixedSize: const Size(48, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                backgroundColor: done ? scheme.primary : null,
                foregroundColor: done ? scheme.onPrimary : scheme.primary,
                side: done ? null : BorderSide(color: scheme.outline),
              ),
              icon: const Icon(Icons.check),
            ),
          ],
        ),
      ),
    );
  }
}

/// Up to five set buttons per row, each the same width.
class SetPillGrid extends StatelessWidget {
  const SetPillGrid({
    super.key,
    required this.children,
    this.onMove,
    this.onEdit,
  });

  final List<Widget> children;

  /// With it, a long press picks a pill up and dropping it on another moves
  /// it there. Releasing it without a move calls [onEdit] instead, so the
  /// pills should leave the long press to the grid.
  final void Function(int from, int to)? onMove;
  final void Function(int index)? onEdit;

  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      return const SizedBox.shrink();
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = children.length.clamp(1, 5);
        final width = (constraints.maxWidth - _gap * (columns - 1)) / columns;
        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [
            for (var index = 0; index < children.length; index++)
              SizedBox(
                width: width,
                child: onMove == null
                    ? children[index]
                    : _movable(context, index, width),
              ),
          ],
        );
      },
    );
  }
}

extension on SetPillGrid {
  Widget _movable(BuildContext context, int index, double width) {
    final child = children[index];
    return DragTarget<int>(
      key: Key('set-slot-$index'),
      onWillAcceptWithDetails: (details) => details.data != index,
      onAcceptWithDetails: (details) => onMove!(details.data, index),
      builder: (context, candidates, rejected) {
        final pill = LongPressDraggable<int>(
          data: index,
          hapticFeedbackOnStart: true,
          feedback: SizedBox(
            width: width,
            child: Material(
              elevation: 6,
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              child: child,
            ),
          ),
          childWhenDragging: Opacity(opacity: 0.3, child: child),
          onDragEnd: (details) {
            if (!details.wasAccepted) {
              onEdit?.call(index);
            }
          },
          child: child,
        );
        if (candidates.isEmpty) {
          return pill;
        }
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary,
              width: 2,
            ),
          ),
          child: pill,
        );
      },
    );
  }
}

/// One planned set: reps on top, kilograms below. Tap marks it done,
/// long-press edits it.
class SetPill extends StatelessWidget {
  const SetPill({
    super.key,
    required this.setIndex,
    required this.kg,
    required this.reps,
    required this.targetReps,
    required this.placeholder,
    required this.done,
    required this.onEdit,
    required this.onToggle,
    this.warmup = false,
    this.drop = false,
    this.overridden = false,
    this.record = false,
    this.exercise,
    this.range,
    this.editOnLongPress = true,
  });

  /// False when a [SetPillGrid] with onMove handles the long press.
  final bool editOnLongPress;

  /// The rep range the set aims at. A bar shows where the reps landed, and
  /// an open set shows the whole range.
  final RepRange? range;

  /// Changes how [kg] and [reps] read for bodyweight and timed lifts.
  final Exercise? exercise;

  /// The set beat a personal record. A trophy marks it.
  final bool record;

  final int setIndex;

  /// Warm-ups wear their own colour and are never short.
  final bool warmup;

  /// A drop set: marked with a "D".
  final bool drop;
  final double kg;
  final int reps;
  final int targetReps;
  final bool placeholder;
  final bool done;
  final VoidCallback onEdit;
  final VoidCallback onToggle;

  /// The user changed the suggested weight or reps. A dot marks it.
  final bool overridden;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final short = !warmup && !drop && done && reps < targetReps;
    final brightness = theme.brightness;
    final (Color? background, Color foreground) = switch ((done, short)) {
      _ when warmup && done => (
        WarmupPalette.border(brightness),
        dark ? Colors.black : Colors.white,
      ),
      _ when warmup => (
        WarmupPalette.background(brightness),
        WarmupPalette.foreground(brightness),
      ),
      (true, true) =>
        dark
            ? (const Color(0xFF5C2A12), const Color(0xFFFFDBCB))
            : (const Color(0xFFFFDBCB), const Color(0xFF5C1A00)),
      (true, false) => (scheme.primary, scheme.onPrimary),
      _ => (null, placeholder ? scheme.onSurfaceVariant : scheme.onSurface),
    };
    final s = context.s;
    final label = strengthSetLabel(
      kg,
      reps,
      repsMax: placeholder ? range?.max : null,
      unit: context.s.unit,
      exercise: exercise,
    );
    return Semantics(
      button: true,
      checked: done,
      label:
          '${s.setNumber(setIndex + 1)}, $label'
          '${overridden ? ', ${s.text('Adjusted')}' : ''}',

      onLongPressHint: s.text('Edit set'),
      excludeSemantics: true,
      child: Material(
        color: background ?? Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: done
              ? BorderSide.none
              : BorderSide(
                  color: warmup
                      ? WarmupPalette.border(brightness)
                      : scheme.outline,
                  width: 1.5,
                ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onToggle,
          onLongPress: editOnLongPress ? onEdit : null,
          child: SizedBox(
            height: range == null ? 60 : 72,
            child: Stack(
              children: [
                if (drop)
                  Positioned(
                    key: Key('drop-badge-$setIndex'),
                    bottom: 4,
                    left: 6,
                    child: Text(
                      s.dropLetter,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                if (record)
                  Positioned(
                    key: Key('record-$setIndex'),
                    top: 4,
                    left: 4,
                    child: Icon(
                      Icons.emoji_events,
                      size: 14,
                      color: done
                          ? foreground
                          : RecordPalette.foreground(brightness),
                    ),
                  ),
                if (overridden)
                  Positioned(
                    key: Key('override-dot-$setIndex'),
                    top: 6,
                    right: 6,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: done ? foreground : scheme.tertiary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        placeholder && range != null ? '$range' : '$reps',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: foreground,
                          fontWeight: done ? FontWeight.w700 : FontWeight.w500,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        exercise?.timed ?? false
                            ? 's'
                            : exercise?.isBodyweight ?? false
                            ? (kg == 0
                                  ? '—'
                                  : (kg > 0 ? '+' : '−') +
                                        context.s.weight(kg.abs()))
                            : context.s.weight(kg),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: foreground.withValues(alpha: 0.85),
                        ),
                      ),
                      if (range != null) ...[
                        const SizedBox(height: 3),
                        RepRangeBar(
                          key: Key('range-bar-$setIndex'),
                          range: range!,
                          reps: done ? reps : null,
                          color: foreground,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What the set editor returns. [applyToFollowing] asks to give the same
/// weight to the sets after this one. [deleted] asks to remove the set.
typedef EditedSet = ({
  double weightKg,
  int reps,
  double? rpe,
  bool applyToFollowing,
  bool deleted,

  /// The lifter asked to turn the set into a warm-up, or back.
  bool toggledWarmup,
});

/// Edits one set in a sheet from the bottom. With [askRpe] it also takes
/// the set's RPE.
Future<EditedSet?> editStrengthSet(
  BuildContext context, {
  required double weightKg,
  required int reps,
  String title = 'Edit set',
  double? rpe,
  bool askRpe = false,
  int following = 0,
  bool canDelete = false,
  bool showPlates = false,
  Exercise? exercise,
  bool? warmup,
}) {
  return showAppBottomSheet<EditedSet>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (context) => _EditSetSheet(
      weightKg: weightKg,
      reps: reps,
      title: title,
      rpe: rpe,
      askRpe: askRpe,
      following: following,
      canDelete: canDelete,
      warmup: warmup,
      showPlates: showPlates,
      bodyweight: exercise?.isBodyweight ?? false,
      timed: exercise?.timed ?? false,
    ),
  );
}

/// Kilograms the − and + buttons of the weight move.

class _EditSetSheet extends StatefulWidget {
  const _EditSetSheet({
    required this.weightKg,
    required this.reps,
    required this.title,
    this.rpe,
    this.askRpe = false,
    this.following = 0,
    this.canDelete = false,
    this.warmup,
    this.showPlates = false,
    this.bodyweight = false,
    this.timed = false,
  });

  /// Whether the set is a warm-up. Non-null shows a button to turn it into
  /// the other kind.
  final bool? warmup;

  /// The weight is ballast or assistance, picked with [LoadModeSelector].
  final bool bodyweight;

  /// Reps are seconds held.
  final bool timed;

  /// Shows a bin button that removes the set, after asking.
  final bool canDelete;

  /// Shows the plates per side for the weight, for barbell lifts.
  final bool showPlates;

  final double weightKg;
  final int reps;
  final String title;
  final double? rpe;
  final bool askRpe;

  /// Sets after this one, still to do, that can take its new weight.
  final int following;

  @override
  State<_EditSetSheet> createState() => _EditSetSheetState();
}

class _EditSetSheetState extends State<_EditSetSheet> {
  late final TextEditingController _weight;
  late final TextEditingController _reps;
  late final TextEditingController _rpe;
  late final WeightUnit _unit;
  late LoadMode _mode;
  String? _error;
  var _applyToFollowing = false;

  @override
  void initState() {
    super.initState();
    _unit = AppStringsScope.read(context).unit;
    _mode = widget.bodyweight
        ? LoadMode.of(widget.weightKg)
        : LoadMode.weighted;
    _weight = TextEditingController(
      text: formatWeight(widget.weightKg.abs(), _unit),
    );
    _reps = TextEditingController(text: '${widget.reps}');
    _rpe = TextEditingController(
      text: widget.rpe == null ? '' : formatKg(widget.rpe!),
    );
  }

  @override
  void dispose() {
    _weight.dispose();
    _reps.dispose();
    _rpe.dispose();
    super.dispose();
  }

  void _stepWeight(int sign) {
    final now = parseWeight(_weight.text, _unit) ?? widget.weightKg.abs();
    final next = now + sign * defaultIncrementKg(_unit);
    setState(() {
      _weight.text = formatWeight(next < 0 ? 0 : next, _unit);
      _error = null;
    });
  }

  void _stepReps(int sign) {
    final now = int.tryParse(_reps.text.trim()) ?? widget.reps;
    final next = now + sign;
    setState(() {
      _reps.text = '${next < 0 ? 0 : next}';
      _error = null;
    });
  }

  void _submit() {
    final typed = _mode == LoadMode.bodyOnly
        ? 0.0
        : parseWeight(_weight.text, _unit);
    final weight = typed == null ? null : typed * _mode.sign;
    final reps = int.tryParse(_reps.text.trim());
    if (weight == null) {
      setState(() => _error = 'Enter a weight.');
      return;
    }
    if (reps == null || reps < 0) {
      setState(() => _error = 'Enter reps for every set.');
      return;
    }
    final rpeText = _rpe.text.trim().replaceAll(',', '.');
    final rpe = rpeText.isEmpty ? null : double.tryParse(rpeText);
    if (widget.askRpe && rpeText.isNotEmpty && !isValidRpe(rpe)) {
      setState(() => _error = 'Enter an RPE from 1 to 10.');
      return;
    }
    Navigator.pop(context, (
      weightKg: weight,
      reps: reps,
      rpe: widget.askRpe ? rpe : widget.rpe,
      applyToFollowing: widget.following > 0 && _applyToFollowing,
      deleted: false,
      toggledWarmup: false,
    ));
  }

  Future<void> _delete() async {
    final s = context.s;
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.text('Delete this set?')),
        content: Text(s.text('It is removed from this session.')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.text('Cancel')),
          ),
          TextButton(
            key: const Key('edit-set-delete-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.text('Delete')),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) {
      return;
    }
    Navigator.pop(context, (
      weightKg: widget.weightKg,
      reps: widget.reps,
      rpe: widget.rpe,
      applyToFollowing: false,
      deleted: true,
      toggledWarmup: false,
    ));
  }

  Widget _stepper({
    required String key,
    required int sign,
    required VoidCallback onPressed,
  }) {
    return IconButton.filledTonal(
      key: Key('edit-set-$key-${sign < 0 ? 'minus' : 'plus'}'),
      onPressed: onPressed,
      icon: Icon(sign < 0 ? Icons.remove : Icons.add),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final bigNumber = theme.textTheme.headlineSmall?.copyWith(
      fontWeight: FontWeight.w600,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.text(widget.title),
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                if (widget.canDelete)
                  IconButton(
                    key: const Key('edit-set-delete'),
                    tooltip: s.text('Delete set'),
                    onPressed: _delete,
                    color: theme.colorScheme.error,
                    icon: const Icon(Icons.delete_outline),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            if (widget.bodyweight) ...[
              LoadModeSelector(
                mode: _mode,
                onChanged: (mode) => setState(() {
                  _mode = mode;
                  _error = null;
                }),
              ),
              const SizedBox(height: 16),
            ],
            if (_mode != LoadMode.bodyOnly)
              Row(
                children: [
                  _stepper(
                    key: 'weight',
                    sign: -1,
                    onPressed: () => _stepWeight(-1),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _weight,
                      textAlign: TextAlign.center,
                      style: bigNumber,
                      decoration: InputDecoration(
                        labelText: !widget.bodyweight
                            ? s.weightFieldLabel
                            : _mode == LoadMode.assisted
                            ? s.loadFieldLabel('Assistance')
                            : s.loadFieldLabel('Ballast'),
                        errorText: _error == null ? null : s.text(_error!),
                        border: const OutlineInputBorder(),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  _stepper(
                    key: 'weight',
                    sign: 1,
                    onPressed: () => _stepWeight(1),
                  ),
                ],
              ),
            if (_mode != LoadMode.bodyOnly) const SizedBox(height: 16),
            Row(
              children: [
                _stepper(key: 'reps', sign: -1, onPressed: () => _stepReps(-1)),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _reps,
                    textAlign: TextAlign.center,
                    style: bigNumber,
                    decoration: InputDecoration(
                      labelText: s.text(widget.timed ? 'Seconds' : 'Reps'),
                      errorText: _mode == LoadMode.bodyOnly && _error != null
                          ? s.text(_error!)
                          : null,
                      border: const OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
                const SizedBox(width: 12),
                _stepper(key: 'reps', sign: 1, onPressed: () => _stepReps(1)),
              ],
            ),
            if (widget.askRpe) ...[
              const SizedBox(height: 16),
              TextField(
                key: const Key('edit-set-rpe'),
                controller: _rpe,
                decoration: InputDecoration(
                  labelText: 'RPE',
                  helperText: s.text('Optional, 1 to 10'),
                  border: const OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
              ),
            ],
            if (widget.following > 0) ...[
              const SizedBox(height: 8),
              SwitchListTile(
                key: const Key('edit-set-apply-following'),
                contentPadding: EdgeInsets.zero,
                title: Text(s.applyWeightToFollowing(widget.following)),
                value: _applyToFollowing,
                onChanged: (value) => setState(() => _applyToFollowing = value),
              ),
            ],
            const SizedBox(height: 24),
            if (widget.showPlates)
              ValueListenableBuilder(
                valueListenable: _weight,
                builder: (context, value, _) {
                  final kg = parseWeight(value.text, _unit);
                  return kg == null
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GymPlateView(targetKg: kg),
                        );
                },
              ),
            if (widget.warmup != null) ...[
              OutlinedButton.icon(
                key: const Key('edit-set-warmup'),
                onPressed: () => Navigator.pop(context, (
                  weightKg: widget.weightKg,
                  reps: widget.reps,
                  rpe: widget.rpe,
                  applyToFollowing: false,
                  deleted: false,
                  toggledWarmup: true,
                )),
                icon: const Icon(Icons.local_fire_department_outlined),
                label: Text(
                  s.text(
                    widget.warmup! ? 'Make it a work set' : 'Make it a warm-up',
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            FilledButton(
              key: const Key('edit-set-save'),
              onPressed: _submit,
              child: Text(s.text('Save')),
            ),
          ],
        ),
      ),
    );
  }
}

String strengthSetLabel(
  double weightKg,
  int reps, {
  int? repsMax,
  WeightUnit unit = WeightUnit.kg,
  Exercise? exercise,
}) {
  final count = repsLabel(reps, repsMax);
  if (exercise != null && exercise.timed) {
    return '$count s';
  }
  if (exercise != null && exercise.isBodyweight) {
    if (weightKg == 0) {
      return '$count reps';
    }
    final sign = weightKg > 0 ? '+' : '−';
    return '$sign${formatWeight(weightKg.abs(), unit)} ${unit.label} × $count';
  }
  return '${formatWeight(weightKg, unit)} ${unit.label} × $count';
}
