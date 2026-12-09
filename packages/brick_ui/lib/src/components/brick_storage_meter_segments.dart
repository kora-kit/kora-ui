part of 'brick_storage_meter.dart';

double _clampFraction(double fraction) =>
    fraction.isFinite ? fraction.clamp(0, 1).toDouble() : 0;

class _SegmentBar extends StatelessWidget {
  const new({required this.segments});

  final List<BrickMeterSegment> segments;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final gap = tokens.spacing.xxs;
    return ClipRSuperellipse(
      borderRadius: tokens.radius.pill,
      child: ColoredBox(
        color: colors.fillStrong,
        child: SizedBox(
          height: tokens.spacing.sm,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final total = constraints.maxWidth;
              var used = 0.0;
              final widths = <double>[];
              for (final segment in segments) {
                final share = _clampFraction(segment.fraction);
                final next = (used + share).clamp(0, 1).toDouble();
                widths.add((next - used) * total);
                used = next;
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < segments.length; i++)
                    if (widths[i] > 0)
                      Padding(
                        padding: EdgeInsetsDirectional.only(
                          end: i == segments.length - 1 ? 0 : gap,
                        ),
                        child: SizedBox(
                          width: (widths[i] - gap).clamp(0, total).toDouble(),
                          child: ColoredBox(color: colors.hue(segments[i].hue)),
                        ),
                      ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const new({required this.segments});

  final List<BrickMeterSegment> segments;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    return Wrap(
      spacing: spacing.md,
      runSpacing: spacing.xs,
      children: [
        for (final segment in segments)
          if (segment.label case final label?)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.hue(segment.hue),
                  ),
                  child: SizedBox.square(dimension: spacing.sm),
                ),
                SizedBox(width: spacing.xs + spacing.xxs),
                Flexible(
                  child: Text(
                    label,
                    style: tokens.typography.footnote.copyWith(
                      color: colors.muted,
                    ),
                  ),
                ),
              ],
            ),
      ],
    );
  }
}
