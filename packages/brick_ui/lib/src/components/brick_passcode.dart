import 'dart:async';
import 'dart:math' as math;

import 'package:brick_ui/src/feedback/brick_haptics.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class BrickPasscode extends StatefulWidget {
  const new({
    required this.semanticLabel,
    this.length = 4,
    this.onChanged,
    this.onCompleted,
    this.obscure = false,
    this.numeric = true,
    this.error = false,
    this.errorText,
    this.enabled = true,
    this.autofocus = false,
    this.controller,
    this.focusNode,
    super.key,
  }) : assert(length > 0, 'length must be positive');

  final String semanticLabel;
  final int length;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;
  final bool obscure;
  final bool numeric;
  final bool error;
  final String? errorText;
  final bool enabled;
  final bool autofocus;
  final TextEditingController? controller;
  final FocusNode? focusNode;

  @override
  State<BrickPasscode> createState() => _BrickPasscodeState();
}

class _BrickPasscodeState extends State<BrickPasscode>
    with SingleTickerProviderStateMixin {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;
  late final AnimationController _shake = AnimationController(vsync: this);

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_refresh);
  }

  @override
  void didUpdateWidget(BrickPasscode oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocus)?.removeListener(_refresh);
      _focus.addListener(_refresh);
    }
    if (widget.error && !oldWidget.error) _startShake();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _startShake() {
    unawaited(BrickHaptics.warning());
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) return;
    _shake.duration = context.brick.motion.slow;
    _shake.forward(from: 0);
  }

  void _changed(String text) {
    setState(() {});
    widget.onChanged?.call(text);
    if (text.length == widget.length) widget.onCompleted?.call(text);
  }

  @override
  void dispose() {
    _focus.removeListener(_refresh);
    _ownController?.dispose();
    _ownFocus?.dispose();
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final errorText = widget.errorText;
    final text = _controller.text;
    final travel = tokens.spacing.sm;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _shake,
          builder: (context, child) {
            final t = _shake.value;
            final wave = math.sin(t * math.pi * 6) * (1 - t);
            return Transform.translate(
              offset: Offset(wave * travel, 0),
              child: child,
            );
          },
          child: Stack(
            children: [
              Positioned.fill(child: _HiddenField(state: this)),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.enabled ? _focus.requestFocus : null,
                child: ExcludeSemantics(
                  child: _Cells(
                    length: widget.length,
                    text: text,
                    focused: _focus.hasFocus,
                    obscure: widget.obscure,
                    error: widget.error,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (widget.error && errorText != null)
          Padding(
            padding: EdgeInsetsDirectional.only(top: tokens.spacing.sm),
            child: Semantics(
              liveRegion: true,
              child: Text(
                errorText,
                textAlign: TextAlign.center,
                style: tokens.typography.footnote.copyWith(
                  color: tokens.colors.danger,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _HiddenField extends StatelessWidget {
  const new({required this.state});

  final _BrickPasscodeState state;

  @override
  Widget build(BuildContext context) {
    final widget = state.widget;
    return Opacity(
      opacity: 0,
      alwaysIncludeSemantics: true,
      child: Semantics(
        label: widget.semanticLabel,
        child: TextField(
          controller: state._controller,
          focusNode: state._focus,
          autofocus: widget.autofocus,
          enabled: widget.enabled,
          obscureText: widget.obscure,
          showCursor: false,
          enableInteractiveSelection: false,
          autocorrect: false,
          enableSuggestions: false,
          keyboardType: widget.numeric
              ? TextInputType.number
              : TextInputType.visiblePassword,
          autofillHints: const [AutofillHints.oneTimeCode],
          inputFormatters: [
            if (widget.numeric) FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(widget.length),
          ],
          style: context.brick.typography.mono,
          decoration: const InputDecoration.collapsed(hintText: null),
          onChanged: state._changed,
        ),
      ),
    );
  }
}

class _Cells extends StatelessWidget {
  const new({
    required this.length,
    required this.text,
    required this.focused,
    required this.obscure,
    required this.error,
  });

  final int length;
  final String text;
  final bool focused;
  final bool obscure;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final spacing = context.brick.spacing;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < length; i++) ...[
          if (i > 0) SizedBox(width: spacing.sm),
          Flexible(
            child: _Cell(
              char: i < text.length ? text[i] : null,
              active: focused && i == text.length,
              obscure: obscure,
              error: error,
            ),
          ),
        ],
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const new({
    required this.char,
    required this.active,
    required this.obscure,
    required this.error,
  });

  final String? char;
  final bool active;
  final bool obscure;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    final char = this.char;
    final edge = error
        ? colors.danger
        : active
        ? colors.primary
        : colors.outline;
    final dot = spacing.sm + spacing.xxs;
    return AnimatedContainer(
      duration: tokens.motion.fast,
      curve: tokens.motion.curve,
      constraints: BoxConstraints(
        maxWidth: spacing.xxl + spacing.xs,
        minHeight: spacing.xxl + spacing.sm,
      ),
      padding: EdgeInsets.symmetric(vertical: spacing.sm),
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: active ? colors.primaryTint : colors.fill,
        shape: tokens.radius.shape(
          tokens.radius.control,
          side: BorderSide(
            color: edge,
            width: active || error ? spacing.xxs : spacing.hairline * 2,
          ),
        ),
      ),
      child: char == null
          ? const SizedBox.shrink()
          : obscure
          ? SizedBox.square(
              dimension: dot,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: colors.onSurface,
                  shape: const CircleBorder(),
                ),
              ),
            )
          : Text(
              char,
              style: tokens.typography.mono.copyWith(
                fontSize: tokens.typography.title.fontSize,
                color: colors.onSurface,
              ),
            ),
    );
  }
}
