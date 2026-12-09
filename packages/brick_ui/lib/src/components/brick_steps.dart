import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

part 'brick_timeline.dart';

enum BrickStepState { done, current, upcoming }

class BrickSteps extends StatelessWidget {
  const new({
    required this.labels,
    required this.current,
    this.stepSemantics,
    this.numberFormatter,
    this.semanticLabel,
    super.key,
  });

  final List<String> labels;
  final int current;
  final String Function(int index, BrickStepState state)? stepSemantics;
  final String Function(int number)? numberFormatter;
  final String? semanticLabel;

  BrickStepState stateOf(int index) => index < current
      ? BrickStepState.done
      : index == current
      ? BrickStepState.current
      : BrickStepState.upcoming;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final scaler = MediaQuery.textScalerOf(context);
    final minimum = scaler.scale(tokens.spacing.xxl + tokens.spacing.lg);
    final steps = [
      for (var index = 0; index < labels.length; index++)
        _Step(
          number: numberFormatter?.call(index + 1) ?? '${index + 1}',
          label: labels[index],
          state: stateOf(index),
          semantics: stepSemantics?.call(index, stateOf(index)),
          leading: index == 0 ? null : stateOf(index - 1),
          trailing: index == labels.length - 1 ? null : stateOf(index),
        ),
    ];
    return Semantics(
      container: true,
      label: semanticLabel,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final fits =
              constraints.hasBoundedWidth &&
              constraints.maxWidth >= minimum * labels.length;
          final row = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final step in steps)
                if (fits)
                  Expanded(child: step)
                else
                  SizedBox(width: minimum, child: step),
            ],
          );
          return fits
              ? row
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: row,
                );
        },
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const new({
    required this.number,
    required this.label,
    required this.state,
    required this.semantics,
    required this.leading,
    required this.trailing,
  });

  final String number;
  final String label;
  final BrickStepState state;
  final String? semantics;
  final BrickStepState? leading;
  final BrickStepState? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final dimension = tokens.spacing.xl;
    return Semantics(
      container: true,
      label: semantics ?? label,
      excludeSemantics: true,
      child: Column(
        children: [
          SizedBox(
            height: dimension,
            child: Row(
              children: [
                Expanded(child: _Link(state: leading)),
                _StepMark(state: state, number: number, dimension: dimension),
                Expanded(child: _Link(state: trailing)),
              ],
            ),
          ),
          SizedBox(height: tokens.spacing.sm),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: tokens.spacing.xs),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: tokens.typography.footnote.copyWith(
                color: state == BrickStepState.upcoming
                    ? colors.muted
                    : colors.onSurface,
                fontWeight: state == BrickStepState.current
                    ? tokens.typography.label.fontWeight
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Link extends StatelessWidget {
  const new({required this.state});

  final BrickStepState? state;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final state = this.state;
    if (state == null) return const SizedBox.shrink();
    final filled = state == BrickStepState.done;
    return Center(
      child: SizedBox(
        height: tokens.spacing.xxs,
        width: double.infinity,
        child: ColoredBox(
          color: filled ? tokens.colors.primary : tokens.colors.fillStrong,
        ),
      ),
    );
  }
}

class _StepMark extends StatelessWidget {
  const new({
    required this.state,
    required this.number,
    required this.dimension,
  });

  final BrickStepState state;
  final String number;
  final double dimension;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final (fill, ink, side) = switch (state) {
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
        colors.surfaceContainer,
        colors.muted,
        BorderSide(color: colors.muted, width: tokens.spacing.hairline * 2),
      ),
    };
    return SizedBox.square(
      dimension: dimension,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: fill,
          shape: CircleBorder(side: side),
        ),
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing.sm),
          child: FittedBox(
            child: state == BrickStepState.done
                ? Icon(Icons.check_rounded, color: ink, size: dimension)
                : Text(
                    number,
                    textScaler: TextScaler.noScaling,
                    style: tokens.typography.label.copyWith(
                      color: ink,
                      fontFeatures: tokens.typography.mono.fontFeatures,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
