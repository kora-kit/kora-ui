import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

@immutable
class BrickMotion {
  const new({
    this.fast = const Duration(milliseconds: 120),
    this.standard = const Duration(milliseconds: 220),
    this.slow = const Duration(milliseconds: 360),
    this.celebrate = const Duration(milliseconds: 900),
    this.curve = Curves.easeOutCubic,
    this.emphasized = const Cubic(0.05, 0.7, 0.1, 1),
    this.bounce = Curves.easeOutBack,
    this.pressScale = 0.95,
    this.snappy = const SpringDescription(mass: 1, stiffness: 900, damping: 45),
    this.springy = const SpringDescription(
      mass: 1,
      stiffness: 380,
      damping: 20,
    ),
  });

  final Duration fast;
  final Duration standard;
  final Duration slow;
  final Duration celebrate;
  final Curve curve;
  final Curve emphasized;
  final Curve bounce;
  final double pressScale;
  final SpringDescription snappy;
  final SpringDescription springy;
}
