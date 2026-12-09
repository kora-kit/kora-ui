import 'package:brick_ui/src/tokens/brick_colors.dart';
import 'package:brick_ui/src/tokens/brick_depth.dart';
import 'package:brick_ui/src/tokens/brick_materials.dart';
import 'package:brick_ui/src/tokens/brick_motion.dart';
import 'package:brick_ui/src/tokens/brick_radius.dart';
import 'package:brick_ui/src/tokens/brick_spacing.dart';
import 'package:brick_ui/src/tokens/brick_typography.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class BrickTokens extends ThemeExtension<BrickTokens> {
  const new({
    required this.colors,
    this.spacing = const BrickSpacing(),
    this.radius = const BrickRadius(),
    this.typography = const BrickTypography(),
    this.motion = const BrickMotion(),
    this.depth = const BrickDepth(),
    this.materials = const BrickMaterials(),
  });

  factory forAccent(BrickAccent accent, Brightness brightness) => BrickTokens(
    colors: brightness == Brightness.dark
        ? BrickColors.darkFor(accent)
        : BrickColors.lightFor(accent),
    depth: brightness == Brightness.dark ? BrickDepth.dark : const BrickDepth(),
  );

  static const light = BrickTokens(colors: BrickColors.light);
  static const dark = BrickTokens(
    colors: BrickColors.dark,
    depth: BrickDepth.dark,
  );

  final BrickColors colors;
  final BrickSpacing spacing;
  final BrickRadius radius;
  final BrickTypography typography;
  final BrickMotion motion;
  final BrickDepth depth;
  final BrickMaterials materials;

  @override
  BrickTokens copyWith({
    BrickColors? colors,
    BrickSpacing? spacing,
    BrickRadius? radius,
    BrickTypography? typography,
    BrickMotion? motion,
    BrickDepth? depth,
    BrickMaterials? materials,
  }) {
    return BrickTokens(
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
  BrickTokens lerp(BrickTokens? other, double t) {
    if (other == null) return this;
    return t < 0.5 ? this : other;
  }
}

extension BrickTokensContext on BuildContext {
  BrickTokens get brick {
    final theme = Theme.of(this);
    return theme.extension<BrickTokens>() ??
        (theme.brightness == Brightness.dark
            ? BrickTokens.dark
            : BrickTokens.light);
  }
}
