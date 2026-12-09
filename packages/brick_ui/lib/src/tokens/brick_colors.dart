import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

enum BrickAccent { ember, cobalt, lagoon, violet }

enum BrickHue { accent, ember, cobalt, lagoon, violet, amber, rose, slate }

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
    this.primaryContainer = const Color(0xFFFFDBD1),
    this.onPrimaryContainer = const Color(0xFF3B0A00),
    this.surfaceContainer = const Color(0xFFF0EDE8),
    this.surfaceContainerHigh = const Color(0xFFE7E2DB),
    this.successContainer = const Color(0xFFD5F2DF),
    this.warningContainer = const Color(0xFFFCE7C2),
    this.dangerContainer = const Color(0xFFFFDAD6),
    this.heroStart = const Color(0xFFB8432A),
    this.heroEnd = const Color(0xFF8E3A63),
    this.onHero = const Color(0xFFFFFFFF),
    this.onHue = const Color(0xFFFFFFFF),
  });

  static const light = BrickColors(
    primary: Color(0xFFB8432A),
    onPrimary: Color(0xFFFFFFFF),
    surface: Color(0xFFF7F5F2),
    surfaceRaised: Color(0xFFFFFFFF),
    onSurface: Color(0xFF1A1714),
    muted: Color(0xFF615952),
    outline: Color(0xFFD8D1C8),
    success: Color(0xFF2E7D4F),
    warning: Color(0xFF8A5A00),
    danger: Color(0xFFB3261E),
    onDanger: Color(0xFFFFFFFF),
    scrim: Color(0x66000000),
  );

  static const dark = BrickColors(
    primary: Color(0xFFFFB59E),
    onPrimary: Color(0xFF561F0F),
    surface: Color(0xFF12100E),
    surfaceRaised: Color(0xFF1D1A17),
    onSurface: Color(0xFFF2ECE6),
    muted: Color(0xFFB4AAA1),
    outline: Color(0xFF4A433C),
    success: Color(0xFF7FD6A0),
    warning: Color(0xFFF2C063),
    danger: Color(0xFFFFB4AB),
    onDanger: Color(0xFF690005),
    scrim: Color(0x99000000),
    primaryContainer: Color(0xFF73301B),
    onPrimaryContainer: Color(0xFFFFDBD1),
    surfaceContainer: Color(0xFF26221E),
    surfaceContainerHigh: Color(0xFF322D28),
    successContainer: Color(0xFF173A26),
    warningContainer: Color(0xFF3D2C06),
    dangerContainer: Color(0xFF4A1512),
  );

  static BrickColors lightFor(BrickAccent accent) {
    final a = _accentOf(accent);
    return light.withAccent(
      primary: a.light,
      onPrimary: const Color(0xFFFFFFFF),
      primaryContainer: a.lightContainer,
      onPrimaryContainer: a.lightOnContainer,
      heroStart: a.heroStart,
      heroEnd: a.heroEnd,
    );
  }

  static BrickColors darkFor(BrickAccent accent) {
    final a = _accentOf(accent);
    return dark.withAccent(
      primary: a.dark,
      onPrimary: a.darkOnPrimary,
      primaryContainer: a.darkContainer,
      onPrimaryContainer: a.lightContainer,
      heroStart: a.heroStart,
      heroEnd: a.heroEnd,
    );
  }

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
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color successContainer;
  final Color warningContainer;
  final Color dangerContainer;
  final Color heroStart;
  final Color heroEnd;
  final Color onHero;
  final Color onHue;

  Color hue(BrickHue hue) => switch (hue) {
    BrickHue.accent => heroStart,
    BrickHue.ember => const Color(0xFFB8432A),
    BrickHue.cobalt => const Color(0xFF2F5BEA),
    BrickHue.lagoon => const Color(0xFF0B7A70),
    BrickHue.violet => const Color(0xFF6B4EFF),
    BrickHue.amber => const Color(0xFF9A5B00),
    BrickHue.rose => const Color(0xFFC0365E),
    BrickHue.slate => const Color(0xFF56606B),
  };

  BrickColors withAccent({
    required Color primary,
    required Color onPrimary,
    required Color primaryContainer,
    required Color onPrimaryContainer,
    required Color heroStart,
    required Color heroEnd,
  }) => BrickColors(
    primary: primary,
    onPrimary: onPrimary,
    surface: surface,
    surfaceRaised: surfaceRaised,
    onSurface: onSurface,
    muted: muted,
    outline: outline,
    success: success,
    warning: warning,
    danger: danger,
    onDanger: onDanger,
    scrim: scrim,
    primaryContainer: primaryContainer,
    onPrimaryContainer: onPrimaryContainer,
    surfaceContainer: surfaceContainer,
    surfaceContainerHigh: surfaceContainerHigh,
    successContainer: successContainer,
    warningContainer: warningContainer,
    dangerContainer: dangerContainer,
    heroStart: heroStart,
    heroEnd: heroEnd,
    onHero: onHero,
    onHue: onHue,
  );
}

@immutable
class _Accent {
  const new({
    required this.light,
    required this.lightContainer,
    required this.lightOnContainer,
    required this.dark,
    required this.darkOnPrimary,
    required this.darkContainer,
    required this.heroStart,
    required this.heroEnd,
  });

  final Color light;
  final Color lightContainer;
  final Color lightOnContainer;
  final Color dark;
  final Color darkOnPrimary;
  final Color darkContainer;
  final Color heroStart;
  final Color heroEnd;
}

_Accent _accentOf(BrickAccent accent) => switch (accent) {
  BrickAccent.ember => const _Accent(
    light: Color(0xFFB8432A),
    lightContainer: Color(0xFFFFDBD1),
    lightOnContainer: Color(0xFF3B0A00),
    dark: Color(0xFFFFB59E),
    darkOnPrimary: Color(0xFF561F0F),
    darkContainer: Color(0xFF73301B),
    heroStart: Color(0xFFB8432A),
    heroEnd: Color(0xFF8E3A63),
  ),
  BrickAccent.cobalt => const _Accent(
    light: Color(0xFF2F5BEA),
    lightContainer: Color(0xFFDCE1FF),
    lightOnContainer: Color(0xFF00164F),
    dark: Color(0xFFB4C5FF),
    darkOnPrimary: Color(0xFF002A7D),
    darkContainer: Color(0xFF1C3FA8),
    heroStart: Color(0xFF2F5BEA),
    heroEnd: Color(0xFF4B32C8),
  ),
  BrickAccent.lagoon => const _Accent(
    light: Color(0xFF0B7A70),
    lightContainer: Color(0xFFA6F2E6),
    lightOnContainer: Color(0xFF00201C),
    dark: Color(0xFF7FDCCD),
    darkOnPrimary: Color(0xFF003731),
    darkContainer: Color(0xFF005048),
    heroStart: Color(0xFF0B7A70),
    heroEnd: Color(0xFF115C8A),
  ),
  BrickAccent.violet => const _Accent(
    light: Color(0xFF6B4EFF),
    lightContainer: Color(0xFFE5DEFF),
    lightOnContainer: Color(0xFF1E0066),
    dark: Color(0xFFCBBEFF),
    darkOnPrimary: Color(0xFF2E0E9E),
    darkContainer: Color(0xFF4A2FD6),
    heroStart: Color(0xFF6B4EFF),
    heroEnd: Color(0xFF9A36C9),
  ),
};
