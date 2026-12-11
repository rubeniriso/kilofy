import 'package:flutter/foundation.dart';
import 'package:gym_app/data/gym_repository.dart';
import 'package:gym_app/integrations/health_gateway.dart';
import 'package:gym_app/integrations/health_settings.dart';

/// Sends finished workouts to Health Connect and reads body weight from
/// it, as the user chose in [settings]. Never throws.
class HealthSync {
  HealthSync({
    required this.repository,
    required this.settings,
    required this.gateway,
    required this.clock,
  });

  final GymRepository repository;
  final HealthSettings settings;
  final HealthGateway gateway;
  final DateTime Function() clock;

  /// How far back the first weight read goes.
  static const firstRead = Duration(days: 30);

  /// Returns how many workouts were sent and weight days imported.
  Future<({int sent, int weights})> run() async {
    var sent = 0;
    var weights = 0;
    try {
      if (settings.sendWorkouts) {
        sent = await _sendWorkouts();
      }
      if (settings.readWeight) {
        weights = await _readWeights();
      }
    } on Object catch (error) {
      debugPrint('Health Connect sync failed: $error');
    }
    return (sent: sent, weights: weights);
  }

  Future<int> _sendWorkouts() async {
    final since = settings.sentUpTo ?? clock();
    final sessions = await repository.finishedSessionsAfter(since);
    if (sessions.isEmpty || !await gateway.hasWorkoutPermission()) {
      return 0;
    }
    var sent = 0;
    for (final session in sessions) {
      if (!await gateway.writeWorkout(session)) {
        // Try again next time from here.
        break;
      }
      settings.markSent(session.end);
      sent++;
    }
    return sent;
  }

  Future<int> _readWeights() async {
    if (!await gateway.hasWeightPermission()) {
      return 0;
    }
    final now = clock();
    final from = (settings.weightReadAt ?? now.subtract(firstRead)).subtract(
      // Readings can arrive late from a scale's own app.
      const Duration(days: 2),
    );
    final readings = await gateway.readWeights(from, now);
    final written = await repository.mergeHealthWeights(readings);
    settings.markWeightRead(now);
    return written;
  }
}
