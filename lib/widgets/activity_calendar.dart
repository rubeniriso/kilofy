import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/database_view.dart';

class ActivityCalendar extends ConsumerStatefulWidget {
  const ActivityCalendar({super.key, required this.routineId});

  final int routineId;

  @override
  ConsumerState<ActivityCalendar> createState() => _ActivityCalendarState();
}

/// Months reachable before and after the current one.
const _monthsBack = 120;
const _monthsAhead = 24;

class _ActivityCalendarState extends ConsumerState<ActivityCalendar> {
  final _pages = PageController(initialPage: _monthsBack);
  late final DateTime _thisMonth;
  int _page = _monthsBack;
  DateTime? _selected;

  @override
  void initState() {
    super.initState();
    final now = ref.read(clockProvider)();
    _thisMonth = DateTime(now.year, now.month);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  DateTime _monthAt(int page) =>
      DateTime(_thisMonth.year, _thisMonth.month + page - _monthsBack);

  void _goTo(int page) {
    _pages.animateToPage(
      page,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = context.s;
    final month = _monthAt(_page);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                key: const Key('calendar-previous-month'),
                tooltip: s.text('Previous month'),
                onPressed: _page > 0 ? () => _goTo(_page - 1) : null,
                icon: const Icon(Icons.keyboard_arrow_up),
              ),
              Expanded(
                child: Text(
                  s.monthYear(month),
                  key: const Key('calendar-month'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              if (_page != _monthsBack)
                TextButton(
                  key: const Key('calendar-today'),
                  onPressed: () => _goTo(_monthsBack),
                  child: Text(s.text('Today')),
                ),
              IconButton(
                key: const Key('calendar-next-month'),
                tooltip: s.text('Next month'),
                onPressed: _page < _monthsBack + _monthsAhead
                    ? () => _goTo(_page + 1)
                    : null,
                icon: const Icon(Icons.keyboard_arrow_down),
              ),
            ],
          ),
          Expanded(
            child: PageView.builder(
              key: const Key('calendar-months'),
              controller: _pages,
              scrollDirection: Axis.vertical,
              itemCount: _monthsBack + _monthsAhead + 1,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (context, page) => _month(context, _monthAt(page)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _month(BuildContext context, DateTime month) {
    final days = ref.watch(
      activityMonthProvider((
        routineId: widget.routineId,
        year: month.year,
        month: month.month,
      )),
    );
    return DatabaseView(
      value: days,
      builder: (context, items) {
        final inMonth = [
          for (final day in items)
            if (day.date.month == month.month) day,
        ];
        final selected = _selectedDay(inMonth);
        final weeks = <List<ActivityDay>>[];
        for (var index = 0; index < items.length; index += 7) {
          final end = index + 7 > items.length ? items.length : index + 7;
          weeks.add(items.sublist(index, end));
        }
        final theme = Theme.of(context);
        final s = context.s;
        // The month pages scroll vertically, so the month itself does not.
        return ListView(
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            Text(
              selected == null
                  ? s.text('Logged workouts')
                  : _caption(s, selected),
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final label in s.weekdayInitials)
                  Expanded(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            for (final week in weeks)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    for (final day in week)
                      Expanded(
                        child: day.date.month == month.month
                            ? _cell(context, day, selected)
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  ActivityDay? _selectedDay(List<ActivityDay> days) {
    if (days.isEmpty) {
      return null;
    }
    final chosen = _selected;
    if (chosen != null) {
      for (final day in days) {
        if (day.date == chosen) {
          return day;
        }
      }
    }
    for (final day in days) {
      if (day.isToday) {
        return day;
      }
    }
    return null;
  }

  String _caption(AppStrings s, ActivityDay day) {
    final date = s.longDate(day.date);
    if (day.logged && day.workoutName != null) {
      return '$date · ${s.workoutName(day.workoutName!)}';
    }
    if (day.planRest) {
      return '$date · ${s.text('Rest')}';
    }
    if (day.planNeedsWorkout) {
      return '$date · ${s.text('Choose a workout')}';
    }
    if (day.planName != null) {
      return '$date · ${s.workoutName(day.planName!)}';
    }
    return '$date · ${s.text('No workout logged')}';
  }

  Widget _cell(BuildContext context, ActivityDay day, ActivityDay? selected) {
    final scheme = Theme.of(context).colorScheme;
    final isSelected = selected != null && selected.date == day.date;
    final showsPlan = day.showsPlan;
    final labelStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: day.logged ? scheme.onPrimary : scheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.all(2),
      child: Material(
        color: day.logged ? scheme.primary : scheme.surfaceContainerHighest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: day.isToday || isSelected
              ? BorderSide(
                  color: day.logged ? scheme.onPrimary : scheme.primary,
                  width: 2,
                )
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: () => setState(() => _selected = day.date),
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            height: showsPlan ? 40 : 28,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('${day.date.day}', style: labelStyle),
                if (showsPlan)
                  Text(
                    patternCalendarLabel(
                      isRest: day.planRest,
                      needsWorkout: day.planNeedsWorkout,
                      workoutName: day.planName == null
                          ? null
                          : context.s.workoutName(day.planName!),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: labelStyle?.copyWith(fontSize: 10),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
