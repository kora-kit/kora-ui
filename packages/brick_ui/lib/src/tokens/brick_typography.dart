import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

@immutable
class BrickTypography {
  const new({
    this.display = const TextStyle(
      fontSize: 32,
      height: 1.2,
      fontWeight: FontWeight.w700,
    ),
    this.title = const TextStyle(
      fontSize: 22,
      height: 1.25,
      fontWeight: FontWeight.w600,
    ),
    this.heading = const TextStyle(
      fontSize: 18,
      height: 1.3,
      fontWeight: FontWeight.w600,
    ),
    this.body = const TextStyle(
      fontSize: 16,
      height: 1.45,
      fontWeight: FontWeight.w400,
    ),
    this.label = const TextStyle(
      fontSize: 14,
      height: 1.3,
      fontWeight: FontWeight.w600,
    ),
    this.caption = const TextStyle(
      fontSize: 12,
      height: 1.35,
      fontWeight: FontWeight.w400,
    ),
  });

  final TextStyle display;
  final TextStyle title;
  final TextStyle heading;
  final TextStyle body;
  final TextStyle label;
  final TextStyle caption;
}
