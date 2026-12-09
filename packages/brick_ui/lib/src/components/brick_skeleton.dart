import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

enum BrickSkeletonShape { line, block, circle }

class BrickSkeleton extends StatefulWidget {
  const new({
    this.shape = BrickSkeletonShape.block,
    this.width,
    this.height,
    super.key,
  });

  const new line({this.width, this.height, super.key})
    : shape = BrickSkeletonShape.line;

  const new block({this.width, this.height, super.key})
    : shape = BrickSkeletonShape.block;

  const new circle({double? size, super.key})
    : shape = BrickSkeletonShape.circle,
      width = size,
      height = size;

  final BrickSkeletonShape shape;
  final double? width;
  final double? height;

  @override
  State<BrickSkeleton> createState() => _BrickSkeletonState();
}

class _BrickSkeletonState extends State<BrickSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) {
      _sweep
        ..stop()
        ..value = 0;
      return;
    }
    if (_sweep.isAnimating) return;
    final motion = context.brick.motion;
    _sweep.duration = motion.celebrate + motion.slow;
    _sweep.repeat();
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final spacing = tokens.spacing;
    final radius = tokens.radius;
    final scaler = MediaQuery.textScalerOf(context);
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final (width, height, corner) = switch (widget.shape) {
      BrickSkeletonShape.line => (
        widget.width ?? double.infinity,
        widget.height ?? scaler.scale(spacing.sm + spacing.xs),
        radius.pill,
      ),
      BrickSkeletonShape.block => (
        widget.width ?? double.infinity,
        widget.height ?? spacing.xxxl,
        radius.control,
      ),
      BrickSkeletonShape.circle => (
        widget.width ?? spacing.iconTile,
        widget.height ?? widget.width ?? spacing.iconTile,
        radius.pill,
      ),
    };
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
        child: AnimatedBuilder(
          animation: _sweep,
          builder: (context, _) =>
              _Shimmer(progress: _sweep.value, still: reduce, corner: corner),
        ),
      ),
    );
  }
}

class _Shimmer extends StatelessWidget {
  const new({
    required this.progress,
    required this.still,
    required this.corner,
  });

  final double progress;
  final bool still;
  final BorderRadius corner;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final shape = tokens.radius.shape(corner);
    if (still) {
      return DecoratedBox(
        decoration: ShapeDecoration(color: colors.fill, shape: shape),
      );
    }
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: shape,
        gradient: LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: [colors.fill, colors.fillStrong, colors.fill],
          transform: _SweepTransform(progress),
        ),
      ),
    );
  }
}

class _SweepTransform extends GradientTransform {
  const new(this.progress);

  final double progress;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final travel = bounds.width * (progress * 2 - 1);
    final signed = textDirection == TextDirection.rtl ? -travel : travel;
    return Matrix4.translationValues(signed, 0, 0);
  }
}

class BrickSkeletonRow extends StatelessWidget {
  const new({this.showIcon = true, this.showSubtitle = true, super.key});

  final bool showIcon;
  final bool showSubtitle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final spacing = tokens.spacing;
    return ExcludeSemantics(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: spacing.rowHeight),
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: spacing.md,
            vertical: spacing.sm + spacing.xxs,
          ),
          child: Row(
            children: [
              if (showIcon) ...[
                BrickSkeleton.block(
                  width: spacing.rowIcon,
                  height: spacing.rowIcon,
                ),
                SizedBox(width: spacing.md),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: EdgeInsetsDirectional.only(end: spacing.xxxl),
                      child: const BrickSkeleton.line(),
                    ),
                    if (showSubtitle) ...[
                      SizedBox(height: spacing.sm),
                      BrickSkeleton.line(width: spacing.gridTile),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
