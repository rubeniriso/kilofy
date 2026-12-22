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
    test('a gap is rest and later days take the plan from before it', () {
      // Wednesday's workout moves two days: Wednesday and Thursday rest.
      final shifts = [ScheduleShift(from: wednesday, days: 2)];
      expect(inScheduleGap(DateTime(2026, 11, 3), shifts), isFalse);
      expect(inScheduleGap(wednesday, shifts), isTrue);
      expect(inScheduleGap(DateTime(2026, 11, 5), shifts), isTrue);
      expect(inScheduleGap(friday, shifts), isFalse);
      expect(
        scheduleDate(DateTime(2026, 11, 3), shifts),
        DateTime(2026, 11, 3),
      );
      expect(scheduleDate(friday, shifts), wednesday);
      expect(scheduleDate(sunday, shifts), friday);
    });

    test('later gaps add up', () {
      final shifts = [
        ScheduleShift(from: wednesday, days: 2),
        ScheduleShift(from: DateTime(2026, 11, 9), days: 1),
      ];
      expect(inScheduleGap(DateTime(2026, 11, 9), shifts), isTrue);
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
      // The 12 weeks end two days later, shown as whole weeks.
      expect(plan, hasLength(91));
      expect(byDay['2026-11-02']!.workoutName, 'Workout A');
      expect(
        byDay[formatIsoDate(addCalendarDays(monday, 83))]!.isRest,
        isFalse,
      );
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

    test('shift can push the plan further than the missed days', () async {
      final (repository, id) = await started();
      await repository.answerMissedWorkouts(
        routineId: id,
        now: friday,
        choice: SkippedChoice.shift,
        days: 4,
      );
      // Wednesday's B lands on Sunday; Friday is rest.
      expect((await repository.loadHome(friday)).today, isA<TodayRest>());
      expect(
        ((await repository.loadHome(sunday)).today as TodayWorkout).workoutName,
        'Workout B',
      );
      expect((await repository.loadHome(sunday)).missed, isEmpty);
    });

    test('postponing today moves its workout and leaves rest', () async {
      final (repository, id) = await started();
      await repository.answerMissedWorkouts(
        routineId: id,
        now: wednesday,
        choice: SkippedChoice.skip,
      );
      await repository.postponeToday(routineId: id, now: wednesday, days: 1);
      expect((await repository.loadHome(wednesday)).today, isA<TodayRest>());
      final thursday = await repository.loadHome(DateTime(2026, 11, 5));
      expect((thursday.today as TodayWorkout).workoutName, 'Workout B');
      expect(thursday.missed, isEmpty);
      // Friday's A is now on Saturday.
      expect(
        ((await repository.loadHome(DateTime(2026, 11, 7))).today
                as TodayWorkout)
            .workoutName,
        'Workout A',
      );
      final plan = await repository.planDays(id, wednesday);
      final byDay = {for (final day in plan) formatIsoDate(day.date): day};
      expect(byDay['2026-11-04']!.isRest, isTrue);
      expect(byDay['2026-11-05']!.workoutName, 'Workout B');
    });

    test('postponing needs an open workout today', () async {
      final (repository, id) = await started();
      expect(
        () => repository.postponeToday(routineId: id, now: monday, days: 1),
        throwsArgumentError,
      );
      expect(
        () => repository.postponeToday(
          routineId: id,
          now: DateTime(2026, 11, 3),
          days: 1,
        ),
        throwsArgumentError,
      );
    });

    test('skipping today keeps the calendar and can be undone', () async {
      final (repository, id) = await started();
      await repository.skipToday(routineId: id, now: wednesday);
      final home = await repository.loadHome(wednesday);
      expect(home.skippedToday, isTrue);
      expect((home.today as TodayWorkout).workoutName, 'Workout B');

      final next = await repository.loadHome(friday);
      expect(next.missed, isEmpty);
      expect(next.skippedToday, isFalse);
      final today = next.today as TodayWorkout;
      expect(today.workoutName, 'Workout A');
      expect(bench(today), 62.5);

      await repository.undoSkipToday(routineId: id, now: wednesday);
      expect((await repository.loadHome(wednesday)).skippedToday, isFalse);
      expect(
        (await repository.loadHome(friday)).missed.map((day) => day.date),
        [wednesday],
      );
    });

    test('a rest day can pull the next workout to today', () async {
      final (repository, id) = await started();
      final tuesday = DateTime(2026, 11, 3);
      final rest = await repository.loadHome(tuesday);
      expect(rest.today, isA<TodayRest>());
      expect(rest.nextWorkout?.date, wednesday);
      expect(rest.nextWorkout?.workoutName, 'Workout B');

      final picks = await repository.pullNextWorkout(
        routineId: id,
        now: tuesday,
      );
      final pulled = await repository.loadHome(tuesday);
      expect((pulled.today as TodayWorkout).workoutName, 'Workout B');
      // Friday's A comes one day closer, to Thursday.
      expect(
        ((await repository.loadHome(DateTime(2026, 11, 5))).today
                as TodayWorkout)
            .workoutName,
        'Workout A',
      );
      expect((await repository.loadHome(wednesday)).today, isA<TodayRest>());

      await repository.undoPullNextWorkout(
        routineId: id,
        now: tuesday,
        picks: picks,
      );
      expect((await repository.loadHome(tuesday)).today, isA<TodayRest>());
    });

    test(
      'pulling on a workout day drops today and keeps the weights',
      () async {
        final (repository, id) = await started();
        await repository.skipToday(routineId: id, now: wednesday);
        await repository.pullNextWorkout(routineId: id, now: wednesday);
        final home = await repository.loadHome(wednesday);
        expect(home.skippedToday, isFalse);
        final today = home.today as TodayWorkout;
        expect(today.workoutName, 'Workout A');
        expect(bench(today), 62.5);
        // Nothing was logged on Wednesday, so its pulled A counts as missed.
        final missed = (await repository.loadHome(friday)).missed.single;
        expect(missed.date, wednesday);
        expect(missed.workoutName, 'Workout A');
      },
    );

    test('pulling needs a workout coming and an open day', () async {
      final (repository, id) = await started();
      expect(
        () => repository.pullNextWorkout(routineId: id, now: monday),
        throwsArgumentError,
      );
      expect(
        () => repository.pullNextWorkout(
          routineId: id,
          now: DateTime(2027, 6, 1),
        ),
        throwsArgumentError,
      );
    });

    test('rows saved before postponing keep their meaning', () async {
      final database = AppDatabase.memory();
      addTearDown(database.close);
      final repository = GymRepository(database);
      final id = await repository.createRoutine('Old');
      await database
          .into(database.scheduleAdjustments)
          .insert(
            ScheduleAdjustmentsCompanion.insert(
              routineId: id,
              fromDay: '2026-11-06',
              shiftDays: 2,
              kind: 'shift',
            ),
          );
      final shift = (await repository.routineDetails(id)).shifts.single;
      expect(shift.from, wednesday);
      expect(shift.end, friday);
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
