part of 'brick_toast.dart';

Color _toneInk(BrickColors colors, BrickTone tone) => switch (tone) {
  BrickTone.neutral => colors.primary,
  BrickTone.success => colors.success,
  BrickTone.warning => colors.warning,
  BrickTone.danger => colors.danger,
};

class _ClassicFace extends StatelessWidget {
  const new({required this.message, required this.icon, required this.tone});

  final String message;
  final IconData? icon;
  final BrickTone tone;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    final blur = tokens.materials.barBlur;
    final icon = this.icon;
    final ink = _toneInk(colors, tone);
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: tokens.radius.shape(tokens.radius.pill),
        shadows: tokens.depth.floating,
      ),
      child: ClipRSuperellipse(
        borderRadius: tokens.radius.pill,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: ColoredBox(
            color: colors.chrome,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: spacing.minTapTarget),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: spacing.md + spacing.xxs,
                  vertical: spacing.sm + spacing.xxs,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, color: ink, size: spacing.lg - spacing.xxs),
                      SizedBox(width: spacing.sm),
                    ],
                    Flexible(
                      child: Text(
                        message,
                        textAlign: TextAlign.center,
                        style: tokens.typography.label.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IslandFace extends StatelessWidget {
  const new({
    required this.message,
    required this.icon,
    required this.tone,
    required this.live,
  });

  final String message;
  final IconData? icon;
  final BrickTone tone;
  final bool live;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    final icon = this.icon;
    final ink = _toneInk(colors, tone);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: colors.surfaceRaised,
        shape: tokens.radius.shape(
          tokens.radius.pill,
          side: BorderSide(color: colors.separator, width: spacing.hairline),
        ),
        shadows: tokens.depth.floating,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: spacing.minTapTarget),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: spacing.md + spacing.xxs,
            vertical: spacing.sm + spacing.xxs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (live) ...[_LiveDot(color: ink), SizedBox(width: spacing.sm)],
              if (icon != null) ...[
                Icon(icon, color: ink, size: spacing.lg - spacing.xxs),
                SizedBox(width: spacing.sm),
              ],
              Flexible(
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: tokens.typography.label.copyWith(
                    color: colors.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiveDot extends StatefulWidget {
  const new({required this.color});

  final Color color;

  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = context.brick.motion;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _controller.duration = motion.celebrate;
    if (reduce) {
      _controller
        ..stop()
        ..value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final low = tokens.motion.pressOpacity;
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => Opacity(
          opacity:
              low +
              (1 - low) * tokens.motion.curve.transform(_controller.value),
          child: child,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color,
          ),
          child: SizedBox.square(dimension: tokens.spacing.sm),
        ),
      ),
    );
  }
}
