import 'package:brick_ui/src/feedback/brick_pressable.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

enum BrickCardTone { raised, sunken, tinted, hero }

class BrickCard extends StatelessWidget {
  const new({
    required this.child,
    this.tone = BrickCardTone.raised,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.padding,
    super.key,
  });

  final Widget child;
  final BrickCardTone tone;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticLabel;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final radius = tokens.radius.card;
    final ink = _ink(tokens);
    final inner = Padding(
      padding: padding ?? EdgeInsets.all(tokens.spacing.md),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: ink),
        child: IconTheme.merge(
          data: IconThemeData(color: ink),
          child: child,
        ),
      ),
    );
    final interactive = onTap != null || onLongPress != null;
    final surface = DecoratedBox(
      decoration: _decoration(tokens),
      child: interactive
          ? BrickPressable(
              onTap: onTap,
              onLongPress: onLongPress,
              semanticLabel: semanticLabel,
              borderRadius: radius,
              pressStyle: BrickPressStyle.none,
              child: inner,
            )
          : Material(
              type: MaterialType.transparency,
              shape: tokens.radius.shape(radius),
              clipBehavior: Clip.antiAlias,
              child: inner,
            ),
    );
    if (!interactive) {
      return Semantics(container: true, label: semanticLabel, child: surface);
    }
    return BrickPressScale(child: surface);
  }

  ShapeDecoration _decoration(BrickTokens tokens) {
    final colors = tokens.colors;
    final raised = tone == BrickCardTone.raised;
    final edge = raised && tokens.depth.cardEdge
        ? BorderSide(color: colors.separator, width: tokens.spacing.hairline)
        : BorderSide.none;
    return ShapeDecoration(
      shape: tokens.radius.shape(tokens.radius.card, side: edge),
      shadows: switch (tone) {
        BrickCardTone.raised => tokens.depth.card,
        BrickCardTone.hero => tokens.depth.raised,
        _ => null,
      },
      color: switch (tone) {
        BrickCardTone.raised => colors.surfaceRaised,
        BrickCardTone.sunken => colors.surfaceContainer,
        BrickCardTone.tinted => colors.primaryContainer,
        BrickCardTone.hero => null,
      },
      gradient: tone == BrickCardTone.hero
          ? LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [colors.heroStart, colors.heroEnd],
            )
          : null,
    );
  }

  Color _ink(BrickTokens tokens) => switch (tone) {
    BrickCardTone.hero => tokens.colors.onHero,
    BrickCardTone.tinted => tokens.colors.onPrimaryContainer,
    _ => tokens.colors.onSurface,
  };
}
