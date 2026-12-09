import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

enum BrickAccent { ember, cobalt, lagoon, violet }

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
    this.primaryContainer = const Color(0xFFE3EDFF),
    this.onPrimaryContainer = const Color(0xFF00337A),
    this.surfaceContainer = const Color(0xFFE8E8ED),
    this.surfaceContainerHigh = const Color(0xFFDCDCE2),
    this.successContainer = const Color(0xFFDDF5E3),
    this.warningContainer = const Color(0xFFFFF0CC),
    this.dangerContainer = const Color(0xFFFFE1DE),
    this.heroStart = const Color(0xFF0060DF),
    this.heroEnd = const Color(0xFF4A3BEA),
    this.onHero = const Color(0xFFFFFFFF),
    this.onHue = const Color(0xFFFFFFFF),
    this.tertiary = const Color(0xFF8A8A91),
    this.placeholder = const Color(0xFF8A8A91),
    this.separator = const Color(0x33555560),
    this.fill = const Color(0x1F767680),
    this.fillStrong = const Color(0x33767680),
    this.primaryTint = const Color(0x1F0060DF),
    this.bar = const Color(0xC7F7F7FA),
    this.chrome = const Color(0xD9FFFFFF),
    this.shadow = const Color(0xFF0B0B14),
    this.toggleOn = const Color(0xFF2DB84D),
    this.isDark = false,
  });

  static const light = BrickColors(
    primary: Color(0xFF0060DF),
    onPrimary: Color(0xFFFFFFFF),
    surface: Color(0xFFF2F2F6),
    surfaceRaised: Color(0xFFFFFFFF),
    onSurface: Color(0xFF0B0B0F),
    muted: Color(0xFF606066),
    outline: Color(0xFFD5D5DB),
    success: Color(0xFF1A7F37),
    warning: Color(0xFF975A00),
    danger: Color(0xFFD70F1F),
    onDanger: Color(0xFFFFFFFF),
    scrim: Color(0x52000000),
  );

  static const dark = BrickColors(
    primary: Color(0xFF4DA2FF),
    onPrimary: Color(0xFF00152F),
    surface: Color(0xFF000000),
    surfaceRaised: Color(0xFF1C1C1F),
    onSurface: Color(0xFFF5F5F7),
    muted: Color(0xFFA1A1A8),
    outline: Color(0xFF38383D),
    success: Color(0xFF34D16A),
    warning: Color(0xFFFFCB2E),
    danger: Color(0xFFFF6A60),
    onDanger: Color(0xFF2A0000),
    scrim: Color(0x8C000000),
    primaryContainer: Color(0xFF0F2E57),
    onPrimaryContainer: Color(0xFFD6E6FF),
    surfaceContainer: Color(0xFF2A2A2E),
    surfaceContainerHigh: Color(0xFF36363B),
    successContainer: Color(0xFF103A1E),
    warningContainer: Color(0xFF3D2E05),
    dangerContainer: Color(0xFF4A1210),
    heroStart: Color(0xFF106AFF),
    heroEnd: Color(0xFF5B4BFF),
    tertiary: Color(0xFF75757C),
    placeholder: Color(0xFF75757C),
    separator: Color(0x5C5C5C66),
    fill: Color(0x3D767680),
    fillStrong: Color(0x5C767680),
    primaryTint: Color(0x334DA2FF),
    bar: Color(0xC7161618),
    chrome: Color(0xCC2A2A2E),
    shadow: Color(0xFF000000),
    toggleOn: Color(0xFF34D16A),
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
    toggleOn: toggleOn,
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
    light: Color(0xFFC93716),
    lightContainer: Color(0xFFFFE3DA),
    lightOnContainer: Color(0xFF4A0F00),
    dark: Color(0xFFFF7A52),
    darkOnPrimary: Color(0xFF240600),
    darkContainer: Color(0xFF4F1C0E),
    heroStart: Color(0xFFD9380E),
    heroEnd: Color(0xFFD9265A),
  ),
  BrickAccent.cobalt => const _Accent(
    light: Color(0xFF0060DF),
    lightContainer: Color(0xFFE3EDFF),
    lightOnContainer: Color(0xFF00337A),
    dark: Color(0xFF4DA2FF),
    darkOnPrimary: Color(0xFF00152F),
    darkContainer: Color(0xFF0F2E57),
    heroStart: Color(0xFF106AFF),
    heroEnd: Color(0xFF5B4BFF),
  ),
  BrickAccent.lagoon => const _Accent(
    light: Color(0xFF00786E),
    lightContainer: Color(0xFFD5F5EF),
    lightOnContainer: Color(0xFF00332E),
    dark: Color(0xFF3FD3BE),
    darkOnPrimary: Color(0xFF00201C),
    darkContainer: Color(0xFF0B3A35),
    heroStart: Color(0xFF0D8273),
    heroEnd: Color(0xFF0E6FEC),
  ),
  BrickAccent.violet => const _Accent(
    light: Color(0xFF6A3DF0),
    lightContainer: Color(0xFFECE5FF),
    lightOnContainer: Color(0xFF250A75),
    dark: Color(0xFFA58BFF),
    darkOnPrimary: Color(0xFF14003D),
    darkContainer: Color(0xFF2D1F5E),
    heroStart: Color(0xFF7A55F2),
    heroEnd: Color(0xFFBE2ED7),
  ),
};
