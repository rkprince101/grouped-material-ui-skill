import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

/// How things move. Every duration and curve comes from here.
abstract final class Motion {
  static const fast = Durations.short3; // 150: colour, opacity, icon
  static const quick = Durations.short4; // 200: a selection, a toggle
  static const medium = Durations.medium1; // 250: a piece changing shape
  static const standard = Durations.medium2; // 300: a panel or a page
  static const slow = Durations.long2; // 500: something worth noticing
  static const bar = Duration(milliseconds: 240); // the bar sliding away

  static const move = Easing.standard;
  static const enter = Easing.emphasizedDecelerate;
  static const exit = Easing.emphasizedAccelerate;

  /// Material 3 Expressive's fast spatial spring: for a small part that pops.
  static final spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 800,
    ratio: 0.6,
  );

  /// [duration], or none at all when the device asks for less motion.
  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}

/// What each kind of touch feels like: the same action always feels the same.
abstract final class Haptics {
  static void selection() => HapticFeedback.selectionClick(); // one of several
  static void tap() => HapticFeedback.lightImpact(); // a toggle
  static void press() => HapticFeedback.mediumImpact(); // start, pause
  static void warning() => HapticFeedback.heavyImpact(); // about to lose it
  static Future<void> success() async {
    await HapticFeedback.mediumImpact();
    await Future<void>.delayed(const Duration(milliseconds: 90));
    await HapticFeedback.lightImpact();
  }
}

/// Gives [child] a small spring "pop" each time [trigger] changes. Still on
/// first build and under reduced motion.
class SpringPop extends StatefulWidget {
  const SpringPop({required this.trigger, required this.child, super.key});

  final Object? trigger;
  final Widget child;

  @override
  State<SpringPop> createState() => _SpringPopState();
}

class _SpringPopState extends State<SpringPop>
    with SingleTickerProviderStateMixin {
  late final _scale = AnimationController.unbounded(vsync: this, value: 1);

  @override
  void didUpdateWidget(SpringPop old) {
    super.didUpdateWidget(old);
    if (old.trigger == widget.trigger) return;
    if (MediaQuery.disableAnimationsOf(context)) return;
    _scale.animateWith(SpringSimulation(Motion.spring, 0.82, 1, 0));
  }

  @override
  void dispose() {
    _scale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _scale, child: widget.child);
}

/// A circle that morphs into Material 3's scalloped "cookie": [morph] 0 is a
/// circle, 1 the full cookie, turned a little as it forms.
class CookieBorder extends OutlinedBorder {
  const CookieBorder({
    this.morph = 0,
    this.lobes = 9,
    this.depth = 0.12,
    super.side,
  });

  final double morph;
  final int lobes;
  final double depth;

  Path _path(Rect rect) {
    final radius = rect.shortestSide / 2;
    final m = morph.clamp(0.0, 1.2);
    final turn = m * math.pi / lobes;
    final path = Path();
    for (var i = 0; i <= 180; i++) {
      final a = 2 * math.pi * i / 180 - math.pi / 2;
      final dip = depth * m * (1 - math.cos(lobes * (a + turn))) / 2;
      final p =
          rect.center +
          Offset(math.cos(a), math.sin(a)) * (radius * (1 - dip));
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _path(rect);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _path(rect.deflate(side.strokeInset));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    canvas.drawPath(_path(rect.deflate(side.width / 2)), side.toPaint());
  }

  @override
  CookieBorder copyWith({BorderSide? side, double? morph}) => CookieBorder(
    morph: morph ?? this.morph,
    lobes: lobes,
    depth: depth,
    side: side ?? this.side,
  );

  @override
  ShapeBorder scale(double t) => copyWith(side: side.scale(t));

  @override
  bool operator ==(Object other) =>
      other is CookieBorder &&
      other.morph == morph &&
      other.lobes == lobes &&
      other.depth == depth &&
      other.side == side;

  @override
  int get hashCode => Object.hash(morph, lobes, depth, side);
}
