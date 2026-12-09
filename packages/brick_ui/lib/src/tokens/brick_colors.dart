import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

enum BrickAccent { ember, cobalt, lagoon, violet, amber }

enum BrickHue {
  accent,
  ember,
  cobalt,
  lagoon,
  violet,
  amber,
  rose,
  slate,
  green,
  indigo,
}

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
    this.primaryContainer = const Color(0xFFFFE4DD),
    this.onPrimaryContainer = const Color(0xFF4A1206),
    this.surfaceContainer = const Color(0xFFEFEDE8),
    this.surfaceContainerHigh = const Color(0xFFE4E1DA),
    this.successContainer = const Color(0xFFDDF5E3),
    this.warningContainer = const Color(0xFFFFF0CC),
    this.dangerContainer = const Color(0xFFFFE1DE),
    this.heroStart = const Color(0xFFD43D20),
    this.heroEnd = const Color(0xFFB8322A),
    this.onHero = const Color(0xFFFFFFFF),
    this.onHue = const Color(0xFFFFFFFF),
    this.tertiary = const Color(0xFF8C8882),
    this.placeholder = const Color(0xFF8C8882),
    this.separator = const Color(0x2E3C3A36),
    this.fill = const Color(0x1F78716C),
    this.fillStrong = const Color(0x3378716C),
    this.primaryTint = const Color(0x1FCB3B1F),
    this.bar = const Color(0xC7F7F6F3),
    this.chrome = const Color(0xD9FFFFFF),
    this.shadow = const Color(0xFF1C1712),
    this.toggleOn = const Color(0xFFCB3B1F),
    this.isDark = false,
  });

  static const light = BrickColors(
    primary: Color(0xFFCB3B1F),
    onPrimary: Color(0xFFFFFFFF),
    surface: Color(0xFFF7F6F3),
    surfaceRaised: Color(0xFFFFFFFF),
    onSurface: Color(0xFF0E1013),
    muted: Color(0xFF6B6862),
    outline: Color(0xFFDDD9D2),
    success: Color(0xFF15803D),
    warning: Color(0xFF975A00),
    danger: Color(0xFFC81E1E),
    onDanger: Color(0xFFFFFFFF),
    scrim: Color(0x520E1013),
  );

  static const dark = BrickColors(
    primary: Color(0xFFE2593E),
    onPrimary: Color(0xFF0E1013),
    surface: Color(0xFF0E1013),
    surfaceRaised: Color(0xFF1A1C20),
    onSurface: Color(0xFFF4F4F5),
    muted: Color(0xFFA1A3A8),
    outline: Color(0xFF33363C),
    success: Color(0xFF34D17A),
    warning: Color(0xFFF5B83D),
    danger: Color(0xFFFF6B5E),
    onDanger: Color(0xFF2A0000),
    scrim: Color(0x99000000),
    primaryContainer: Color(0xFF4A1A10),
    onPrimaryContainer: Color(0xFFFFE4DD),
    surfaceContainer: Color(0xFF25282D),
    surfaceContainerHigh: Color(0xFF30343A),
    successContainer: Color(0xFF0F3A22),
    warningContainer: Color(0xFF3D2E05),
    dangerContainer: Color(0xFF4A1210),
    tertiary: Color(0xFF6E7178),
    placeholder: Color(0xFF6E7178),
    separator: Color(0x5C4A4D55),
    fill: Color(0x3D8E9099),
    fillStrong: Color(0x5C8E9099),
    primaryTint: Color(0x33E2593E),
    bar: Color(0xC70E1013),
    chrome: Color(0xCC25282D),
    shadow: Color(0xFF000000),
    toggleOn: Color(0xFFE2593E),
    isDark: true,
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
  final Color tertiary;
  final Color placeholder;
  final Color separator;
  final Color fill;
  final Color fillStrong;
  final Color primaryTint;
  final Color bar;
  final Color chrome;
  final Color shadow;
  final Color toggleOn;
  final bool isDark;

  Color hue(BrickHue hue) => switch (hue) {
    BrickHue.accent => heroStart,
    BrickHue.ember => const Color(0xFFE8522E),
    BrickHue.cobalt => const Color(0xFF1F7BF2),
    BrickHue.lagoon => const Color(0xFF0E9F8F),
    BrickHue.violet => const Color(0xFF7A55F2),
    BrickHue.amber => const Color(0xFFCC820B),
    BrickHue.rose => const Color(0xFFF0386B),
    BrickHue.slate => const Color(0xFF8A8A93),
    BrickHue.green => const Color(0xFF28A645),
    BrickHue.indigo => const Color(0xFF5552D9),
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
    tertiary: tertiary,
    placeholder: placeholder,
    separator: separator,
    fill: fill,
    fillStrong: fillStrong,
    primaryTint: primary.withValues(alpha: isDark ? 0.2 : 0.12),
    bar: bar,
    chrome: chrome,
    shadow: shadow,
    toggleOn: primary,
    isDark: isDark,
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
    light: Color(0xFFCB3B1F),
    lightContainer: Color(0xFFFFE4DD),
    lightOnContainer: Color(0xFF4A1206),
    dark: Color(0xFFE2593E),
    darkOnPrimary: Color(0xFF0E1013),
    darkContainer: Color(0xFF4A1A10),
    heroStart: Color(0xFFD43D20),
    heroEnd: Color(0xFFB8322A),
  ),
  BrickAccent.cobalt => const _Accent(
    light: Color(0xFF0275B0),
    lightContainer: Color(0xFFDDF1FC),
    lightOnContainer: Color(0xFF00304A),
    dark: Color(0xFF1A9BE0),
    darkOnPrimary: Color(0xFF0E1013),
    darkContainer: Color(0xFF0B3550),
    heroStart: Color(0xFF027AB8),
    heroEnd: Color(0xFF3B55D9),
  ),
  BrickAccent.lagoon => const _Accent(
    light: Color(0xFF0B7E58),
    lightContainer: Color(0xFFD6F5E8),
    lightOnContainer: Color(0xFF00301F),
    dark: Color(0xFF10B981),
    darkOnPrimary: Color(0xFF0E1013),
    darkContainer: Color(0xFF0B3A2A),
    heroStart: Color(0xFF0C855D),
    heroEnd: Color(0xFF0B7A7A),
  ),
  BrickAccent.violet => const _Accent(
    light: Color(0xFF575BF0),
    lightContainer: Color(0xFFE5E6FD),
    lightOnContainer: Color(0xFF1B1C6B),
    dark: Color(0xFF8486F5),
    darkOnPrimary: Color(0xFF0E1013),
    darkContainer: Color(0xFF262866),
    heroStart: Color(0xFF5E61F1),
    heroEnd: Color(0xFF7A45D9),
  ),
  BrickAccent.amber => const _Accent(
    light: Color(0xFFA75C05),
    lightContainer: Color(0xFFFCEBCF),
    lightOnContainer: Color(0xFF3D2200),
    dark: Color(0xFFE08A1A),
    darkOnPrimary: Color(0xFF0E1013),
    darkContainer: Color(0xFF42290A),
    heroStart: Color(0xFFAF6005),
    heroEnd: Color(0xFFB8461F),
  ),
};
