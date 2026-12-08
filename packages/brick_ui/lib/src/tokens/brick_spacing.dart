import 'package:flutter/foundation.dart';

@immutable
class BrickSpacing {
  const new({
    this.xxs = 2,
    this.xs = 4,
    this.sm = 8,
    this.md = 16,
    this.lg = 24,
    this.xl = 32,
    this.xxl = 48,
    this.minTapTarget = 48,
    this.gridTile = 120,
  });

  final double xxs;
  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;
  final double minTapTarget;
  final double gridTile;
}
