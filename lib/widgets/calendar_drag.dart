import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/skip_today.dart';

/// Whether the workout of [from] can be dropped on [to] in a calendar.
///
/// A planned workout goes to any day without a log, past ones too. A logged
/// workout goes to a day up to [today] without a log, for a workout logged
/// on the wrong day.
bool canDropDay(PlanDay from, PlanDay to, DateTime today) {
  if (from.date == to.date || to.logged || to.needsWorkout) {
    return false;
  }
  if (from.logged) {
    return !to.date.isAfter(today);
  }
  return true;
}

/// Moves the workout of [from] onto [to]: onto rest it moves, onto another
/// workout they swap. Only those two dates change, with undo.
Future<void> dropDay(
  WidgetRef ref,
  ScaffoldMessengerState messenger,
  AppStrings s, {
  required int routineId,
  required PlanDay from,
  required PlanDay to,
}) async {
  if (!from.logged) {
    await adjustDays(
      ref,
      messenger,
      message: s.movedTo(to.date),
      undoLabel: s.text('Undo'),
      action: (repository) => to.isRest
          ? repository.moveWorkoutTo(
              routineId: routineId,
              from: from.date,
              to: to.date,
            )
          : repository.rearrangeDays(
              routineId: routineId,
              days: [from.date, to.date],
              sources: [to.date, from.date],
            ),
    );
    return;
  }
  final container = ProviderScope.containerOf(ref.context, listen: false);
  final LoggedMove move;
  try {
    move = await ref.mutate(
      (repository) => repository.moveLoggedDay(
        routineId: routineId,
        from: from.date,
        to: to.date,
        now: ref.read(clockProvider)(),
      ),
    );
  } on ArgumentError catch (error) {
    messenger.showSnackBar(SnackBar(content: Text('${error.message}')));
    return;
  }
  messenger.clearSnackBars();
  messenger.showSnackBar(
    SnackBar(
      content: Text(s.movedTo(to.date)),
      persist: false,
      action: SnackBarAction(
        label: s.text('Undo'),
        onPressed: () =>
            container.mutate((repository) => repository.undoLoggedMove(move)),
      ),
    ),
  );
}

/// A calendar cell whose workout is dragged with a long press, and that
/// takes another day's workout when [canDropDay] allows it.
class DraggableDayCell extends ConsumerWidget {
  const DraggableDayCell({
    super.key,
    required this.routineId,
    required this.day,
    required this.child,
    this.radius = 8,
    this.width,
  });

  final int routineId;
  final PlanDay day;
  final Widget child;
  final double radius;

  /// Width of the cell while dragged. Null measures it, which can't be done
  /// inside an [IntrinsicHeight].
  final double? width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = dateOnly(ref.watch(clockProvider)());
    final iso = formatIsoDate(day.date);
    final takes = !day.logged && !day.needsWorkout;
    final drags = !day.isRest && !day.needsWorkout;
    if (!takes && !drags) {
      return child;
    }
    Widget body(Widget cell) {
      if (!drags) {
        return cell;
      }
      Widget draggable(double width, double? height) =>
          LongPressDraggable<PlanDay>(
            key: Key('plan-drag-$iso'),
            data: day,
            hapticFeedbackOnStart: true,
            feedback: SizedBox(
              width: width,
              height: height,
              child: Material(
                elevation: 6,
                borderRadius: BorderRadius.circular(radius),
                color: Colors.transparent,
                child: child,
              ),
            ),
            childWhenDragging: Opacity(opacity: 0.3, child: child),
            child: cell,
          );
      if (width case final width?) {
        return draggable(width, null);
      }
      return LayoutBuilder(
        builder: (context, constraints) => draggable(
          constraints.maxWidth,
          // A cell in a list row has no bounded height: keep its own.
          constraints.hasBoundedHeight ? constraints.maxHeight : null,
        ),
      );
    }

    if (!takes) {
      return body(child);
    }
    return DragTarget<PlanDay>(
      onWillAcceptWithDetails: (details) =>
          canDropDay(details.data, day, today),
      onAcceptWithDetails: (details) => dropDay(
        ref,
        ScaffoldMessenger.of(context),
        context.s,
        routineId: routineId,
        from: details.data,
        to: day,
      ),
      builder: (context, candidates, rejected) => body(
        candidates.isEmpty
            ? child
            : DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary,
                    width: 2,
                  ),
                ),
                child: child,
              ),
      ),
    );
  }
}
