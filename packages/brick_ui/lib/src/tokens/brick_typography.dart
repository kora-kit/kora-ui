import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

@immutable
class BrickTypography {
  const new({
    this.hero = const TextStyle(
      fontSize: 40,
      height: 1.05,
      fontWeight: FontWeight.w800,
      letterSpacing: -1.2,
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    this.display = const TextStyle(
      fontSize: 30,
      height: 1.1,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.6,
    ),
    this.title = const TextStyle(
      fontSize: 22,
      height: 1.2,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
    ),
    this.heading = const TextStyle(
      fontSize: 17,
      height: 1.3,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.2,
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
      fontWeight: FontWeight.w500,
    ),
    this.mono = const TextStyle(
      fontFamily: 'monospace',
      fontFamilyFallback: ['Menlo', 'Roboto Mono', 'Courier'],
      fontSize: 12,
      height: 1.3,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.6,
      fontFeatures: [FontFeature.tabularFigures()],
    ),
  });

  final TextStyle hero;
  final TextStyle display;
  final TextStyle title;
  final TextStyle heading;
  final TextStyle body;
  final TextStyle label;
  final TextStyle caption;
  final TextStyle mono;
}
