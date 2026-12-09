part of 'brick_button.dart';

class _BrickButtonContent extends StatelessWidget {
  const new({
    required this.label,
    required this.icon,
    required this.loading,
    required this.color,
    required this.style,
    this.badge,
  });

  final String label;
  final IconData? icon;
  final bool loading;
  final Color color;
  final TextStyle style;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final spacing = tokens.spacing;
    final icon = this.icon;
    final badge = this.badge;
    final iconSize = (style.fontSize ?? spacing.md) + spacing.xxs;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: iconSize, color: color),
          SizedBox(width: spacing.xs + spacing.xxs),
        ],
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: style.copyWith(color: color),
          ),
        ),
        if (badge != null) ...[
          SizedBox(width: spacing.sm),
          Flexible(child: badge),
        ],
      ],
    );
    return Stack(
      alignment: Alignment.center,
      children: [
        AnimatedOpacity(
          opacity: loading ? 0 : 1,
          duration: tokens.motion.fast,
          child: content,
        ),
        if (loading)
          IgnorePointer(
            child: SizedBox.square(
              dimension: iconSize,
              child: CircularProgressIndicator(
                strokeWidth: spacing.xxs,
                strokeCap: StrokeCap.round,
                color: color,
              ),
            ),
          ),
      ],
    );
  }
}

class _ButtonBadge extends StatelessWidget {
  const new({
    required this.label,
    required this.ink,
    required this.filled,
    required this.enabled,
  });

  final String label;
  final Color ink;
  final bool filled;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: filled
            ? ink.withValues(alpha: colors.fillStrong.a)
            : colors.surfaceRaised,
        shape: tokens.radius.shape(tokens.radius.pill),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: spacing.sm - spacing.xxs,
          vertical: spacing.xxs,
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: tokens.typography.mono.copyWith(color: ink),
        ),
      ),
    );
  }
}
