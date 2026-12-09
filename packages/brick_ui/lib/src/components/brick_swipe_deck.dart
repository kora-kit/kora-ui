import 'package:brick_ui/src/components/brick_badge.dart';
import 'package:brick_ui/src/components/brick_button.dart';
import 'package:brick_ui/src/components/brick_round_button.dart';
import 'package:brick_ui/src/feedback/brick_pressable.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

enum BrickSwipeDirection { start, end, up }

class BrickDeckAction<A> {
  const new({
    required this.value,
    required this.label,
    required this.icon,
    this.direction,
    this.variant = BrickButtonVariant.secondary,
  });

  final A value;
  final String label;
  final IconData icon;
  final BrickSwipeDirection? direction;
  final BrickButtonVariant variant;
}

class BrickSwipeDeck<A> extends StatefulWidget {
  const new({
    required this.cardKey,
    required this.cardLabel,
    required this.card,
    required this.actions,
    required this.onAction,
    this.enabled = true,
    super.key,
  });

  static const commitFraction = 0.3;

  final Object cardKey;
  final String cardLabel;
  final Widget card;
  final List<BrickDeckAction<A>> actions;
  final ValueChanged<A> onAction;
  final bool enabled;

  @override
  State<BrickSwipeDeck<A>> createState() => _BrickSwipeDeckState<A>();
}

class _BrickSwipeDeckState<A> extends State<BrickSwipeDeck<A>> {
  Offset _offset = Offset.zero;
  bool _dragging = false;

  @override
  void didUpdateWidget(BrickSwipeDeck<A> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cardKey != widget.cardKey) {
      _offset = Offset.zero;
      _dragging = false;
    }
  }

  BrickDeckAction<A>? _actionFor(BrickSwipeDirection? direction) {
    if (direction == null) return null;
    for (final action in widget.actions) {
      if (action.direction == direction) return action;
    }
    return null;
  }

  BrickSwipeDirection? _directionOf(Offset offset, double threshold) {
    final horizontal = offset.dx.abs();
    final upward = -offset.dy;
    if (upward > threshold && upward > horizontal) {
      return BrickSwipeDirection.up;
    }
    if (horizontal <= threshold || horizontal < upward) return null;
    final rightward = offset.dx > 0;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return rightward != rtl
        ? BrickSwipeDirection.end
        : BrickSwipeDirection.start;
  }

  void _release(double threshold) {
    final action = _actionFor(_directionOf(_offset, threshold));
    setState(() {
      _offset = Offset.zero;
      _dragging = false;
    });
    if (action != null) {
      BrickPressable.feedback(BrickHapticKind.impact);
      widget.onAction(action.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final enabled = widget.enabled;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final threshold =
                  constraints.maxWidth * BrickSwipeDeck.commitFraction;
              final hint = _actionFor(_directionOf(_offset, threshold / 2));
              return Semantics(
                container: true,
                label: widget.cardLabel,
                customSemanticsActions: enabled
                    ? {
                        for (final action in widget.actions)
                          CustomSemanticsAction(label: action.label): () =>
                              widget.onAction(action.value),
                      }
                    : null,
                child: GestureDetector(
                  onPanStart: enabled
                      ? (_) => setState(() => _dragging = true)
                      : null,
                  onPanUpdate: enabled
                      ? (details) => setState(() => _offset += details.delta)
                      : null,
                  onPanEnd: enabled ? (_) => _release(threshold) : null,
                  onPanCancel: enabled ? () => _release(0) : null,
                  child: AnimatedContainer(
                    duration: _dragging ? Duration.zero : tokens.motion.slow,
                    curve: tokens.motion.springCurve(tokens.motion.springy),
                    transformAlignment: Alignment.bottomCenter,
                    transform: Matrix4.translationValues(
                      _offset.dx,
                      _offset.dy,
                      0,
                    )..rotateZ(_offset.dx / constraints.maxWidth * 0.22),
                    child: _Card(
                      key: ValueKey(widget.cardKey),
                      hint: hint,
                      child: widget.card,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        SizedBox(height: tokens.spacing.lg),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: tokens.spacing.lg,
          runSpacing: tokens.spacing.sm,
          children: [
            for (final action in widget.actions)
              BrickRoundButton(
                label: action.label,
                icon: action.icon,
                large: action.direction != null,
                tone: switch (action.variant) {
                  BrickButtonVariant.danger => BrickRoundTone.danger,
                  BrickButtonVariant.primary => BrickRoundTone.success,
                  _ => BrickRoundTone.neutral,
                },
                onPressed: enabled ? () => widget.onAction(action.value) : null,
              ),
          ],
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const new({required this.hint, required this.child, super.key});

  final BrickDeckAction<Object?>? hint;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final hint = this.hint;
    final edge = tokens.depth.cardEdge
        ? BorderSide(
            color: tokens.colors.separator,
            width: tokens.spacing.hairline,
          )
        : BorderSide.none;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: tokens.colors.surfaceRaised,
        shape: tokens.radius.shape(tokens.radius.large, side: edge),
        shadows: tokens.depth.floating,
      ),
      child: _CardBody(hint: hint, child: child),
    );
  }
}

class _CardBody extends StatelessWidget {
  const new({required this.hint, required this.child});

  final BrickDeckAction<Object?>? hint;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final hint = this.hint;
    return ClipRSuperellipse(
      borderRadius: tokens.radius.large,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(child: child),
          if (hint != null)
            PositionedDirectional(
              top: tokens.spacing.md,
              start: tokens.spacing.md,
              end: tokens.spacing.md,
              child: Center(
                child: BrickBadge(
                  label: hint.label,
                  icon: hint.icon,
                  tone: BrickBadgeTone.info,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
