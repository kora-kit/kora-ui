import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

@immutable
class BrickColors {
  const new({
    required this.primary,
    required this.onPrimary,
    required this.surface,
    required this.surfaceRaised,
    required this.onSurface,
    required this.muted,
    required this.outline,
    required this.success,
    required this.warning,
    required this.danger,
    required this.onDanger,
    required this.scrim,
  });

  static const light = BrickColors(
    primary: Color(0xFFB4472E),
    onPrimary: Color(0xFFFFFFFF),
    surface: Color(0xFFFBF8F5),
    surfaceRaised: Color(0xFFFFFFFF),
    onSurface: Color(0xFF1F1A17),
    muted: Color(0xFF6B625C),
    outline: Color(0xFFD9D0C9),
    success: Color(0xFF2E7D4F),
    warning: Color(0xFF8A5A00),
    danger: Color(0xFFB3261E),
    onDanger: Color(0xFFFFFFFF),
    scrim: Color(0x66000000),
  );

  static const dark = BrickColors(
    primary: Color(0xFFFFB4A0),
    onPrimary: Color(0xFF5A1505),
    surface: Color(0xFF171310),
    surfaceRaised: Color(0xFF221C18),
    onSurface: Color(0xFFEDE0D9),
    muted: Color(0xFFB5A8A0),
    outline: Color(0xFF4A413B),
    success: Color(0xFF7FD6A0),
    warning: Color(0xFFF2C063),
    danger: Color(0xFFFFB4AB),
    onDanger: Color(0xFF690005),
    scrim: Color(0x99000000),
  );

  final Color primary;
  final Color onPrimary;
  final Color surface;
  final Color surfaceRaised;
  final Color onSurface;
  final Color muted;
  final Color outline;
  final Color success;
  final Color warning;
  final Color danger;
  final Color onDanger;
  final Color scrim;
}
