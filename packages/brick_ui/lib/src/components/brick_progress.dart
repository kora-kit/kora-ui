import 'package:brick_ui/src/components/brick_button.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickProgress extends StatelessWidget {
  const new({
    required this.label,
    this.value,
    this.detail,
    this.cancelLabel,
    this.onCancel,
    this.cancelling = false,
    this.spinner = false,
    super.key,
  });

  final String label;
  final double? value;
  final String? detail;
  final String? cancelLabel;
  final VoidCallback? onCancel;
  final bool cancelling;
  final bool spinner;

  double? get _fraction {
    final value = this.value;
    if (value == null || value.isNaN) return null;
    return value.clamp(0, 1).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    final detail = this.detail;
    final cancelLabel = this.cancelLabel;
    final fraction = _fraction;
    final spinning = spinner && fraction == null;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (spinning) ...[
                CircularProgressIndicator.adaptive(semanticsLabel: label),
                SizedBox(width: spacing.sm + spacing.xxs),
              ],
              Expanded(
                child: Text(
                  label,
                  style: tokens.typography.label.copyWith(
                    color: colors.onSurface,
                  ),
                ),
              ),
            ],
          ),
          if (!spinning) ...[
            SizedBox(height: spacing.xs + spacing.xxs),
            LinearProgressIndicator(
              value: fraction,
              minHeight: spacing.xs + spacing.xxs / 2,
              borderRadius: tokens.radius.pill,
              color: colors.primary,
              backgroundColor: colors.fillStrong,
              semanticsLabel: label,
            ),
          ],
          if (detail != null) ...[
            SizedBox(height: spacing.xs),
            Text(
              detail,
              style: tokens.typography.caption.copyWith(color: colors.muted),
            ),
          ],
          if (cancelLabel != null && onCancel != null) ...[
            SizedBox(height: spacing.xs),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: BrickButton(
                label: cancelLabel,
                variant: BrickButtonVariant.secondary,
                size: BrickButtonSize.medium,
                loading: cancelling,
                onPressed: onCancel,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
