import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:gym_app/domain/models.dart';
import 'package:health/health.dart';

/// Whether Health Connect can be used on this phone.
enum HealthAvailability {
  available,

  /// Android 9–13 without the Health Connect app, or with an old one.
  needsInstall,

  /// Not Android, Android 8, a work profile or no Health Connect at all.
  unavailable,
}

/// The part of Health Connect the app uses. Tests pass a fake.
abstract class HealthGateway {
  Future<HealthAvailability> availability();

  /// Opens the Play Store page of Health Connect.
  Future<void> install();

  /// Asks for permission to write workouts. True when granted.
  Future<bool> allowWorkouts();

  /// Asks for permission to read weight. True when granted.
  Future<bool> allowWeight();

  Future<bool> hasWorkoutPermission();
  Future<bool> hasWeightPermission();

  /// Writes one workout. Writing the same session again replaces it.
  Future<bool> writeWorkout(FinishedSession session);

  Future<List<({DateTime at, double weightKg})>> readWeights(
    DateTime from,
    DateTime to,
  );
}

/// Does nothing: desktop, tests and phones without Health Connect.
class NoHealthGateway implements HealthGateway {
  const NoHealthGateway();

  @override
  Future<HealthAvailability> availability() async =>
      HealthAvailability.unavailable;

  @override
  Future<void> install() async {}

  @override
  Future<bool> allowWorkouts() async => false;

  @override
  Future<bool> allowWeight() async => false;

  @override
  Future<bool> hasWorkoutPermission() async => false;

  @override
  Future<bool> hasWeightPermission() async => false;

  @override
  Future<bool> writeWorkout(FinishedSession session) async => false;

  @override
  Future<List<({DateTime at, double weightKg})>> readWeights(
    DateTime from,
    DateTime to,
  ) async => const [];
}

/// Health Connect through package:health. Android only.
class HealthConnectGateway implements HealthGateway {
  HealthConnectGateway();

  final _health = Health();
  bool _configured = false;

  static const _workout = [HealthDataType.WORKOUT];
  static const _write = [HealthDataAccess.WRITE];
  static const _weight = [HealthDataType.WEIGHT];
  static const _read = [HealthDataAccess.READ];

  Future<void> _configure() async {
    if (!_configured) {
      await _health.configure();
      _configured = true;
    }
  }

  @override
  Future<HealthAvailability> availability() async {
    if (!Platform.isAndroid) {
      return HealthAvailability.unavailable;
    }
    try {
      await _configure();
      return switch (await _health.getHealthConnectSdkStatus()) {
        HealthConnectSdkStatus.sdkAvailable => HealthAvailability.available,
        HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired =>
          HealthAvailability.needsInstall,
        _ => HealthAvailability.unavailable,
      };
    } on Object catch (error) {
      debugPrint('Health Connect status failed: $error');
      return HealthAvailability.unavailable;
    }
  }

  @override
  Future<void> install() async {
    try {
      await _health.installHealthConnect();
    } on Object catch (error) {
      debugPrint('Could not open Health Connect install: $error');
    }
  }

  Future<bool> _guard(Future<bool?> Function() call) async {
    try {
      await _configure();
      return await call() ?? false;
    } on Object catch (error) {
      debugPrint('Health Connect call failed: $error');
      return false;
    }
  }

  @override
  Future<bool> allowWorkouts() => _guard(() async {
    await _health.requestAuthorization(_workout, permissions: _write);
    return _health.hasPermissions(_workout, permissions: _write);
  });

  @override
  Future<bool> allowWeight() => _guard(() async {
    await _health.requestAuthorization(_weight, permissions: _read);
    return _health.hasPermissions(_weight, permissions: _read);
  });

  @override
  Future<bool> hasWorkoutPermission() =>
      _guard(() => _health.hasPermissions(_workout, permissions: _write));

  @override
  Future<bool> hasWeightPermission() =>
      _guard(() => _health.hasPermissions(_weight, permissions: _read));

  @override
  Future<bool> writeWorkout(FinishedSession session) => _guard(
    () => _health.writeWorkoutData(
      activityType: session.running
          ? HealthWorkoutActivityType.RUNNING
          : HealthWorkoutActivityType.STRENGTH_TRAINING,
      start: session.start,
      end: session.end,
      title: session.title.isEmpty ? 'Kilofy' : session.title,
      recordingMethod: RecordingMethod.manual,
      clientRecordId: 'kilo-session-${session.id}',
      clientRecordVersion: session.end.millisecondsSinceEpoch.toDouble(),
    ),
  );

  @override
  Future<List<({DateTime at, double weightKg})>> readWeights(
    DateTime from,
    DateTime to,
  ) async {
    try {
      await _configure();
      final points = await _health.getHealthDataFromTypes(
        types: _weight,
        startTime: from,
        endTime: to,
      );
      return [
        for (final point in points)
          if (point.value case final NumericHealthValue value)
            (at: point.dateFrom, weightKg: value.numericValue.toDouble()),
      ];
    } on Object catch (error) {
      debugPrint('Reading weight from Health Connect failed: $error');
      return const [];
    }
  }
}
