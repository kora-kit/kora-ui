import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

@immutable
class BrickRadius {
  const new({
    this.control = const BorderRadius.all(Radius.circular(12)),
    this.card = const BorderRadius.all(Radius.circular(16)),
    this.sheet = const BorderRadius.vertical(top: Radius.circular(24)),
    this.pill = const BorderRadius.all(Radius.circular(999)),
  });

  final BorderRadius control;
  final BorderRadius card;
  final BorderRadius sheet;
  final BorderRadius pill;
}
