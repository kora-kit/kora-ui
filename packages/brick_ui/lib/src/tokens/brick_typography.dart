import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

@immutable
class BrickTypography {
  const new({
    this.hero = const TextStyle(
      fontSize: 48,
      height: 1.05,
      fontWeight: FontWeight.w700,
      letterSpacing: -1.2,
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    this.display = const TextStyle(
      fontSize: 34,
      height: 1.2,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.6,
    ),
    this.title1 = const TextStyle(
      fontSize: 28,
      height: 1.21,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.4,
    ),
    this.title = const TextStyle(
      fontSize: 22,
      height: 1.27,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
    ),
    this.title3 = const TextStyle(
      fontSize: 20,
      height: 1.25,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.25,
    ),
    this.heading = const TextStyle(
      fontSize: 17,
      height: 1.29,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.4,
    ),
    this.body = const TextStyle(
      fontSize: 17,
      height: 1.29,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.4,
    ),
    this.callout = const TextStyle(
      fontSize: 16,
      height: 1.31,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.3,
    ),
    this.subheadline = const TextStyle(
      fontSize: 15,
      height: 1.33,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.2,
    ),
    this.label = const TextStyle(
      fontSize: 14,
      height: 1.36,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.2,
    ),
    this.footnote = const TextStyle(
      fontSize: 13,
      height: 1.38,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.08,
    ),
    this.caption = const TextStyle(
      fontSize: 12,
      height: 1.33,
      fontWeight: FontWeight.w500,
    ),
    this.caption2 = const TextStyle(
      fontSize: 11,
      height: 1.18,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.06,
    ),
    this.mono = const TextStyle(
      fontFamily: 'Menlo',
      fontFamilyFallback: ['SF Mono', 'Roboto Mono', 'monospace'],
      fontSize: 12,
      height: 1.3,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.2,
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    this.eyebrow = const TextStyle(
      fontFamily: 'Menlo',
      fontFamilyFallback: ['SF Mono', 'Roboto Mono', 'monospace'],
      fontSize: 11,
      height: 1.3,
      fontWeight: FontWeight.w600,
      letterSpacing: 1.1,
    ),
  });

  final TextStyle hero;
  final TextStyle display;
  final TextStyle title1;
  final TextStyle title;
  final TextStyle title3;
  final TextStyle heading;
  final TextStyle body;
  final TextStyle callout;
  final TextStyle subheadline;
  final TextStyle label;
  final TextStyle footnote;
  final TextStyle caption;
  final TextStyle caption2;
  final TextStyle mono;
  final TextStyle eyebrow;

  TextStyle get largeTitle => display;
  TextStyle get title2 => title;
  TextStyle get headline => heading;
}
