import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickInput extends StatelessWidget {
  const new({
    required this.label,
    this.controller,
    this.hint,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.enabled = true,
    this.maxLines = 1,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final bool enabled;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: tokens.radius.control,
      borderSide: BorderSide(color: color, width: tokens.spacing.xxs),
    );
    return TextField(
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      enabled: enabled,
      maxLines: obscureText ? 1 : maxLines,
      style: tokens.typography.body.copyWith(color: colors.onSurface),
      cursorColor: colors.primary,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: errorText,
        filled: true,
        fillColor: colors.surfaceContainer,
        labelStyle: tokens.typography.body.copyWith(color: colors.muted),
        hintStyle: tokens.typography.body.copyWith(color: colors.muted),
        errorStyle: tokens.typography.caption.copyWith(color: colors.danger),
        contentPadding: EdgeInsets.symmetric(
          horizontal: tokens.spacing.md + tokens.spacing.xs,
          vertical: tokens.spacing.md,
        ),
        enabledBorder: border(colors.surfaceContainer),
        disabledBorder: border(colors.surfaceContainer),
        focusedBorder: border(colors.primary),
        errorBorder: border(colors.danger),
        focusedErrorBorder: border(colors.danger),
      ),
    );
  }
}
