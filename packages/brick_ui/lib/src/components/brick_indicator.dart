import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickIndicator extends StatelessWidget {
  const new({
    required this.child,
    this.count,
    this.dot = false,
    this.semanticLabel,
    this.onRaised = false,
    super.key,
  });

  final Widget child;
  final String? count;
  final bool dot;
  final String? semanticLabel;
  final bool onRaised;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final count = this.count;
    final inset = -tokens.spacing.xs;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        if (count != null || dot)
          PositionedDirectional(
            top: inset,
            end: inset,
            child: Semantics(
              label: semanticLabel ?? count,
              excludeSemantics: true,
              child: _Badge(count: count, onRaised: onRaised),
            ),
          ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const new({required this.count, required this.onRaised});

  final String? count;
  final bool onRaised;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    final count = this.count;
    final minimum = count == null
        ? spacing.sm + spacing.xxs
        : spacing.md + spacing.xxs;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: onRaised ? colors.surfaceRaised : colors.surface,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: EdgeInsets.all(spacing.xxs),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: colors.danger,
            shape: const StadiumBorder(),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: minimum, minHeight: minimum),
            child: count == null
                ? null
                : Padding(
                    padding: EdgeInsets.symmetric(horizontal: spacing.xs),
                    child: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: Text(
                        count,
                        maxLines: 1,
                        style: tokens.typography.caption2.copyWith(
                          color: colors.onDanger,
                          fontWeight: tokens.typography.label.fontWeight,
                          fontFeatures: tokens.typography.mono.fontFeatures,
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
