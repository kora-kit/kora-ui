import 'package:brick_ui/src/components/brick_button.dart';
import 'package:brick_ui/src/feedback/brick_pressable.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickSearchBar extends StatelessWidget {
  const new({required this.hint, required this.onTap, super.key});

  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return Semantics(
      textField: true,
      label: hint,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          BrickPressable.feedback(BrickHapticKind.selection);
          onTap();
        },
        child: BrickPressScale(
          scale: 1,
          opacity: tokens.motion.pressOpacity,
          child: _SearchShell(
            child: Text(
              hint,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.body.copyWith(
                color: tokens.colors.placeholder,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BrickSearchField extends StatefulWidget {
  const new({
    required this.hint,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.clearLabel,
    this.cancelLabel,
    this.onCancel,
    this.autofocus = false,
    super.key,
  });

  final String hint;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? clearLabel;
  final String? cancelLabel;
  final VoidCallback? onCancel;
  final bool autofocus;

  @override
  State<BrickSearchField> createState() => _BrickSearchFieldState();
}

class _BrickSearchFieldState extends State<BrickSearchField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void dispose() {
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
  }

  void _cancel() {
    _clear();
    _focus.unfocus();
    widget.onCancel?.call();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final clearLabel = widget.clearLabel;
    final cancelLabel = widget.cancelLabel;
    return ListenableBuilder(
      listenable: Listenable.merge([_controller, _focus]),
      builder: (context, _) => Row(
        children: [
          Expanded(
            child: _SearchShell(
              trailing: clearLabel == null || _controller.text.isEmpty
                  ? null
                  : _SearchClear(label: clearLabel, onPressed: _clear),
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                autofocus: widget.autofocus,
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
                textInputAction: TextInputAction.search,
                style: tokens.typography.body.copyWith(color: colors.onSurface),
                cursorColor: colors.primary,
                decoration: InputDecoration.collapsed(
                  hintText: widget.hint,
                  hintStyle: tokens.typography.body.copyWith(
                    color: colors.placeholder,
                  ),
                ),
              ),
            ),
          ),
          if (cancelLabel != null)
            _SearchCancel(
              label: cancelLabel,
              visible: _focus.hasFocus,
              onPressed: _cancel,
            ),
        ],
      ),
    );
  }
}

class _SearchShell extends StatelessWidget {
  const new({required this.child, this.trailing});

  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    final trailing = this.trailing;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: spacing.minTapTarget),
      child: Center(
        heightFactor: 1,
        child: Container(
          constraints: BoxConstraints(minHeight: spacing.controlHeightSmall),
          padding: EdgeInsetsDirectional.only(
            start: spacing.sm,
            end: trailing == null ? spacing.sm : 0,
          ),
          decoration: ShapeDecoration(
            color: colors.fill,
            shape: tokens.radius.shape(tokens.radius.small),
          ),
          child: Row(
            children: [
              Icon(
                Icons.search_rounded,
                color: colors.muted,
                size: spacing.md + spacing.xs,
              ),
              SizedBox(width: spacing.xs + spacing.xxs),
              Expanded(child: child),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchClear extends StatelessWidget {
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
        child: SizedBox(
          width: tokens.spacing.xl + tokens.spacing.xs,
          height: tokens.spacing.minTapTarget,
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

class _SearchCancel extends StatelessWidget {
  const new({
    required this.label,
    required this.visible,
    required this.onPressed,
  });

  final String label;
  final bool visible;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final motion = context.brick.motion;
    return ClipRect(
      child: AnimatedSize(
        duration: motion.standard,
        curve: motion.springCurve(motion.smooth),
        alignment: AlignmentDirectional.centerStart,
        child: visible
            ? BrickButton(
                label: label,
                variant: BrickButtonVariant.quiet,
                size: BrickButtonSize.medium,
                onPressed: onPressed,
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}
