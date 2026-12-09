import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

@immutable
class BrickRadius {
  const new({
    this.small = const BorderRadius.all(Radius.circular(12)),
    this.control = const BorderRadius.all(Radius.circular(16)),
    this.card = const BorderRadius.all(Radius.circular(24)),
    this.large = const BorderRadius.all(Radius.circular(32)),
    this.sheet = const BorderRadius.vertical(top: Radius.circular(32)),
    this.pill = const BorderRadius.all(Radius.circular(999)),
  });

  final BorderRadius small;
  final BorderRadius control;
  final BorderRadius card;
  final BorderRadius large;
  final BorderRadius sheet;
  final BorderRadius pill;
}
