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
    this.clearLabel,
    this.grouped = false,
    this.autofocus = false,
    this.focusNode,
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
  final String? clearLabel;
  final bool grouped;
  final bool autofocus;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final errorText = this.errorText;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _InputField(
          input: this,
          clear: switch ((controller, clearLabel)) {
            (final controller?, final label?) when enabled => _ClearSlot(
              controller: controller,
              label: label,
              onChanged: onChanged,
            ),
            _ => null,
          },
          fill: grouped ? colors.surfaceRaised : colors.surfaceContainer,
          error: errorText != null,
        ),
        if (errorText != null) _InputError(text: errorText),
      ],
    );
  }
}

class _InputField extends StatelessWidget {
  const new({
    required this.input,
    required this.clear,
    required this.fill,
    required this.error,
  });

  final BrickInput input;
  final Widget? clear;
  final Color fill;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    final typography = tokens.typography;
    final caption = typography.footnote.copyWith(
      color: error ? colors.danger : colors.muted,
      fontWeight: typography.label.fontWeight,
    );
    return AnimatedContainer(
      duration: tokens.motion.fast,
      curve: tokens.motion.curve,
      constraints: BoxConstraints(minHeight: spacing.controlHeight),
      decoration: ShapeDecoration(
        color: fill,
        shape: tokens.radius.shape(
          tokens.radius.control,
          side: error
              ? BorderSide(color: colors.danger, width: spacing.hairline * 2)
              : BorderSide.none,
        ),
      ),
      child: TextField(
        controller: input.controller,
        focusNode: input.focusNode,
        autofocus: input.autofocus,
        onChanged: input.onChanged,
        onSubmitted: input.onSubmitted,
        keyboardType: input.keyboardType,
        textInputAction: input.textInputAction,
        obscureText: input.obscureText,
        enabled: input.enabled,
        maxLines: input.obscureText ? 1 : input.maxLines,
        style: typography.body.copyWith(
          color: input.enabled ? colors.onSurface : colors.muted,
        ),
        cursorColor: colors.primary,
        decoration: InputDecoration(
          label: Text(input.label),
          floatingLabelBehavior: FloatingLabelBehavior.always,
          labelStyle: caption,
          floatingLabelStyle: caption,
          hintText: input.hint,
          hintStyle: typography.body.copyWith(color: colors.placeholder),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          isDense: true,
          contentPadding: EdgeInsetsDirectional.only(
            start: spacing.md,
            end: spacing.md,
            top: spacing.sm + spacing.xxs,
            bottom: spacing.sm + spacing.xxs,
          ),
          suffixIcon: clear,
          suffixIconConstraints: const BoxConstraints(),
        ),
      ),
    );
  }
}

class _ClearSlot extends StatelessWidget {
  const new({
    required this.controller,
    required this.label,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => controller.text.isEmpty
        ? const SizedBox.shrink()
        : _ClearButton(
            label: label,
            onPressed: () {
              controller.clear();
              onChanged?.call('');
            },
          ),
  );
}

class _ClearButton extends StatelessWidget {
  const new({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return Semantics(
      button: true,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: SizedBox.square(
          dimension: tokens.spacing.minTapTarget,
          child: Icon(
            Icons.cancel_rounded,
            size: tokens.spacing.md + tokens.spacing.xxs,
            color: tokens.colors.tertiary,
          ),
        ),
      ),
    );
  }
}

class _InputError extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final style = tokens.typography.footnote.copyWith(color: colors.danger);
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: tokens.spacing.md,
          end: tokens.spacing.md,
          top: tokens.spacing.xs + tokens.spacing.xxs,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.error_rounded,
              size: (style.fontSize ?? tokens.spacing.md) + tokens.spacing.xxs,
              color: colors.danger,
            ),
            SizedBox(width: tokens.spacing.xs + tokens.spacing.xxs),
            Expanded(child: Text(text, style: style)),
          ],
        ),
      ),
    );
  }
}
