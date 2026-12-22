import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/progression.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/l10n/home_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/theme.dart';
import 'package:gym_app/widgets/calendar_drag.dart';
import 'package:gym_app/widgets/home_summary.dart';
import 'package:gym_app/widgets/prescription_lines.dart';
import 'package:gym_app/widgets/ui.dart';

/// Monday to Sunday around today, with the workout planned on each day.
final homeWeekProvider = FutureProvider.family<List<PlanDay>, int>((
  ref,
  routineId,
) async {
  ref.watch(dataRevisionProvider);
  final repository = await ref.watch(repositoryProvider.future);
  final now = ref.watch(clockProvider)();
  final today = dateOnly(now);
  final monday = addCalendarDays(today, DateTime.monday - today.weekday);
  return repository.planWeek(routineId, monday, now);
});

bool _hasWorkout(PlanDay day) =>
    day.logged ||
    (!day.isRest && (day.workoutName != null || day.needsWorkout));

/// The week at a glance: which workout each day holds, which are done and
/// how many are left. Tapping a day shows it below; dragging it with a long
/// press moves its workout.
class HomeWeek extends ConsumerWidget {
  const HomeWeek({
    super.key,
    required this.routineId,
    required this.routineName,
    this.selected,
    this.missed = const [],
    this.fixedDays = true,
    required this.onSelect,
  });

  final int routineId;
  final String routineName;

  /// Day shown below. Null means today.
  final DateTime? selected;
  final List<MissedWorkout> missed;

  /// Off for a dynamic routine: its days hold no planned workout, so there
  /// is no total to count towards.
  final bool fixedDays;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final theme = Theme.of(context);
    final week = ref.watch(homeWeekProvider(routineId)).value ?? const [];
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final done = week.where((day) => day.logged).length;
    final planned = week.where(_hasWorkout).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (week.length == 7) ...[
          LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth - 6 * _gap) / 7;
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var index = 0; index < 7; index++) ...[
                      if (index > 0) const SizedBox(width: _gap),
                      Expanded(child: _cell(s, week[index], index, width)),
                    ],
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 8),
        ],
        // Wraps when the text is large.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          children: [
            Text(
              routineName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(height: 1.43),
            ),
            if (week.isNotEmpty)
              Text(
                fixedDays ? s.weekDone(done, planned) : s.weekDoneOpen(done),
                key: const Key('week-done'),
                style: muted,
              ),
          ],
        ),
      ],
    );
  }

  static const _gap = 5.0;

  /// A day of the strip. A long press drags its workout to another day of
  /// this week, as in the calendars.
  Widget _cell(AppStrings s, PlanDay day, int index, double width) {
    final date = dateOnly(day.date);
    final pick = selected == null ? null : dateOnly(selected!);
    final cell = _DayCell(
      key: Key('week-day-$index'),
      day: day,
      initial: s.weekdayInitials[index],
      planned: fixedDays && _hasWorkout(day),
      missed: missed.any((workout) => dateOnly(workout.date) == date),
      selected: pick == null ? day.isToday : date == pick,
      onTap: () => onSelect(date),
    );
    if (!fixedDays) {
      return cell;
    }
    return DraggableDayCell(
      routineId: routineId,
      day: day,
      radius: AppRadius.tile,
      width: width,
      child: cell,
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    super.key,
    required this.day,
    required this.initial,
    required this.planned,
    required this.missed,
    required this.selected,
    required this.onTap,
  });

  final PlanDay day;
  final String initial;
  final bool planned;
  final bool missed;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = selected ? scheme.onPrimary : scheme.onSurface;
    final muted = selected
        ? scheme.onPrimary
        : missed
        ? scheme.error
        : scheme.onSurfaceVariant;
    final small = theme.textTheme.labelSmall?.copyWith(
      color: muted,
      letterSpacing: 0,
    );
    final name = day.workoutName;
    final label = !planned
        ? '–'
        : name == null
        ? '?'
        : shortWorkoutLabel(s.workoutName(name));
    return Semantics(
      selected: selected,
      child: Material(
        color: selected
            ? scheme.primary
            : planned || day.logged
            ? scheme.surfaceContainerLowest
            : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.tile),
          side: day.isToday
              ? BorderSide(color: scheme.primary, width: 2)
              : missed
              ? BorderSide(color: scheme.error)
              : planned || day.logged
              ? BorderSide(color: scheme.outlineVariant)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 7),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(initial, style: small, maxLines: 1),
                Text(
                  '${day.date.day}',
                  maxLines: 1,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: foreground,
                    height: 1.3,
                  ),
                ),
                if (day.logged)
                  Icon(
                    Icons.check,
                    size: 16,
                    semanticLabel: s.text('Logged'),
                    color: selected ? scheme.onPrimary : positiveColor(context),
                  )
                else
                  Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: small,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A workout name cut to what tells it apart in a narrow day cell: "Torso A"
