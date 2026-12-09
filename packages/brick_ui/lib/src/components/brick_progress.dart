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
    super.key,
  });

  final String label;
  final double? value;
  final String? detail;
  final String? cancelLabel;
  final VoidCallback? onCancel;
  final bool cancelling;

  double? get _fraction {
    final value = this.value;
    if (value == null || value.isNaN) return null;
    return value.clamp(0, 1).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final detail = this.detail;
    final cancelLabel = this.cancelLabel;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            style: tokens.typography.label.copyWith(color: colors.onSurface),
          ),
          SizedBox(height: tokens.spacing.sm),
          ClipRRect(
            borderRadius: tokens.radius.pill,
            child: LinearProgressIndicator(
              value: _fraction,
              minHeight: tokens.spacing.sm,
              color: colors.primary,
              backgroundColor: colors.surfaceContainerHigh,
              semanticsLabel: label,
            ),
          ),
          if (detail != null) ...[
            SizedBox(height: tokens.spacing.xs),
            Text(
              detail,
              style: tokens.typography.caption.copyWith(color: colors.muted),
            ),
          ],
          if (cancelLabel != null && onCancel != null) ...[
            SizedBox(height: tokens.spacing.sm),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: BrickButton(
                label: cancelLabel,
                variant: BrickButtonVariant.secondary,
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
