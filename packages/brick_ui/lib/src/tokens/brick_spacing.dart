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
    this.xxxl = 64,
    this.page = 20,
    this.minTapTarget = 48,
    this.controlHeight = 50,
    this.controlHeightSmall = 36,
    this.rowHeight = 52,
    this.barHeight = 52,
    this.tabBarHeight = 64,
    this.iconTile = 44,
    this.rowIcon = 30,
    this.gridTile = 120,
    this.ring = 168,
    this.hairline = 0.5,
  });

  final double xxs;
  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;
  final double xxxl;
  final double page;
  final double minTapTarget;
  final double controlHeight;
  final double controlHeightSmall;
  final double rowHeight;
  final double barHeight;
  final double tabBarHeight;
  final double iconTile;
  final double rowIcon;
  final double gridTile;
  final double ring;
  final double hairline;
}
