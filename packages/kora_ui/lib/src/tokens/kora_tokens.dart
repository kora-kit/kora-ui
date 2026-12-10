import 'package:kora_ui/src/tokens/kora_colors.dart';
import 'package:kora_ui/src/tokens/kora_depth.dart';
import 'package:kora_ui/src/tokens/kora_materials.dart';
import 'package:kora_ui/src/tokens/kora_motion.dart';
import 'package:kora_ui/src/tokens/kora_radius.dart';
import 'package:kora_ui/src/tokens/kora_spacing.dart';
import 'package:kora_ui/src/tokens/kora_typography.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class KoraTokens extends ThemeExtension<KoraTokens> {
  const new({
    required this.colors,
    this.spacing = const KoraSpacing(),
    this.radius = const KoraRadius(),
    this.typography = const KoraTypography(),
    this.motion = const KoraMotion(),
    this.depth = const KoraDepth(),
    this.materials = const KoraMaterials(),
  });

  factory forAccent(KoraAccent accent, Brightness brightness) => KoraTokens(
    colors: brightness == Brightness.dark
        ? KoraColors.darkFor(accent)
        : KoraColors.lightFor(accent),
    depth: brightness == Brightness.dark ? KoraDepth.dark : const KoraDepth(),
  );

  static const light = KoraTokens(colors: KoraColors.light);
  static const dark = KoraTokens(
    colors: KoraColors.dark,
    depth: KoraDepth.dark,
  );

  final KoraColors colors;
  final KoraSpacing spacing;
  final KoraRadius radius;
  final KoraTypography typography;
  final KoraMotion motion;
  final KoraDepth depth;
  final KoraMaterials materials;

  @override
  KoraTokens copyWith({
    KoraColors? colors,
    KoraSpacing? spacing,
    KoraRadius? radius,
    KoraTypography? typography,
    KoraMotion? motion,
    KoraDepth? depth,
    KoraMaterials? materials,
  }) {
    return KoraTokens(
      colors: colors ?? this.colors,
      spacing: spacing ?? this.spacing,
      radius: radius ?? this.radius,
      typography: typography ?? this.typography,
      motion: motion ?? this.motion,
      depth: depth ?? this.depth,
      materials: materials ?? this.materials,
    );
  }

  @override
  KoraTokens lerp(KoraTokens? other, double t) {
    if (other == null) return this;
    return t < 0.5 ? this : other;
  }
}

extension KoraTokensContext on BuildContext {
  KoraTokens get kora {
    final theme = Theme.of(this);
    return theme.extension<KoraTokens>() ??
        (theme.brightness == Brightness.dark
            ? KoraTokens.dark
            : KoraTokens.light);
  }
}
