import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/data/database.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/domain/exercise.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/routine_kind.dart';
import 'package:gym_app/domain/skipped.dart';
import 'package:gym_app/domain/template_file.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<GymRepository> open() async {
    final database = AppDatabase.memory();
    addTearDown(database.close);
    return GymRepository(database);
  }

  // Week of Monday 7 December 2026.
  DateTime dec(int day) => DateTime(2026, 12, day);

  /// Mon A, Wed B, Thu C, Sat D; Tue, Fri and Sun rest.
  Future<({int routine, int a, int b, int c, int d})> weekly(
    GymRepository repository,
  ) async {
    final id = await repository.createRoutine('Week');
    Future<int> workout(String name, int weekday) async {
      final workout = await repository.createWorkout(
        routineId: id,
        name: name,
        linkWeekday: weekday,
      );
      await repository.addExercise(
        workoutId: workout,
        exercise: Exercise.squat,
        targetWeightKg: 60,
      );
      return workout;
    }

    final a = await workout('A', DateTime.monday);
    final b = await workout('B', DateTime.wednesday);
    final c = await workout('C', DateTime.thursday);
    final d = await workout('D', DateTime.saturday);
    await repository.setCurrentRoutine(id);
    return (routine: id, a: a, b: b, c: c, d: d);
  }

  Future<int?> workoutOn(
    GymRepository repository,
    int routine,
    DateTime day,
  ) async {
    final view = await repository.loadDay(routine, day);
    return view is TodayWorkout ? view.workoutId : null;
  }

  Future<List<int?>> week(
    GymRepository repository,
    int routine,
    DateTime monday,
  ) async => [
    for (var offset = 0; offset < 7; offset++)
      await workoutOn(repository, routine, monday.add(Duration(days: offset))),
  ];

  test('pulling Thursday to Tuesday leaves Thursday rest and next week '
      'untouched', () async {
    final repository = await open();
    final ids = await weekly(repository);
    final undo = await repository.pullDay(
      routineId: ids.routine,
      from: dec(10),
      to: dec(8),
    );
    expect(await week(repository, ids.routine, dec(7)), [
      ids.a,
      ids.c,
      ids.b,
      null,
      null,
      ids.d,
      null,
    ]);
    expect(await week(repository, ids.routine, dec(14)), [
      ids.a,
      null,
      ids.b,
      ids.c,
      null,
      ids.d,
      null,
    ]);

    final plan = await repository.planDays(ids.routine, dec(7));
    final tuesday = plan.firstWhere((day) => day.date == dec(8));
    expect(tuesday.movedFrom, dec(10));
    final thursday = plan.firstWhere((day) => day.date == dec(10));
    expect(thursday.isRest, isTrue);
    expect(thursday.movedTo, dec(8));

    await repository.undoDayAdjustment(undo);
    expect(await week(repository, ids.routine, dec(7)), [
      ids.a,
      null,
      ids.b,
      ids.c,
      null,
      ids.d,
      null,
    ]);
  });

  test('a workout moves into next week, and moving it back clears the '
      'rows', () async {
    final repository = await open();
    final ids = await weekly(repository);
    await repository.moveWorkoutTo(
      routineId: ids.routine,
      from: dec(12),
      to: dec(15),
    );
    expect(await workoutOn(repository, ids.routine, dec(12)), isNull);
    expect(await workoutOn(repository, ids.routine, dec(15)), ids.d);
    expect(await workoutOn(repository, ids.routine, dec(19)), ids.d);

    // Only free days take a workout.
    expect(
      () => repository.moveWorkoutTo(
        routineId: ids.routine,
        from: dec(15),
        to: dec(14),
      ),
      throwsArgumentError,
    );

    await repository.moveWorkoutTo(
      routineId: ids.routine,
      from: dec(15),
      to: dec(12),
    );
    expect(await workoutOn(repository, ids.routine, dec(12)), ids.d);
    expect(await workoutOn(repository, ids.routine, dec(15)), isNull);
    final plan = await repository.planDays(ids.routine, dec(12));
    expect(plan.where((day) => day.swapped), isEmpty);
  });

  test('pushing runs the workouts one day on up to the first rest, '
      'across the week', () async {
    final repository = await open();
    final ids = await weekly(repository);
    // Wed B, Thu C → Thu B, Fri C; Wednesday rest.
    await repository.pushUntilRest(routineId: ids.routine, from: dec(9));
    expect(await week(repository, ids.routine, dec(7)), [
      ids.a,
      null,
      null,
      ids.b,
      ids.c,
      ids.d,
      null,
    ]);
    // Fri C, Sat D → Sat C, Sun D.
    await repository.pushUntilRest(routineId: ids.routine, from: dec(11));
    expect(await week(repository, ids.routine, dec(7)), [
      ids.a,
      null,
      null,
      ids.b,
      null,
      ids.c,
      ids.d,
    ]);
    // Sun D → Mon would need a rest after it: Mon A goes to Tue.
    await repository.pushUntilRest(routineId: ids.routine, from: dec(13));
    expect(await workoutOn(repository, ids.routine, dec(13)), isNull);
    expect(await workoutOn(repository, ids.routine, dec(14)), ids.d);
    expect(await workoutOn(repository, ids.routine, dec(15)), ids.a);
  });

  test('skip and reset week; logged days never move', () async {
    final repository = await open();
    final ids = await weekly(repository);
    await repository.skipDay(routineId: ids.routine, day: dec(9));
    expect(await workoutOn(repository, ids.routine, dec(9)), isNull);
    await repository.moveWorkoutTo(
      routineId: ids.routine,
      from: dec(12),
      to: dec(15),
    );

    await repository.resetWeek(routineId: ids.routine, weekStart: dec(7));
    expect(await week(repository, ids.routine, dec(7)), [
      ids.a,
      null,
      ids.b,
      ids.c,
      null,
      ids.d,
      null,
    ]);
    // The move into next week went too: Tuesday is rest again.
    expect(await workoutOn(repository, ids.routine, dec(15)), isNull);

    await repository.logSession(
      routineId: ids.routine,
      loggedOn: dec(7),
      workoutId: ids.a,
      lifts: const [
        LoggedLift(exercise: Exercise.squat, weightKg: 60, reps: [5, 5, 5]),
      ],
    );
    expect(
      () => repository.moveWorkoutTo(
        routineId: ids.routine,
        from: dec(7),
        to: dec(8),
      ),
      throwsArgumentError,
    );
    expect(
      () => repository.skipDay(routineId: ids.routine, day: dec(7)),
      throwsArgumentError,
    );
    // A logged day in the way stops a push.
    await repository.moveWorkoutTo(
      routineId: ids.routine,
      from: dec(9),
      to: dec(6),
    );
    expect(
      () => repository.pushUntilRest(routineId: ids.routine, from: dec(6)),
      throwsArgumentError,
    );
    expect(await repository.freeDays(ids.routine, dec(7), days: 7), [
      dec(8),
      dec(9),
      dec(11),
      dec(13),
    ]);
  });

  test('a missed past workout moves to another day and nothing else '
      'shifts', () async {
    final repository = await open();
    final ids = await weekly(repository);
    await repository.logSession(
      routineId: ids.routine,
      loggedOn: dec(7),
      workoutId: ids.a,
      lifts: const [
        LoggedLift(exercise: Exercise.squat, weightKg: 60, reps: [5, 5, 5]),
      ],
    );
    // Friday 11: Wednesday's B and Thursday's C were missed.
    expect(
      [
        for (final day in await repository.missedWorkouts(ids.routine, dec(11)))
          day.date,
      ],
      [dec(9), dec(10)],
    );
    // Wednesday's B goes to today, Friday, a rest day.
    await repository.moveWorkoutTo(
      routineId: ids.routine,
      from: dec(9),
      to: dec(11),
    );
    expect(await week(repository, ids.routine, dec(7)), [
      ids.a,
      null,
      null,
      ids.c,
      ids.b,
      ids.d,
      null,
    ]);
    expect(
      [
        for (final day in await repository.missedWorkouts(ids.routine, dec(11)))
          day.date,
      ],
      [dec(10)],
    );
    // A past rest day takes a past workout too, so it can be logged there.
    await repository.moveWorkoutTo(
      routineId: ids.routine,
      from: dec(10),
      to: dec(8),
    );
    expect(await workoutOn(repository, ids.routine, dec(8)), ids.c);
    // Next week is the plan as it was.
    expect(await week(repository, ids.routine, dec(14)), [
      ids.a,
      null,
      ids.b,
      ids.c,
      null,
      ids.d,
      null,
    ]);
  });

  test('a logged workout moves to the day it was really done', () async {
    final repository = await open();
    final ids = await weekly(repository);
    // B was logged on Wednesday 9 but done on Thursday 10, C's day.
    await repository.logSession(
      routineId: ids.routine,
      loggedOn: dec(9),
      workoutId: ids.b,
      lifts: const [
        LoggedLift(exercise: Exercise.squat, weightKg: 60, reps: [5, 5, 5]),
      ],
    );
    final move = await repository.moveLoggedDay(
      routineId: ids.routine,
      from: dec(9),
      to: dec(10),
      now: dec(11),
    );
    final thursday = await repository.loadDay(ids.routine, dec(10));
    expect(thursday, isA<TodayWorkout>());
    expect((thursday as TodayWorkout).workoutId, ids.b);
    expect(thursday.logged, isTrue);
    // C, planned on Thursday, goes to Wednesday; nothing else moves.
    final wednesday = await repository.loadDay(ids.routine, dec(9));
    expect((wednesday as TodayWorkout).workoutId, ids.c);
    expect(wednesday.logged, isFalse);
    expect(await workoutOn(repository, ids.routine, dec(12)), ids.d);
    expect(await workoutOn(repository, ids.routine, dec(16)), ids.b);

    // Not into the future, nor onto a logged day.
    expect(
      () => repository.moveLoggedDay(
        routineId: ids.routine,
        from: dec(10),
        to: dec(12),
        now: dec(11),
      ),
      throwsArgumentError,
    );

    await repository.undoLoggedMove(move);
    final back = await repository.loadDay(ids.routine, dec(9));
    expect((back as TodayWorkout).workoutId, ids.b);
    expect(back.logged, isTrue);
    expect(await workoutOn(repository, ids.routine, dec(10)), ids.c);

    // Onto a rest day, the old day becomes rest.
    await repository.moveLoggedDay(
      routineId: ids.routine,
      from: dec(9),
      to: dec(8),
      now: dec(11),
    );
    expect(await workoutOn(repository, ids.routine, dec(9)), isNull);
    expect(await workoutOn(repository, ids.routine, dec(8)), ids.b);
  });

  test('a calendar offset can be added from any day and taken back', () async {
    final repository = await open();
    final ids = await weekly(repository);
    await repository.addRoutineOffset(
      routineId: ids.routine,
      from: dec(9),
      days: 1,
    );
    expect(await week(repository, ids.routine, dec(7)), [
      ids.a,
      null,
      null,
      ids.b,
      ids.c,
      null,
      ids.d,
    ]);
    await repository.addRoutineOffset(
      routineId: ids.routine,
      from: dec(14),
      days: -1,
    );
    // From Monday 14 the two cancel out.
    expect(await workoutOn(repository, ids.routine, dec(14)), ids.a);
    final offsets = await repository.routineOffsets(ids.routine);
    expect([for (final offset in offsets) offset.days], [1, -1]);
    expect(offsets.first.kind, RoutineOffsetKind.offset);
    expect(
      () => repository.addRoutineOffset(
        routineId: ids.routine,
        from: dec(9),
        days: 0,
      ),
      throwsArgumentError,
    );

    for (final offset in offsets) {
      await repository.removeRoutineOffset(offset.id, now: dec(9));
    }
    expect(await repository.routineOffsets(ids.routine), isEmpty);
    expect(await week(repository, ids.routine, dec(7)), [
      ids.a,
      null,
      ids.b,
      ids.c,
      null,
      ids.d,
      null,
    ]);
  });

  test('an offset does not hide missed workouts; removing a postpone keeps '
      'its answer', () async {
    final repository = await open();
    final ids = await weekly(repository);
    await repository.logSession(
      routineId: ids.routine,
      loggedOn: dec(7),
      workoutId: ids.a,
      lifts: const [
        LoggedLift(exercise: Exercise.squat, weightKg: 60, reps: [5, 5, 5]),
      ],
    );
    await repository.addRoutineOffset(
      routineId: ids.routine,
      from: dec(20),
      days: 2,
    );
    expect(await repository.missedWorkouts(ids.routine, dec(11)), hasLength(2));

    await repository.postponeToday(
      routineId: ids.routine,
      now: dec(16),
      days: 2,
    );
    final postpone = (await repository.routineOffsets(ids.routine))
        .firstWhere((offset) => offset.kind == RoutineOffsetKind.postpone);
    await repository.removeRoutineOffset(postpone.id, now: dec(16));
    expect(await workoutOn(repository, ids.routine, dec(16)), ids.b);
    expect(await repository.routineOffsets(ids.routine), hasLength(1));
  });

  test('postponing the plan takes the days moved by hand along', () async {
    final repository = await open();
    final ids = await weekly(repository);
    // Saturday's D goes to Friday, by hand.
    await repository.moveWorkoutTo(
      routineId: ids.routine,
      from: dec(12),
      to: dec(11),
    );
    final before = await week(repository, ids.routine, dec(7));
    expect(before, [ids.a, null, ids.b, ids.c, ids.d, null, null]);

    await repository.postponeToday(
      routineId: ids.routine,
      now: dec(9),
      days: 1,
    );
    expect(await week(repository, ids.routine, dec(7)), [
      ids.a,
      null,
      null,
      ids.b,
      ids.c,
      ids.d,
      null,
    ]);
    final saturday = (await repository.planWeek(
      ids.routine,
      dec(7),
      dec(9),
    ))[5];
    expect(saturday.movedFrom, dec(13));

    final postpone = (await repository.routineOffsets(ids.routine)).single;
    await repository.removeRoutineOffset(postpone.id, now: dec(9));
    expect(await week(repository, ids.routine, dec(7)), before);
  });

  test('doing a missed workout today moves this week too', () async {
    final repository = await open();
    final ids = await weekly(repository);
    await repository.logSession(
      routineId: ids.routine,
      loggedOn: dec(7),
      workoutId: ids.a,
      lifts: const [
        LoggedLift(exercise: Exercise.squat, weightKg: 60, reps: [5, 5, 5]),
      ],
    );
    // Thursday and Saturday were swapped by hand; Wednesday is missed.
    await repository.rearrangeDays(
      routineId: ids.routine,
      days: [dec(10), dec(12)],
      sources: [dec(12), dec(10)],
    );
    await repository.answerMissedWorkouts(
      routineId: ids.routine,
      now: dec(10),
      choice: SkippedChoice.shift,
    );
    expect(await week(repository, ids.routine, dec(7)), [
      ids.a,
      null,
      null,
      ids.b,
      ids.d,
      null,
      ids.c,
    ]);
  });

  test('pulling the plan brings a moved workout, and undo puts every day '
      'back', () async {
    final repository = await open();
    final ids = await weekly(repository);
    await repository.moveWorkoutTo(
      routineId: ids.routine,
      from: dec(9),
      to: dec(11),
    );
    await repository.skipDay(routineId: ids.routine, day: dec(10));
    final before = await week(repository, ids.routine, dec(7));
    expect(before, [ids.a, null, null, null, ids.b, ids.d, null]);

    final picks = await repository.pullNextWorkout(
      routineId: ids.routine,
      now: dec(8),
    );
    expect(await week(repository, ids.routine, dec(7)), [
      ids.a,
      ids.b,
      ids.d,
      null,
      ids.a,
      null,
      ids.b,
    ]);

    await repository.undoPullNextWorkout(
      routineId: ids.routine,
      now: dec(8),
      picks: picks,
    );
    expect(await week(repository, ids.routine, dec(7)), before);
  });

  test('dragging days of one week moves only those dates', () async {
    final repository = await open();
    final ids = await weekly(repository);
    final days = [for (var day = 7; day <= 13; day++) dec(day)];
    // Drag Saturday (D) up to Tuesday: Tue..Fri shift one day later.
    final sources = [...days];
    sources.insert(1, sources.removeAt(5));
    final undo = await repository.rearrangeDays(
      routineId: ids.routine,
      days: days,
      sources: sources,
    );
    expect(await week(repository, ids.routine, dec(7)), [
      ids.a,
      ids.d,
      null,
      ids.b,
      ids.c,
      null,
      null,
    ]);
    final plan = await repository.planWeek(ids.routine, dec(7), dec(7));
    expect(plan.length, 7);
    expect(plan[1].movedFrom, dec(12));
    expect(plan[5].movedTo, dec(8));
    // Next week keeps the template.
    expect(await week(repository, ids.routine, dec(14)), [
      ids.a,
      null,
      ids.b,
      ids.c,
      null,
      ids.d,
      null,
    ]);
    await repository.undoDayAdjustment(undo);
    expect(await week(repository, ids.routine, dec(7)), [
      ids.a,
      null,
      ids.b,
      ids.c,
      null,
      ids.d,
      null,
    ]);
  });

  test('moves travel with the exported history', () async {
    final repository = await open();
    final ids = await weekly(repository);
    await repository.pullDay(routineId: ids.routine, from: dec(10), to: dec(8));
    final exported = await repository.exportRoutine(
      ids.routine,
      withLogs: true,
    );
    final file = decodeTemplate(exported);
    expect(
      file.history!.dayPicks
          .firstWhere((pick) => pick.day == '2026-12-08')
          .movedFrom,
      '2026-12-10',
    );
    final copy = await repository.importTemplate(file);
    final plan = await repository.planDays(copy, dec(7));
    expect(plan.firstWhere((day) => day.date == dec(8)).movedFrom, dec(10));
  });

  group('dynamic rotation', () {
    Future<({int routine, int a, int b, int c})> dynamic(
      GymRepository repository,
    ) async {
      final id = await repository.createRoutine(
        'Rotation',
        kind: RoutineKind.dynamicDay,
      );
      Future<int> workout(String name) async {
        final workout = await repository.createWorkout(
          routineId: id,
          name: name,
        );
        await repository.addExercise(
          workoutId: workout,
          exercise: Exercise.squat,
          targetWeightKg: 60,
        );
        return workout;
      }

      final a = await workout('A');
      final b = await workout('B');
      final c = await workout('C');
      await repository.setCurrentRoutine(id);
      return (routine: id, a: a, b: b, c: c);
    }

    Future<void> log(
      GymRepository repository,
      int routine,
      DateTime day,
      int workout,
    ) => repository.logSession(
      routineId: routine,
      loggedOn: day,
      workoutId: workout,
      lifts: const [
        LoggedLift(exercise: Exercise.squat, weightKg: 60, reps: [5, 5, 5]),
      ],
    );

    List<int> idsOf(List<WorkoutSummary> workouts) => [
      for (final workout in workouts) workout.id,
    ];

    test('the queue can be reordered, skipped and put back', () async {
      final repository = await open();
      final ids = await dynamic(repository);
      await log(repository, ids.routine, dec(7), ids.a);
      expect(idsOf(await repository.upcomingWorkouts(ids.routine, dec(8))), [
        ids.b,
        ids.c,
        ids.a,
      ]);

      // Reorder: C first.
      await repository.setUpcomingOrder(ids.routine, dec(8), [
        ids.c,
        ids.b,
        ids.a,
      ]);
      expect(await workoutOn(repository, ids.routine, dec(8)), ids.c);
      await log(repository, ids.routine, dec(8), ids.c);
      expect(idsOf(await repository.upcomingWorkouts(ids.routine, dec(9))), [
        ids.b,
        ids.a,
        ids.b,
      ]);
      expect(await workoutOn(repository, ids.routine, dec(9)), ids.b);

      // Skip B: A comes next.
      final undo = await repository.skipNextWorkout(ids.routine, dec(9));
      expect(await workoutOn(repository, ids.routine, dec(9)), ids.a);
      await repository.restoreUpcoming(ids.routine, undo);
      expect(await workoutOn(repository, ids.routine, dec(9)), ids.b);

      // Back to the rotation: after C comes A.
      await repository.resetRotation(ids.routine);
      expect(await repository.hasUpcomingOrder(ids.routine), isFalse);
      expect(await workoutOn(repository, ids.routine, dec(9)), ids.a);
    });

    test('rest today keeps the workout for the next day', () async {
      final repository = await open();
      final ids = await dynamic(repository);
      await repository.swapDay(routineId: ids.routine, day: dec(8));
      expect(await workoutOn(repository, ids.routine, dec(8)), isNull);
      expect(await workoutOn(repository, ids.routine, dec(9)), ids.a);
    });
  });
}
