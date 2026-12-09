import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

enum BrickTrendDirection { up, down, flat }

class BrickTrend extends StatelessWidget {
  const new({
    required this.direction,
    required this.label,
    this.upIsGood = true,
    super.key,
  });

  final BrickTrendDirection direction;
  final String label;
  final bool upIsGood;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    final good = switch (direction) {
      BrickTrendDirection.up => upIsGood,
      BrickTrendDirection.down => !upIsGood,
      BrickTrendDirection.flat => null,
    };
    final (ink, fill) = switch (good) {
      true => (colors.success, colors.successContainer),
      false => (colors.danger, colors.dangerContainer),
      null => (colors.onSurface, colors.surfaceContainerHigh),
    };
    final icon = switch (direction) {
      BrickTrendDirection.up => Icons.arrow_upward_rounded,
      BrickTrendDirection.down => Icons.arrow_downward_rounded,
      BrickTrendDirection.flat => Icons.remove_rounded,
    };
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: ShapeDecoration(color: fill, shape: const StadiumBorder()),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: spacing.sm,
            vertical: spacing.xxs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: spacing.md - spacing.xxs, color: ink),
              SizedBox(width: spacing.xxs),
              Flexible(
                child: Text(
                  label,
                  style: tokens.typography.caption.copyWith(
                    color: ink,
                    fontWeight: tokens.typography.label.fontWeight,
                    fontFeatures: tokens.typography.mono.fontFeatures,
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

class BrickStat extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    this.caption,
    this.trend,
    this.large = false,
    super.key,
  });

  final String label;
  final String value;
  final String? caption;
  final BrickTrend? trend;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final typography = tokens.typography;
    final caption = this.caption;
    final trend = this.trend;
    return Semantics(
      container: true,
      label: label,
      value: [value, ?caption, ?trend?.label].join(', '),
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: typography.eyebrow.copyWith(color: colors.muted),
          ),
          SizedBox(height: tokens.spacing.xs),
          Text(
            value,
            style: (large ? typography.display : typography.title1).copyWith(
              color: colors.onSurface,
              fontFeatures: typography.hero.fontFeatures,
            ),
          ),
          if (caption != null || trend != null) ...[
            SizedBox(height: tokens.spacing.xs),
            Wrap(
              spacing: tokens.spacing.sm,
              runSpacing: tokens.spacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ?trend,
                if (caption != null)
                  Text(
                    caption,
                    style: typography.footnote.copyWith(color: colors.muted),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class BrickStatGroup extends StatelessWidget {
  const new({required this.stats, this.semanticLabel, super.key});

  final List<BrickStat> stats;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final scaler = MediaQuery.textScalerOf(context);
    final edge = tokens.depth.cardEdge
        ? BorderSide(color: colors.separator, width: tokens.spacing.hairline)
        : BorderSide.none;
    return Semantics(
      container: true,
      label: semanticLabel,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: colors.surfaceRaised,
          shadows: tokens.depth.card,
          shape: tokens.radius.shape(tokens.radius.group, side: edge),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final perStat = scaler.scale(tokens.spacing.xxl * 2);
            final stacked =
                scaler.scale(1) >= 2 ||
                constraints.maxWidth < perStat * stats.length;
            return stacked ? _Stacked(stats: stats) : _Side(stats: stats);
          },
        ),
      ),
    );
  }
}

class _Side extends StatelessWidget {
  const new({required this.stats});

  final List<BrickStat> stats;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < stats.length; index++) ...[
            if (index > 0)
              Padding(
                padding: EdgeInsets.symmetric(vertical: tokens.spacing.md),
                child: SizedBox(
                  width: tokens.spacing.hairline,
                  child: ColoredBox(color: tokens.colors.separator),
                ),
              ),
            Expanded(child: _Cell(stat: stats[index])),
          ],
        ],
      ),
    );
  }
}

class _Stacked extends StatelessWidget {
  const new({required this.stats});

  final List<BrickStat> stats;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < stats.length; index++) ...[
          if (index > 0)
            Padding(
              padding: EdgeInsetsDirectional.only(start: tokens.spacing.md),
              child: SizedBox(
                height: tokens.spacing.hairline,
                child: ColoredBox(color: tokens.colors.separator),
              ),
            ),
          _Cell(stat: stats[index]),
        ],
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const new({required this.stat});

  final BrickStat stat;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.all(context.brick.spacing.md),
    child: Align(alignment: AlignmentDirectional.topStart, child: stat),
  );
}
