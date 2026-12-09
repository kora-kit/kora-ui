import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickHero extends StatelessWidget {
  const new({
    required this.label,
    required this.figure,
    this.detail,
    this.side,
    this.action,
    super.key,
  });

  final String label;
  final String figure;
  final String? detail;
  final Widget? side;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final side = this.side;
    final action = this.action;
    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [colors.heroStart, colors.heroEnd],
          ),
          shape: tokens.radius.shape(tokens.radius.large),
          shadows: tokens.depth.card,
        ),
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _HeroText(
                      label: label,
                      figure: figure,
                      detail: detail,
                    ),
                  ),
                  if (side != null) ...[
                    SizedBox(width: tokens.spacing.md),
                    side,
                  ],
                ],
              ),
              if (action != null) ...[
                SizedBox(height: tokens.spacing.lg),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: action,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroText extends StatelessWidget {
  const new({required this.label, required this.figure, this.detail});

  final String label;
  final String figure;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final ink = tokens.colors.onHero;
    final type = tokens.typography;
    final detail = this.detail;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: type.subheadline.copyWith(
            color: ink,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: tokens.spacing.xs),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            figure,
            maxLines: 1,
            style: type.hero.copyWith(color: ink),
          ),
        ),
        if (detail != null) ...[
          SizedBox(height: tokens.spacing.xs),
          Text(detail, style: type.callout.copyWith(color: ink)),
        ],
      ],
    );
  }
}
