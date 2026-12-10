import 'package:kora_ui/src/feedback/kora_pressable.dart';
import 'package:kora_ui/src/tokens/kora_tokens.dart';
import 'package:material_ui/material_ui.dart';

enum KoraCardTone { raised, sunken, tinted, hero }

class KoraCard extends StatelessWidget {
  const new({
    required this.child,
    this.tone = KoraCardTone.raised,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.padding,
    super.key,
  });

  final Widget child;
  final KoraCardTone tone;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticLabel;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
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
          ? KoraPressable(
              onTap: onTap,
              onLongPress: onLongPress,
              semanticLabel: semanticLabel,
              borderRadius: radius,
              pressStyle: KoraPressStyle.none,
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
    return KoraPressScale(child: surface);
  }

  ShapeDecoration _decoration(KoraTokens tokens) {
    final colors = tokens.colors;
    final raised = tone == KoraCardTone.raised;
    final edge = raised && tokens.depth.cardEdge
        ? BorderSide(color: colors.separator, width: tokens.spacing.hairline)
        : BorderSide.none;
    return ShapeDecoration(
      shape: tokens.radius.shape(tokens.radius.card, side: edge),
      shadows: switch (tone) {
        KoraCardTone.raised => tokens.depth.card,
        KoraCardTone.hero => tokens.depth.raised,
        _ => null,
      },
      color: switch (tone) {
        KoraCardTone.raised => colors.surfaceRaised,
        KoraCardTone.sunken => colors.surfaceContainer,
        KoraCardTone.tinted => colors.primaryContainer,
        KoraCardTone.hero => null,
      },
      gradient: tone == KoraCardTone.hero
          ? LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [colors.heroStart, colors.heroEnd],
            )
          : null,
    );
  }

  Color _ink(KoraTokens tokens) => switch (tone) {
    KoraCardTone.hero => tokens.colors.onHero,
    KoraCardTone.tinted => tokens.colors.onPrimaryContainer,
    _ => tokens.colors.onSurface,
  };
}
