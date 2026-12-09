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
    final colors = tokens.colors;
    final decoration = BoxDecoration(
      borderRadius: tokens.radius.card,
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
    final content = Material(
      type: MaterialType.transparency,
      borderRadius: tokens.radius.card,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: decoration,
        child: Padding(
          padding: padding ?? EdgeInsets.all(tokens.spacing.md),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: _ink(tokens)),
            child: IconTheme.merge(
              data: IconThemeData(color: _ink(tokens)),
              child: child,
            ),
          ),
        ),
      ),
    );
    if (onTap == null && onLongPress == null) {
      return Semantics(container: true, label: semanticLabel, child: content);
    }
    return BrickPressable(
      onTap: onTap,
      onLongPress: onLongPress,
      semanticLabel: semanticLabel,
      borderRadius: tokens.radius.card,
      child: content,
    );
  }

  Color _ink(BrickTokens tokens) => switch (tone) {
    BrickCardTone.hero => tokens.colors.onHero,
    BrickCardTone.tinted => tokens.colors.onPrimaryContainer,
    _ => tokens.colors.onSurface,
  };
}
