import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'motion.dart';

/// Material 3 Expressive's wavy progress: what has passed is a wave, what is
/// left a plain line, with a gap between. For one thing in progress; use a
/// ScoreBar where there are several to count.
class WaveBar extends StatelessWidget {
  const WaveBar({
    required this.value,
    this.stroke = 4,
    this.moving = false,
    this.label,
    super.key,
  });

  final double value;
  final double stroke;

  /// The wave travels only while something is really running.
  final bool moving;
  final String? label;

  @override
  Widget build(BuildContext context) => _Wave(
    value: value,
    moving: moving,
    label: label,
    size: Size(double.infinity, stroke * 5),
    painter: (v, phase, wave, track) => _BarPainter(v, phase, wave, track, stroke),
  );
}

/// The same as a ring, round the time or the figure it is about.
class WaveRing extends StatelessWidget {
  const WaveRing({
    required this.value,
    this.size = 280,
    this.stroke = 14,
    this.moving = false,
    this.label,
    this.child,
    super.key,
  });

  final double value;
  final double size;
  final double stroke;
  final bool moving;
  final String? label;
  final Widget? child;

  @override
  Widget build(BuildContext context) => _Wave(
    value: value,
    moving: moving,
    label: label,
    size: Size.square(size),
    painter: (v, phase, wave, track) =>
        _RingPainter(v, phase, wave, track, stroke),
    child: child,
  );
}

class _Wave extends StatefulWidget {
  const _Wave({
    required this.value,
    required this.moving,
    required this.size,
    required this.painter,
    this.label,
    this.child,
  });

  final double value;
  final bool moving;
  final Size size;
  final CustomPainter Function(double, double, Color, Color) painter;
  final String? label;
  final Widget? child;

  @override
  State<_Wave> createState() => _WaveState();
}

class _WaveState extends State<_Wave> with SingleTickerProviderStateMixin {
  late final _phase = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  );

  void _run() {
    final go = widget.moving && !MediaQuery.disableAnimationsOf(context);
    if (go && !_phase.isAnimating) _phase.repeat();
    if (!go && _phase.isAnimating) _phase.stop();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  @override
  void didUpdateWidget(_Wave old) {
    super.didUpdateWidget(old);
    _run();
  }

  @override
  void dispose() {
    _phase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: widget.label,
      value: '${(widget.value * 100).round()}%',
      child: SizedBox.fromSize(
        size: widget.size,
        // A travelling wave repaints every frame; keep that to itself.
        child: RepaintBoundary(
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: widget.value.clamp(0.0, 1.0)),
            duration: Motion.of(context, Motion.standard),
            curve: Motion.move,
            builder: (context, v, child) => AnimatedBuilder(
              animation: _phase,
              builder: (context, child) => CustomPaint(
                painter: widget.painter(
                  v,
                  _phase.value,
                  scheme.primary,
                  scheme.surfaceContainerHighest,
                ),
                child: child,
              ),
              child: child,
            ),
            child: widget.child == null ? null : Center(child: widget.child),
          ),
        ),
      ),
    );
  }
}

Paint _line(double stroke, Color color) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..color = color;

class _BarPainter extends CustomPainter {
  _BarPainter(this.value, this.phase, this.wave, this.track, this.stroke);

  final double value;
  final double phase;
  final Color wave;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final start = stroke / 2;
    final end = size.width - stroke / 2;
    final at = start + (end - start) * value;
    final rest = value == 0 ? start : at + stroke + 4;
    if (rest <= end) {
      canvas.drawLine(Offset(rest, y), Offset(end, y), _line(stroke, track));
      // The stop: where the bar is going.
      canvas.drawCircle(Offset(end, y), stroke / 2, Paint()..color = wave);
    }
    if (value == 0) return;
    // Flat near both ends, so nearly full reads as full.
    final crest =
        stroke * .75 * (math.min(value, 1 - value) / .1).clamp(0.0, 1.0);
    final path = Path();
    for (var x = start; x <= at; x++) {
      final dy =
          crest *
          math.sin(((x - start) / (stroke * 7) - phase * 2) * 2 * math.pi);
      x == start ? path.moveTo(x, y + dy) : path.lineTo(x, y + dy);
    }
    canvas.drawPath(path, _line(stroke, wave));
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.value != value || old.phase != phase || old.wave != wave;
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.phase, this.wave, this.track, this.stroke);

  final double value;
  final double phase;
  final Color wave;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final r = size.shortestSide / 2 - stroke;
    const top = -math.pi / 2;
    final sweep = 2 * math.pi * value;
    final gap = stroke * 1.55 / r;
    final rest = 2 * math.pi - sweep - 2 * gap;
    if (value == 0) {
      canvas.drawCircle(centre, r, _line(stroke, track));
      return;
    }
    if (rest > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: centre, radius: r),
        top + sweep + gap,
        rest,
        false,
        _line(stroke, track),
      );
    }
    // A whole number of waves, so the full ring joins up.
    final waves = math.max(8, (2 * math.pi * r / (stroke * 4.2)).round());
    final crest =
        stroke / 3 * (math.min(value, 1 - value) / .1).clamp(0.0, 1.0);
    final path = Path();
    final steps = math.max(2, (sweep * 60).round());
    for (var i = 0; i <= steps; i++) {
      final a = sweep * i / steps;
      final out = r + crest * math.sin(a * waves - phase * 2 * math.pi);
      final p =
          centre + Offset(math.cos(top + a), math.sin(top + a)) * out;
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path, _line(stroke, wave));
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.phase != phase || old.wave != wave;
}