/// is "Torso", "Workout A" is "A" and "Press day" is "Press".
String shortWorkoutLabel(String name) {
  const generic = {'workout', 'entreno', 'entrenamiento', 'day', 'día', 'dia'};
  const fillers = {'de', 'del', 'the'};
  final words = name.trim().split(RegExp(r'\s+'));
  final telling = [
    for (final word in words)
      if (!generic.contains(word.toLowerCase()) &&
          !fillers.contains(word.toLowerCase()))
        word,
  ];
  if (telling.isEmpty) {
    return name.trim();
  }
  // "Day 1" fits and says more than "1".
  if (telling.first.length <= 2 && name.trim().length <= 6) {
    return name.trim();
  }
  // "Press de banca" is "Banca": press alone fits half of the lifts.
  final word = telling.length > 1 && telling.first.toLowerCase() == 'press'
      ? telling[1]
      : telling.first;
  return word[0].toUpperCase() + word.substring(1);
}

/// The light panel inside the Home hero that holds its rows.
class HeroPanel extends StatelessWidget {
  const HeroPanel({super.key, required this.children, this.divided = true});

  final List<Widget> children;
  final bool divided;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: scheme.onSurface),
        child: IconTheme.merge(
          data: IconThemeData(color: scheme.onSurfaceVariant),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 0; index < children.length; index++) ...[
                if (divided && index > 0)
                  const Divider(height: 1, indent: 12, endIndent: 12),
                children[index],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Today's exercises in a [HeroPanel], one line each. A long workout folds
/// after a few so Train stays in sight.
class HomeExerciseList extends StatefulWidget {
  const HomeExerciseList({
    super.key,
    required this.exercises,
    required this.day,
  });

  final List<PrescribedExercise> exercises;
  final DateTime day;

  @override
  State<HomeExerciseList> createState() => _HomeExerciseListState();
}

class _HomeExerciseListState extends State<HomeExerciseList> {
  static const _shown = 5;
  var _all = false;

  @override
  Widget build(BuildContext context) {
    final exercises = widget.exercises;
    // Folding a single row would save nothing.
    final fold = !_all && exercises.length > _shown + 1;
    return HeroPanel(
      children: [
        for (final exercise in exercises.take(fold ? _shown : exercises.length))
          HomeExerciseRow(exercise: exercise, day: widget.day),
        if (fold)
          TextButton(
            key: const Key('home-more-exercises'),
            onPressed: () => setState(() => _all = true),
            child: Text(context.s.moreExercises(exercises.length - _shown)),
          ),
      ],
    );
  }
}

/// One exercise of today: name, sets and weight. Tapping it opens the full
/// prescription and what was done last time.
class HomeExerciseRow extends StatefulWidget {
  const HomeExerciseRow({super.key, required this.exercise, required this.day});

  final PrescribedExercise exercise;
  final DateTime day;

  @override
  State<HomeExerciseRow> createState() => _HomeExerciseRowState();
}

class _HomeExerciseRowState extends State<HomeExerciseRow> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final exercise = widget.exercise;
    final strength = exercise.exercise.kind == ExerciseKind.strength;
    final kg = exercise.weightKg;
    final before = exercise.previousKg;
    final change = kg == null || before == null ? 0.0 : roundKg(kg - before);
    final good = positiveColor(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return InkWell(
      key: Key('home-exercise-${exercise.exercise.storageKey}'),
      onTap: () => setState(() => _open = !_open),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.exerciseName(exercise.exercise),
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w500,
                            height: 1.25,
                          ),
                        ),
                        if (strength)
                          Text(s.setsByReps(exercise), style: muted)
                        else if (!_open)
                          DefaultTextStyle.merge(
                            style: muted,
                            child: PrescriptionLines(exercise: exercise),
                          ),
                      ],
                    ),
                  ),
                  if (strength) ...[
                    const SizedBox(width: 8),
                    if (exercise.adjusted)
                      Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: Icon(
                          Icons.tune,
                          size: 16,
                          color: scheme.tertiary,
                          semanticLabel: s.text('Adjusted'),
                        ),
                      ),
                    if (change != 0)
                      Icon(
                        change > 0 ? Icons.arrow_upward : Icons.arrow_downward,
                        size: 16,
                        color: change > 0 ? good : scheme.tertiary,
                        semanticLabel:
                            '${change > 0 ? '+' : '−'}'
                            '${s.weightWithUnit(change.abs())}',
                      ),
                    Text(
                      s.loadText(exercise),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: change > 0 ? good : null,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ],
              ),
              if (_open) ...[
                const SizedBox(height: 4),
                DefaultTextStyle.merge(
                  style: muted,
                  child: PrescriptionLines(exercise: exercise),
                ),
                PreviousSetsLine(exercise: exercise, day: widget.day),
                const SizedBox(height: 4),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// What comes after today: the day, the workout and how long it takes. Opens
/// that day.
class NextWorkoutCard extends ConsumerWidget {
  const NextWorkoutCard({
    super.key,
    required this.routineId,
    required this.day,
    required this.next,
    this.below,
  });

  final int routineId;

  /// Today.
  final DateTime day;
  final MissedWorkout next;

  /// An action on it, such as doing it today.
  final Widget? below;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final theme = Theme.of(context);
    final iso = formatIsoDate(next.date);
    final view = ref.watch(dayProvider((routineId: routineId, iso: iso))).value;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Card(
      key: const Key('next-workout'),
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => context.push('/routines/$routineId/days/$iso'),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.nextOn(next.date, day), style: muted),
                        Text(
                          next.workoutName == null
                              ? s.text('Workout')
                              : s.workoutName(next.workoutName!),
                          style: theme.textTheme.titleMedium,
                        ),
                        if (view is TodayWorkout)
                          Text(s.workoutSize(view.exercises), style: muted),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          ),
          if (below != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
              child: below,
            ),
        ],
      ),
    );
  }
}

