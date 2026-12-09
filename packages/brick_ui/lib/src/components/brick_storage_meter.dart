import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickStorageMeter extends StatelessWidget {
  const new({
    required this.label,
    required this.valueLabel,
    this.fraction,
    this.detail,
    super.key,
  });

  final String label;
  final String valueLabel;
  final double? fraction;
  final String? detail;

  double? get _shown {
    final fraction = this.fraction;
    if (fraction == null || !fraction.isFinite) return null;
    return fraction.clamp(0, 1).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final shown = _shown;
    final detail = this.detail;
    return Semantics(
      container: true,
      label: label,
      value: valueLabel,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: tokens.spacing.sm,
            children: [
              Text(
                label,
                style: tokens.typography.label.copyWith(
                  color: colors.onSurface,
                ),
              ),
              Text(
                valueLabel,
                style: tokens.typography.heading.copyWith(
                  color: colors.onSurface,
                ),
              ),
            ],
          ),
          if (shown != null) ...[
            SizedBox(height: tokens.spacing.sm),
            ClipRRect(
              borderRadius: tokens.radius.pill,
              child: LinearProgressIndicator(
                value: shown,
                minHeight: tokens.spacing.md - tokens.spacing.xs,
                color: colors.primary,
                backgroundColor: colors.surfaceContainerHigh,
              ),
            ),
          ],
          if (detail != null) ...[
            SizedBox(height: tokens.spacing.xs),
            Text(
              detail,
              style: tokens.typography.caption.copyWith(color: colors.muted),
            ),
          ],
        ],
      ),
    );
  }
}
