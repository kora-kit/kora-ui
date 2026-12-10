import 'package:kora_ui/src/components/kora_button.dart';
import 'package:kora_ui/src/sheets/kora_bottom_sheet.dart';
import 'package:kora_ui/src/tokens/kora_tokens.dart';
import 'package:material_ui/material_ui.dart';

class KoraConfirmSheet extends StatelessWidget {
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
    final confirmed = await KoraBottomSheet.show<bool>(
      context: context,
      title: title,
      builder: (_) => KoraConfirmSheet(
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
    final tokens = context.kora;
    final colors = tokens.colors;
    final navigator = Navigator.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Mark(destructive: destructive),
        SizedBox(height: tokens.spacing.md),
        Text(
          message,
          textAlign: TextAlign.center,
          style: tokens.typography.callout.copyWith(color: colors.muted),
        ),
        SizedBox(height: tokens.spacing.lg),
        KoraButton(
          label: confirmLabel,
          expand: true,
          variant: destructive
              ? KoraButtonVariant.danger
              : KoraButtonVariant.primary,
          onPressed: () => navigator.pop(true),
        ),
        SizedBox(height: tokens.spacing.sm),
        KoraButton(
          label: cancelLabel,
          expand: true,
          variant: KoraButtonVariant.secondary,
          onPressed: () => navigator.pop(false),
        ),
      ],
    );
  }
}

class _Mark extends StatelessWidget {
  const new({required this.destructive});

  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    return ExcludeSemantics(
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: destructive ? colors.dangerContainer : colors.primaryTint,
          ),
          child: SizedBox.square(
            dimension: spacing.xxxl,
            child: Icon(
              destructive
                  ? Icons.warning_amber_rounded
                  : Icons.help_outline_rounded,
              size: spacing.xl,
              color: destructive ? colors.danger : colors.primary,
            ),
          ),
        ),
      ),
    );
  }
}
