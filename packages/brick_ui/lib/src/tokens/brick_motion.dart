import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';

@immutable
class BrickMotion {
  const new({
    this.fast = const Duration(milliseconds: 150),
    this.standard = const Duration(milliseconds: 280),
    this.slow = const Duration(milliseconds: 420),
    this.celebrate = const Duration(milliseconds: 900),
    this.curve = const Cubic(0.25, 0.1, 0.25, 1),
    this.emphasized = const Cubic(0.2, 0.9, 0.1, 1),
    this.bounce = const Cubic(0.34, 1.4, 0.5, 1),
    this.exit = const Cubic(0.4, 0, 1, 1),
    this.pressScale = 0.96,
    this.pressOpacity = 0.55,
    this.snappy = const SpringDescription(mass: 1, stiffness: 820, damping: 52),
    this.springy = const SpringDescription(
      mass: 1,
      stiffness: 420,
      damping: 24,
    ),
    this.smooth = const SpringDescription(mass: 1, stiffness: 260, damping: 32),
    this.gentle = const SpringDescription(mass: 1, stiffness: 140, damping: 24),
  });

  final Duration fast;
  final Duration standard;
  final Duration slow;
  final Duration celebrate;
  final Curve curve;
  final Curve emphasized;
  final Curve bounce;
  final Curve exit;
  final double pressScale;
  final double pressOpacity;
  final SpringDescription snappy;
  final SpringDescription springy;
  final SpringDescription smooth;
  final SpringDescription gentle;

  Curve springCurve(SpringDescription spring) => _SpringCurve(spring);
}

class _SpringCurve extends Curve {
  const new(this.spring);

  final SpringDescription spring;

  @override
  double transformInternal(double t) {
    final simulation = SpringSimulation(spring, 0, 1, 0);
    final settle = _settleTime(simulation);
    return simulation.x(t * settle);
  }

  double _settleTime(SpringSimulation simulation) {
    var time = 0.0;
    while (time < 3 && !simulation.isDone(time)) {
      time += 1 / 60;
    }
    return time == 0 ? 1 : time;
  }
}
