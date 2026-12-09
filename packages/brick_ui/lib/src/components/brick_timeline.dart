part of 'brick_steps.dart';

@immutable
class BrickTimelineEntry {
  const new({
    required this.title,
    this.state = BrickStepState.upcoming,
    this.time,
    this.body,
    this.icon,
    this.stateLabel,
  });

  final String title;
  final BrickStepState state;
  final String? time;
  final String? body;
  final IconData? icon;
  final String? stateLabel;
}

class BrickTimeline extends StatelessWidget {
  const new({required this.entries, this.semanticLabel, super.key});

  final List<BrickTimelineEntry> entries;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: semanticLabel,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < entries.length; index++)
          _TimelineRow(
            entry: entries[index],
            last: index == entries.length - 1,
          ),
      ],
    ),
  );
}

class _TimelineRow extends StatelessWidget {
  const new({required this.entry, required this.last});

  final BrickTimelineEntry entry;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final typography = tokens.typography;
    final time = entry.time;
    final body = entry.body;
    final dimension = tokens.spacing.lg;
    return Semantics(
      container: true,
      label: entry.title,
      value: [?entry.stateLabel, ?time, ?body].join(', '),
      excludeSemantics: true,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: dimension,
              child: Column(
                children: [
                  _TimelineMark(entry: entry, dimension: dimension),
                  if (!last)
                    Expanded(
                      child: SizedBox(
                        width: tokens.spacing.xxs,
                        child: ColoredBox(
                          color: entry.state == BrickStepState.done
                              ? colors.primary
                              : colors.fillStrong,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(width: tokens.spacing.md),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: last ? 0 : tokens.spacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.title,
                      style: typography.heading.copyWith(
                        color: entry.state == BrickStepState.upcoming
                            ? colors.muted
                            : colors.onSurface,
                      ),
                    ),
                    if (time != null)
                      Text(
                        time,
                        style: typography.mono.copyWith(color: colors.muted),
                      ),
                    if (body != null) ...[
                      SizedBox(height: tokens.spacing.xs),
                      Text(
                        body,
                        style: typography.subheadline.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineMark extends StatelessWidget {
  const new({required this.entry, required this.dimension});

  final BrickTimelineEntry entry;
  final double dimension;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final (fill, ink, side) = switch (entry.state) {
      BrickStepState.done => (
        colors.primary,
        colors.onPrimary,
        BorderSide.none,
      ),
      BrickStepState.current => (
        colors.primaryContainer,
        colors.onPrimaryContainer,
        BorderSide(color: colors.primary, width: tokens.spacing.xxs),
      ),
      BrickStepState.upcoming => (
        colors.surfaceRaised,
        colors.muted,
        BorderSide(color: colors.muted, width: tokens.spacing.xxs),
      ),
    };
    final icon =
        entry.icon ??
        (entry.state == BrickStepState.done ? Icons.check_rounded : null);
    return SizedBox.square(
      dimension: dimension,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: fill,
          shape: CircleBorder(side: side),
        ),
        child: icon == null
            ? null
            : Icon(icon, size: dimension * 2 / 3, color: ink),
      ),
    );
  }
}
