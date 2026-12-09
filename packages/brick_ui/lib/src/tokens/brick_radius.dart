import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

@immutable
class BrickRadius {
  const new({
    this.tiny = const BorderRadius.all(Radius.circular(6)),
    this.small = const BorderRadius.all(Radius.circular(10)),
    this.control = const BorderRadius.all(Radius.circular(14)),
    this.card = const BorderRadius.all(Radius.circular(24)),
    this.group = const BorderRadius.all(Radius.circular(18)),
    this.large = const BorderRadius.all(Radius.circular(28)),
    this.sheet = const BorderRadius.vertical(top: Radius.circular(28)),
    this.pill = const BorderRadius.all(Radius.circular(999)),
  });

  final BorderRadius tiny;
  final BorderRadius small;
  final BorderRadius control;
  final BorderRadius card;
  final BorderRadius group;
  final BorderRadius large;
  final BorderRadius sheet;
  final BorderRadius pill;

  ShapeBorder shape(BorderRadius radius, {BorderSide side = BorderSide.none}) =>
      RoundedSuperellipseBorder(borderRadius: radius, side: side);
}
