part of 'brick_avatar.dart';

class BrickAvatarGroup extends StatelessWidget {
  const new({
    required this.avatars,
    this.max = 4,
    this.size = BrickAvatarSize.medium,
    this.overflowText,
    this.overflowFormatter,
    this.semanticLabel,
    this.onRaised = false,
    super.key,
  }) : assert(max > 0, 'max must be positive'),
       assert(
         overflowText != null || overflowFormatter != null,
         'Pass overflowText or overflowFormatter',
       );

  final List<BrickAvatar> avatars;
  final int max;
  final BrickAvatarSize size;
  final String? overflowText;
  final String Function(int hidden)? overflowFormatter;
  final String? semanticLabel;
  final bool onRaised;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final ring = tokens.spacing.xxs;
    final dimension = BrickAvatar.dimensionOf(tokens, size) + ring * 2;
    final step = dimension * 2 / 3;
    final shown = avatars.length > max ? max - 1 : avatars.length;
    final hidden = avatars.length - shown;
    final overflow = hidden > 0
        ? overflowText ?? overflowFormatter?.call(hidden) ?? ''
        : null;
    final count = shown + (overflow == null ? 0 : 1);
    final ringColor = onRaised
        ? tokens.colors.surfaceRaised
        : tokens.colors.surface;
    return Semantics(
      container: true,
      label: semanticLabel,
      child: SizedBox(
        height: dimension,
        width: count == 0 ? 0 : dimension + step * (count - 1),
        child: Stack(
          children: [
            if (overflow != null)
              PositionedDirectional(
                start: step * shown,
                top: 0,
                child: _Ringed(
                  color: ringColor,
                  padding: ring,
                  child: _OverflowBubble(
                    text: overflow,
                    dimension: dimension - ring * 2,
                  ),
                ),
              ),
            for (var index = shown - 1; index >= 0; index--)
              PositionedDirectional(
                start: step * index,
                top: 0,
                child: _Ringed(
                  color: ringColor,
                  padding: ring,
                  child: avatars[index].sized(size, onRaised: onRaised),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Ringed extends StatelessWidget {
  const new({required this.color, required this.padding, required this.child});

  final Color color;
  final double padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    child: Padding(padding: EdgeInsets.all(padding), child: child),
  );
}

class _OverflowBubble extends StatelessWidget {
  const new({required this.text, required this.dimension});

  final String text;
  final double dimension;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.colors.surfaceContainerHigh,
          shape: BoxShape.circle,
        ),
        child: SizedBox.square(
          dimension: dimension,
          child: Padding(
            padding: EdgeInsets.all(dimension / 6),
            child: FittedBox(
              child: Text(
                text,
                maxLines: 1,
                textScaler: TextScaler.noScaling,
                style: tokens.typography.label.copyWith(
                  color: tokens.colors.onSurface,
                  fontFeatures: tokens.typography.mono.fontFeatures,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
