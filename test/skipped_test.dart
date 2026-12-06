import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/dates.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/skipped.dart';

void main() {
  final monday = DateTime(2026, 11, 2);
  final wednesday = DateTime(2026, 11, 4);
  final friday = DateTime(2026, 11, 6);
  final sunday = DateTime(2026, 11, 8);

  group('schedule date', () {
    test('shifts apply from their first day on', () {
      final shifts = [ScheduleShift(from: friday, days: 2)];
      expect(scheduleDate(wednesday, shifts), wednesday);
      expect(scheduleDate(friday, shifts), wednesday);
      expect(scheduleDate(sunday, shifts), friday);
    });

    test('later shifts add up', () {
      final shifts = [
        ScheduleShift(from: friday, days: 2),
        ScheduleShift(from: DateTime(2026, 11, 10), days: 1),
      ];
      expect(
        scheduleDate(DateTime(2026, 11, 9), shifts),
        DateTime(2026, 11, 7),
      );
      expect(
        scheduleDate(DateTime(2026, 11, 10), shifts),
        DateTime(2026, 11, 7),
      );
    });
  });

  group('missed days', () {
    bool mwf(DateTime day) =>
        day.weekday == DateTime.monday ||
        day.weekday == DateTime.wednesday ||
        day.weekday == DateTime.friday;

    test('nothing is missed before the first session', () {
      expect(missedWindowStart(lastLogged: null, lastAnswer: null), isNull);
      expect(
        missedDays(
          from: null,
          today: friday,
          isTraining: mwf,
          loggedIso: const {},
        ),
        isEmpty,
      );
    });

    test('planned days after the last session without a log are missed', () {
      final from = missedWindowStart(lastLogged: monday, lastAnswer: null);
      expect(
        missedDays(
          from: from,
          today: DateTime(2026, 11, 9),
          isTraining: mwf,
          loggedIso: {formatIsoDate(monday)},
        ),
        [wednesday, friday],
      );
      expect(shiftDaysFor([wednesday, friday], DateTime(2026, 11, 9)), 5);
    });

    test('an answer closes the earlier misses', () {
      final from = missedWindowStart(lastLogged: monday, lastAnswer: friday);
      expect(from, friday);
      expect(
        missedDays(
          from: from,
          today: friday,
          isTraining: mwf,
          loggedIso: const {},
        ),
        isEmpty,
      );
    });
  });

  group('repository', () {
    Future<(GymRepository, int)> started() async {
      final database = AppDatabase.memory();
      addTearDown(database.close);
      final repository = GymRepository(database);
      final id = await repository.createFromTemplate(
        name: 'StrongLifts',
        anchorMonday: monday,
        startWeightsKg: {
          Exercise.squat: 20,
          Exercise.deadlift: 40,
          Exercise.benchPress: 60,
          Exercise.overheadPress: 20,
          Exercise.barbellRow: 30,
        },
      );
      final today = (await repository.loadHome(monday)).today as TodayWorkout;
      await repository.logSession(
        routineId: id,
        loggedOn: monday,
        workoutId: today.workoutId,
        trainingSlotId: today.trainingSlotId,
        lifts: [
          _lift(Exercise.squat, 20),
          _lift(Exercise.benchPress, 60),
          _lift(Exercise.barbellRow, 30),
        ],
      );
      return (repository, id);
    }

    double? bench(TodayWorkout today) => today.exercises
        .singleWhere((exercise) => exercise.exercise == Exercise.benchPress)
        .weightKg;

    test('home lists the skipped Wednesday', () async {
      final (repository, _) = await started();
      expect((await repository.loadHome(wednesday)).missed, isEmpty);
      final home = await repository.loadHome(friday);
      expect(home.missed.map((day) => day.date), [wednesday]);
      expect(home.missed.single.workoutName, 'Workout B');
    });

    test(
      'skip keeps the calendar and progresses from the last session',
      () async {
        final (repository, id) = await started();
        await repository.answerMissedWorkouts(
          routineId: id,
          now: friday,
          choice: SkippedChoice.skip,
        );
        final home = await repository.loadHome(friday);
        expect(home.missed, isEmpty);
        final today = home.today as TodayWorkout;
        expect(today.workoutName, 'Workout A');
        // Monday was 60 kg with +2.5 kg. Wednesday was skipped, so Friday
        // is 62.5 kg, not 65 kg.
        expect(bench(today), 62.5);
        expect(
          ((await repository.loadHome(DateTime(2026, 11, 9))).today
                  as TodayWorkout)
              .workoutName,
          'Workout B',
        );
      },
    );

    test('shift moves the rest of the plan forward', () async {
      final (repository, id) = await started();
      await repository.answerMissedWorkouts(
        routineId: id,
        now: friday,
        choice: SkippedChoice.shift,
      );
      final home = await repository.loadHome(friday);
      expect(home.missed, isEmpty);
      final today = home.today as TodayWorkout;
      expect(today.workoutName, 'Workout B');

      // Everything from Friday on moves two days: Friday's A lands on
      // Sunday, and its bench still follows Monday's 60 kg.
      final sundayView = (await repository.loadHome(sunday)).today;
      expect(sundayView, isA<TodayWorkout>());
      expect((sundayView as TodayWorkout).workoutName, 'Workout A');
      expect(bench(sundayView), 62.5);
      expect(
        (await repository.loadHome(DateTime(2026, 11, 9))).today,
        isA<TodayRest>(),
      );

      final plan = await repository.planDays(id, friday);
      final byDay = {for (final day in plan) formatIsoDate(day.date): day};
      expect(byDay['2026-11-06']!.workoutName, 'Workout B');
      expect(byDay['2026-11-08']!.workoutName, 'Workout A');
      // The 12 weeks end two days later.
      expect(plan, hasLength(84 + 2));
    });

    test('answering twice does nothing more', () async {
      final (repository, id) = await started();
      await repository.answerMissedWorkouts(
        routineId: id,
        now: friday,
        choice: SkippedChoice.shift,
      );
      await repository.answerMissedWorkouts(
        routineId: id,
        now: friday,
        choice: SkippedChoice.shift,
      );
      final details = await repository.routineDetails(id);
      expect(details.shifts, hasLength(1));
      expect(details.shifts.single.days, 2);
    });
  });
}

LoggedLift _lift(Exercise exercise, double weightKg) {
  return LoggedLift(
    exercise: exercise,
    weightKg: weightKg,
    reps: const [5, 5, 5, 5, 5],
  );
}
