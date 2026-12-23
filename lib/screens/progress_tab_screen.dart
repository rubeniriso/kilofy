import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/screens/body_weight_screen.dart';
import 'package:gym_app/screens/progress_screen.dart';
import 'package:gym_app/screens/stats_tabs.dart';
import 'package:gym_app/widgets/activity_calendar.dart';
import 'package:gym_app/widgets/database_view.dart';
import 'package:gym_app/widgets/screen_bar.dart';

/// How training goes: the lifts, the records, the volume and the calendar.
/// As a tab it follows the current routine; opened from a routine, that one.
class ProgressTabScreen extends ConsumerStatefulWidget {
  const ProgressTabScreen({
    super.key,
    this.routineId,
    this.initialCalendar = false,
  });

  /// Null is the Progress tab, with the current routine.
  final int? routineId;
  final bool initialCalendar;

  @override
  ConsumerState<ProgressTabScreen> createState() => _ProgressTabScreenState();
}

class _ProgressTabScreenState extends ConsumerState<ProgressTabScreen> {
  /// 0 charts, 1 records, 2 volume, 3 calendar, 4 body
  /// weight.
  late var _view = widget.initialCalendar ? 3 : 0;

  @override
  void didUpdateWidget(ProgressTabScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCalendar && !oldWidget.initialCalendar) {
      _view = 3;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.routineId == null) TabHeading(s.text('Progress')),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: SegmentedButton<int>(
            showSelectedIcon: false,
            style: const ButtonStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 4),
              ),
            ),
            segments: [
              for (final (index, label) in const [
                (0, 'Charts'),
                (1, 'Records'),
                (2, 'Volume'),
                (3, 'Calendar'),
                (4, 'Body weight'),
              ])
                ButtonSegment(
                  value: index,
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      s.text(label),
                      key: Key('progress-view-$index'),
                      maxLines: 1,
                    ),
                  ),
                ),
            ],
            selected: {_view},
            onSelectionChanged: (selection) =>
                setState(() => _view = selection.first),
          ),
        ),
        Expanded(
          child: switch (_view) {
            1 => const RecordsTab(),
            2 => const VolumeTab(),
            4 => const BodyWeightScreen(),
            _ => _ofRoutine(
              (id) => _view == 3
                  ? ActivityCalendar(routineId: id)
                  : ProgressScreen(routineId: id),
            ),
          },
        ),
      ],
    );
  }

  Widget _ofRoutine(Widget Function(int routineId) builder) {
    if (widget.routineId case final id?) {
      return builder(id);
    }
    return DatabaseView(
      value: ref.watch(routinesProvider),
      builder: (context, routines) {
        final current = routines.where((item) => item.isCurrent).firstOrNull;
        if (current == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                context.s.text('No current routine.'),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return KeyedSubtree(
          key: ValueKey(current.id),
          child: builder(current.id),
        );
      },
    );
  }
}
