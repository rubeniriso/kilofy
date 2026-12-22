import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/l10n/start_strings.dart';

/// Shows the first tips over Home, one at a time, lighting up the part of
/// the screen each one talks about. A target that is not on screen (Train on
/// a rest day) shows its tip without a light.
Future<void> showHomeTips(
  BuildContext context, {
  required List<GlobalKey> targets,
  required ScrollController scroll,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (context, _, _) => _HomeTips(targets: targets, scroll: scroll),
  );
}

class _HomeTips extends StatefulWidget {
  const _HomeTips({required this.targets, required this.scroll});

  final List<GlobalKey> targets;
  final ScrollController scroll;

  @override
  State<_HomeTips> createState() => _HomeTipsState();
}

class _HomeTipsState extends State<_HomeTips> {
  var _tip = 0;
  Rect? _light;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _show(0));
  }

  Future<void> _show(int tip) async {
    final key = widget.targets[tip];
    if (key.currentContext == null && tip > 0 && widget.scroll.hasClients) {
      // Below the part of the list that is built.
      widget.scroll.jumpTo(widget.scroll.position.maxScrollExtent);
      await WidgetsBinding.instance.endOfFrame;
    }
    final target = key.currentContext;
    if (target != null && target.mounted) {
      await Scrollable.ensureVisible(
        target,
        alignment: 0.5,
        duration: const Duration(milliseconds: 200),
      );
    }
    if (!mounted) {
      return;
    }
    final box = key.currentContext?.findRenderObject();
    setState(() {
      _tip = tip;
      _light = box is RenderBox && box.hasSize
          ? (box.localToGlobal(Offset.zero) & box.size).inflate(6)
          : null;
    });
  }

  void _next() {
    if (_tip == widget.targets.length - 1) {
      Navigator.pop(context);
    } else {
      _show(_tip + 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final screen = MediaQuery.sizeOf(context);
    final safe = MediaQuery.viewPaddingOf(context);
    final light = _light;
    final (title, body) = s.homeTips()[_tip];
    final last = _tip == widget.targets.length - 1;
    // The card goes on the side of the light with more room.
    final below = light != null && light.center.dy < screen.height / 2;
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _LightPainter(light: light, ring: scheme.primary),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          top: below ? light.bottom + 12 : safe.top + 16,
          bottom: light == null || below
              ? safe.bottom + 16
              : math.max(safe.bottom + 16, screen.height - light.top + 12),
          child: Align(
            alignment: light == null
                ? Alignment.center
                : below
                ? Alignment.topCenter
                : Alignment.bottomCenter,
            child: Material(
              key: const Key('home-tip'),
              color: scheme.surface,
              borderRadius: BorderRadius.circular(24),
              elevation: 3,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 12, 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Text(body, style: theme.textTheme.bodyLarge),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            s.tipOf(_tip + 1, widget.targets.length),
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        if (!last)
                          TextButton(
                            key: const Key('home-tip-skip'),
                            onPressed: () => Navigator.pop(context),
                            child: Text(s.tipSkip()),
                          ),
                        const SizedBox(width: 4),
                        FilledButton(
                          key: const Key('home-tip-next'),
                          onPressed: _next,
                          child: Text(last ? s.tipDone() : s.tipNext()),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LightPainter extends CustomPainter {
  const _LightPainter({required this.light, required this.ring});

  final Rect? light;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final shade = Paint()..color = Colors.black.withValues(alpha: 0.6);
    final everything = Path()..addRect(Offset.zero & size);
    final light = this.light;
    if (light == null) {
      canvas.drawPath(everything, shade);
      return;
    }
    final hole = RRect.fromRectAndRadius(light, const Radius.circular(24));
    canvas
      ..drawPath(
        Path.combine(
          PathOperation.difference,
          everything,
          Path()..addRRect(hole),
        ),
        shade,
      )
      ..drawRRect(
        hole,
        Paint()
          ..color = ring
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
  }

  @override
  bool shouldRepaint(_LightPainter oldDelegate) =>
      oldDelegate.light != light || oldDelegate.ring != ring;
}
