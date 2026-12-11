import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gym_app/l10n/app_strings.dart';

/// Start button and countdown for a timed set, like a plank. At zero it
/// buzzes and calls [onFinished] with the seconds held. Stopping early
/// calls it with the seconds held so far.
class HoldCountdownButton extends StatefulWidget {
  const HoldCountdownButton({
    super.key,
    required this.seconds,
    required this.onFinished,
  });

  final int seconds;
  final ValueChanged<int> onFinished;

  @override
  State<HoldCountdownButton> createState() => _HoldCountdownButtonState();
}

class _HoldCountdownButtonState extends State<HoldCountdownButton> {
  Timer? _timer;
  int _elapsed = 0;

  bool get _running => _timer != null;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    setState(() {
      _elapsed = 0;
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    });
  }

  void _tick() {
    if (!mounted) {
      return;
    }
    setState(() => _elapsed++);
    if (_elapsed >= widget.seconds) {
      _finish(widget.seconds, alert: true);
    }
  }

  void _finish(int held, {bool alert = false}) {
    _timer?.cancel();
    setState(() => _timer = null);
    if (alert) {
      HapticFeedback.heavyImpact();
      SystemSound.play(SystemSoundType.alert);
    }
    widget.onFinished(held);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    if (!_running) {
      return FilledButton.icon(
        key: const Key('hold-start'),
        onPressed: _start,
        icon: const Icon(Icons.timer_outlined),
        label: Text(s.holdStart(widget.seconds)),
      );
    }
    final left = widget.seconds - _elapsed;
    return FilledButton.tonalIcon(
      key: const Key('hold-stop'),
      onPressed: () => _finish(_elapsed),
      icon: const Icon(Icons.stop),
      label: Text(
        s.holdLeft(left),
        key: const Key('hold-left'),
        style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
      ),
    );
  }
}
