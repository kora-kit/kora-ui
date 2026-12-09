import 'package:brick_ui/src/components/brick_card.dart';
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
    final ink = tokens.colors.onHero;
    final detail = this.detail;
    final side = this.side;
    final action = this.action;
    return BrickCard(
      tone: BrickCardTone.hero,
      padding: EdgeInsets.all(tokens.spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: tokens.typography.label.copyWith(color: ink),
                    ),
                    SizedBox(height: tokens.spacing.xs),
                    Text(
                      figure,
                      style: tokens.typography.hero.copyWith(color: ink),
                    ),
                    if (detail != null) ...[
                      SizedBox(height: tokens.spacing.xs),
                      Text(
                        detail,
                        style: tokens.typography.body.copyWith(color: ink),
                      ),
                    ],
                  ],
                ),
              ),
              if (side != null) ...[SizedBox(width: tokens.spacing.md), side],
            ],
          ),
          if (action != null) ...[SizedBox(height: tokens.spacing.lg), action],
        ],
      ),
    );
  }
}
