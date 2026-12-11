import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/records.dart';
import 'package:gym_app/domain/stats.dart';

void main() {
  final monday = DateTime(2026, 12, 7);
  final thursday = DateTime(2026, 12, 10);

  LiftSet lift(
    DateTime day,
    double kg,
    int reps, {
    bool warmup = false,
    int index = 0,
    int routine = 1,
  }) => LiftSet(
    day: day,
    weightKg: kg,
    reps: reps,
    warmup: warmup,
    setIndex: index,
    routineId: routine,
  );

  test('Epley estimates up to 10 reps', () {
    expect(epley(100, 1), 100);
    expect(epley(100, 5), closeTo(116.67, 0.01));
    expect(epley(100, 10), closeTo(133.33, 0.01));
    expect(epley(100, 11), isNull);
    expect(epley(0, 5), isNull);
  });

  test('records skip warm-ups and keep the best per rep count', () {
    final records = recordsOf([
      lift(monday, 140, 5, warmup: true),
      lift(monday, 100, 5, index: 1),
      lift(monday, 105, 1, index: 2),
      lift(thursday, 85, 8),
    ]);
    expect(records.heaviest, 105);
    expect(records.estimatedMax, closeTo(116.67, 0.01));
    expect(records.bestSet!.volume, 680);
    expect(records.bestByReps, {1: 105, 3: 100, 5: 100, 8: 85});
    expect(records.sessions, 2);
  });

  test('a tie is not a record and only the first beating set counts', () {
    final sets = [
      lift(monday, 97.5, 5),
      lift(thursday, 97.5, 5),
      lift(thursday, 100, 5, index: 1),
      lift(thursday, 100, 5, index: 2),
    ];
    final today = recordsOnDay(sets, thursday);
    expect(today.keys, [1]);
    expect(
      today[1]!.map((broken) => broken.kind),
      contains(RecordKind.heaviest),
    );
  });

  test('a first set ever and warm-ups are not records', () {
    expect(recordsOnDay([lift(monday, 100, 5)], monday), isEmpty);
    expect(
      recordsOnDay([
        lift(monday, 60, 5),
        lift(thursday, 200, 5, warmup: true),
      ], thursday),
      isEmpty,
    );
  });

  test('records count sets from every routine', () {
    final sets = [
      lift(monday, 100, 5, routine: 2),
      lift(thursday, 100, 5, routine: 1),
    ];
    expect(recordsOnDay(sets, thursday, routineId: 1), isEmpty);
    final more = [...sets, lift(thursday, 102.5, 5, routine: 1, index: 1)];
    expect(recordsOnDay(more, thursday, routineId: 1).keys, [1]);
    expect(recordsOnDay(more, thursday, routineId: 2), isEmpty);
  });

  test('session timing comes from stamps or set times', () {
    final start = DateTime(2026, 12, 11, 18, 2);
    final sets = [
      start.add(const Duration(minutes: 2)),
      start.add(const Duration(minutes: 4)),
      start.add(const Duration(minutes: 7)),
    ];
    final train = SessionTiming.of(
      startedAt: start,
      finishedAt: start.add(const Duration(minutes: 52)),
      completed: sets,
    );
    expect(train.duration, const Duration(minutes: 52));
    expect(train.averageRest, const Duration(minutes: 2, seconds: 30));

    final manual = SessionTiming.of(completed: sets);
    expect(manual.duration, const Duration(minutes: 5));

    final old = SessionTiming.of(completed: const []);
    expect(old.duration, isNull);
    expect(old.averageRest, isNull);
  });

  test('comparisons look at the top weight, then reps', () {
    final today = [
      (Exercise.squat, lift(thursday, 100, 5)),
      (Exercise.benchPress, lift(thursday, 60, 6)),
      (Exercise.barbellRow, lift(thursday, 50, 5)),
      (Exercise.deadlift, lift(thursday, 100, 5)),
    ];
    final before = [
      (Exercise.squat, lift(monday, 97.5, 5)),
      (Exercise.benchPress, lift(monday, 60, 5)),
      (Exercise.barbellRow, lift(monday, 50, 5)),
    ];
    final result = {
      for (final c in compareExercises(today, before)) c.exercise: c,
    };
    expect(result[Exercise.squat]!.trend, Trend.up);
    expect(result[Exercise.squat]!.deltaKg, 2.5);
    expect(result[Exercise.benchPress]!.deltaReps, 1);
    expect(result[Exercise.barbellRow]!.trend, Trend.same);
    expect(result[Exercise.deadlift]!.trend, Trend.first);
  });
}
