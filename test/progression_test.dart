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
}
