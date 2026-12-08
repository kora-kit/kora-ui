import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

@immutable
class BrickMotion {
  const new({
    this.fast = const Duration(milliseconds: 120),
    this.standard = const Duration(milliseconds: 220),
    this.slow = const Duration(milliseconds: 360),
    this.curve = Curves.easeOutCubic,
  });

  final Duration fast;
  final Duration standard;
  final Duration slow;
  final Curve curve;
}
