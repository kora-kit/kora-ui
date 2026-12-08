import 'package:brick_ui/src/components/brick_button.dart';
import 'package:brick_ui/src/sheets/brick_bottom_sheet.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickConfirmSheet extends StatelessWidget {
  const new({
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    this.destructive = true,
    super.key,
  });

  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final bool destructive;

  static Future<bool> show({
    required BuildContext context,
    required String title,
    required String message,
    required String confirmLabel,
    required String cancelLabel,
    bool destructive = true,
  }) async {
    final confirmed = await BrickBottomSheet.show<bool>(
      context: context,
      title: title,
      builder: (_) => BrickConfirmSheet(
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        destructive: destructive,
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final navigator = Navigator.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          message,
          style: tokens.typography.body.copyWith(color: tokens.colors.muted),
        ),
        SizedBox(height: tokens.spacing.lg),
        BrickButton(
          label: confirmLabel,
          expand: true,
          variant: destructive
              ? BrickButtonVariant.danger
              : BrickButtonVariant.primary,
          icon: destructive ? Icons.warning_amber_rounded : null,
          onPressed: () => navigator.pop(true),
        ),
        SizedBox(height: tokens.spacing.sm),
        BrickButton(
          label: cancelLabel,
          expand: true,
          variant: BrickButtonVariant.secondary,
          onPressed: () => navigator.pop(false),
        ),
      ],
    );
  }
}
