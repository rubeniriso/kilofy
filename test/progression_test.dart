import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/domain/models.dart';
import 'package:gym_app/domain/progression.dart';

void main() {
  test('more than 24 reps adds 2.5 kg and nothing else does', () {
    expect(
      prescribe(previousWeightKg: null, previousReps: null, startWeightKg: 20),
      20,
    );
    expect(
      prescribe(
        previousWeightKg: null,
        previousReps: null,
        startWeightKg: null,
      ),
      isNull,
    );
    expect(
      prescribe(previousWeightKg: 20, previousReps: 25, startWeightKg: 20),
      22.5,
    );
    expect(
      prescribe(previousWeightKg: 22.5, previousReps: 25, startWeightKg: 20),
      25,
    );
    expect(
      prescribe(previousWeightKg: 20, previousReps: 24, startWeightKg: 20),
      20,
    );
    expect(
      prescribe(previousWeightKg: 20, previousReps: 0, startWeightKg: 20),
      20,
    );
  });

  test('a custom kilogram or percent step replaces 2.5 kg', () {
    const fiveKilos = WeightIncrement(unit: IncrementUnit.kilograms, amount: 5);
    const tenPercent = WeightIncrement(unit: IncrementUnit.percent, amount: 10);
    expect(
      prescribe(
        previousWeightKg: 60,
        previousReps: 25,
        startWeightKg: 60,
        increment: fiveKilos,
      ),
      65,
    );
    expect(
      prescribe(
        previousWeightKg: 60,
        previousReps: 25,
        startWeightKg: 60,
        increment: tenPercent,
      ),
      66,
    );
    expect(
      prescribe(
        previousWeightKg: 60,
        previousReps: 25,
        startWeightKg: 60,
        increment: const WeightIncrement(
          unit: IncrementUnit.kilograms,
          amount: 0,
        ),
      ),
      60,
    );
  });

  group('strategies', () {
    const previous = PreviousPerformance(weightKg: 60, reps: [5, 5, 5, 5, 5]);
    const input = ProgressionInput(
      plannedSets: 5,
      plannedReps: 5,
      startWeightKg: 40,
      previous: previous,
    );

    test('every mode has its own strategy', () {
      expect(
        progressionStrategy(ProgressionMode.none),
        isA<ManualProgression>(),
      );
      expect(
        progressionStrategy(ProgressionMode.linearWeight),
        isA<LinearWeightProgression>(),
      );
    });

    test('manual repeats the last weight and keeps the plan', () {
      final next = const ManualProgression().next(input);
      expect(next.weightKg, 60);
      expect(next.sets, 5);
      expect(next.reps, 5);
      expect(
        const ManualProgression()
            .next(
              const ProgressionInput(
                plannedSets: 3,
                plannedReps: 8,
                startWeightKg: 40,
              ),
            )
            .weightKg,
        40,
      );
    });

    test('linear weight is the original rule', () {
      expect(const LinearWeightProgression().next(input).weightKg, 62.5);
      expect(
        const LinearWeightProgression()
            .next(
              const ProgressionInput(
                plannedSets: 5,
                plannedReps: 5,
                startWeightKg: 40,
                previous: PreviousPerformance(
                  weightKg: 60,
                  reps: [5, 5, 5, 5, 4],
                ),
              ),
            )
            .weightKg,
        60,
      );
    });

    test('unknown storage keys fall back to linear weight', () {
      expect(ProgressionMode.fromStorage(null), ProgressionMode.linearWeight);
      expect(ProgressionMode.fromStorage('none'), ProgressionMode.none);
    });
  });

  group('linear volume', () {
    const strategy = LinearVolumeProgression();
    ProgressionInput input(
      List<int> reps, {
      VolumeSettings volume = const VolumeSettings(),
      int sets = 3,
      int planned = 8,
    }) {
      return ProgressionInput(
        plannedSets: sets,
        plannedReps: planned,
        startWeightKg: 40,
        previous: PreviousPerformance(weightKg: 50, reps: reps),
        volume: volume,
      );
    }

    test('adds the step to the weakest set and keeps the weight', () {
      final next = strategy.next(input([8, 8, 8]));
      expect(next.reps, 9);
      expect(next.sets, 3);
      expect(next.weightKg, 50);
      expect(
        strategy
            .next(input([9, 9, 9], volume: const VolumeSettings(step: 2)))
            .reps,
        11,
      );
    });

    test('a missed set repeats what was achieved, never under the plan', () {
      expect(strategy.next(input([10, 10, 9])).reps, 10);
      expect(strategy.next(input([7, 6, 6])).reps, 8);
    });

    test('past the top of the range adds weight and restarts the reps', () {
      const range = VolumeSettings(maxReps: 12);
      expect(strategy.next(input([11, 11, 11], volume: range)).reps, 12);
      final next = strategy.next(input([12, 12, 12], volume: range));
      expect(next.weightKg, 52.5);
      expect(next.reps, 8);
    });

    test('sets mode adds sets after every set reached the plan', () {
      const sets = VolumeSettings(target: VolumeTarget.sets);
      final next = strategy.next(input([8, 8, 8], volume: sets));
      expect(next.sets, 4);
      expect(next.reps, 8);
      expect(next.weightKg, 50);
      expect(strategy.next(input([8, 8, 8, 8], volume: sets)).sets, 5);
      expect(strategy.next(input([8, 8, 7], volume: sets)).sets, 3);
    });

    test('with no history it uses the plan and the start weight', () {
      final next = strategy.next(
        const ProgressionInput(
          plannedSets: 3,
          plannedReps: 8,
          startWeightKg: 40,
        ),
      );
      expect(next.weightKg, 40);
      expect(next.reps, 8);
      expect(next.sets, 3);
    });
  });

  test('an entered set is an override only when it differs', () {
    expect(
      isOverride(kg: 60, reps: 5, suggestedKg: 60, suggestedReps: 5),
      isFalse,
    );
    expect(
      isOverride(kg: 62.5, reps: 5, suggestedKg: 60, suggestedReps: 5),
      isTrue,
    );
    expect(
      isOverride(kg: 60, reps: 6, suggestedKg: 60, suggestedReps: 5),
      isTrue,
    );
  });

  group('rpe', () {
    const strategy = RpeProgression();
    ProgressionInput input(
      List<double?> rpe, {
      RpeSettings rules = const RpeSettings(),
      List<int> reps = const [5, 5, 5],
    }) {
      return ProgressionInput(
        plannedSets: 3,
        plannedReps: 5,
        startWeightKg: 40,
        previous: PreviousPerformance(weightKg: 100, reps: reps, rpe: rpe),
        rpe: rules,
      );
    }

    test('under the target adds weight, over it takes weight off', () {
      expect(strategy.next(input([7, 7, 7])).weightKg, 102.5);
      expect(strategy.next(input([6, 6, 6])).weightKg, 105);
      expect(strategy.next(input([9, 9, 9])).weightKg, 97.5);
      expect(strategy.next(input([8, 8, 8])).weightKg, 100);
    });

    test('weights are rounded to the nearest 2.5 kg', () {
      const rules = RpeSettings(kgPerPoint: 3);
      expect(strategy.next(input([7, 7, 7], rules: rules)).weightKg, 102.5);
      expect(strategy.next(input([7.5, 7.5, 7], rules: rules)).weightKg, 102.5);
      expect(roundToPlates(61.3), 62.5);
      expect(roundToPlates(61.2), 60);
    });

    test('volume rules move reps instead of weight', () {
      const rules = RpeSettings(adjust: RpeAdjust.volume, repsPerPoint: 2);
      final easy = strategy.next(input([7, 7, 7], rules: rules));
      expect(easy.reps, 7);
      expect(easy.weightKg, 100);
      expect(strategy.next(input([10, 10, 10], rules: rules)).reps, 1);
    });

    test('with no RPE logged the previous values repeat', () {
      final next = strategy.next(input([null, null, null]));
      expect(next.weightKg, 100);
      expect(next.reps, 5);
      expect(strategy.next(input([null, 7, null])).weightKg, 102.5);
    });
  });
}