/// The next workout in the hero of a rest day, with its exercises.
class RestDayHero extends ConsumerWidget {
  const RestDayHero({
    super.key,
    required this.routineId,
    required this.day,
    required this.next,
    required this.action,
  });

  final int routineId;
  final DateTime day;
  final MissedWorkout next;
  final Widget action;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final theme = Theme.of(context);
    final color = theme.colorScheme.onPrimaryContainer;
    final view = ref
        .watch(
          dayProvider((routineId: routineId, iso: formatIsoDate(next.date))),
        )
        .value;
    return HeroCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.nextOn(next.date, day)),
          Text(
            next.workoutName == null
                ? s.text('Workout')
                : s.workoutName(next.workoutName!),
            style: theme.textTheme.titleLarge?.copyWith(color: color),
          ),
          if (view is TodayWorkout) ...[
            Text(s.workoutSize(view.exercises)),
            const SizedBox(height: 12),
            HomeExerciseList(exercises: view.exercises, day: next.date),
          ],
          const SizedBox(height: 8),
          action,
        ],
      ),
    );
  }
}

/// Shortcuts to the parts of the current routine people open most.
class HomeShortcuts extends StatelessWidget {
  const HomeShortcuts({super.key, required this.routineId});

  final int routineId;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Row(
      children: [
        for (final (index, (icon, label, path)) in [
          (Icons.calendar_month_outlined, 'Plan', '/routines/$routineId?tab=2'),
          (Icons.show_chart, 'Progress', '/routines/$routineId?tab=1'),
          (Icons.fitness_center, 'Exercises', '/exercises'),
        ].indexed) ...[
          if (index > 0) const SizedBox(width: 8),
          Expanded(
            child: FilledButton.tonal(
              key: Key('home-go-${label.toLowerCase()}'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 48),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                backgroundColor: Theme.of(context)
                    .colorScheme
                    .surfaceContainerHigh,
                foregroundColor: Theme.of(context).colorScheme.onSurface,
                textStyle: Theme.of(context).textTheme.labelLarge,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () => context.push(path),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: [
                    Icon(icon, size: 18),
                    const SizedBox(width: 6),
                    Text(s.text(label)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
