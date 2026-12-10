import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/semantics.dart';
import 'package:kora_ui/src/feedback/kora_haptics.dart';
import 'package:kora_ui/src/feedback/kora_pressable.dart';
import 'package:kora_ui/src/tokens/kora_tokens.dart';
import 'package:material_ui/material_ui.dart';

enum KoraSwipeTone { neutral, primary, success, danger }

@immutable
class KoraSwipeAction {
  const new({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.tone = KoraSwipeTone.neutral,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final KoraSwipeTone tone;
}

class KoraSwipeActions extends StatefulWidget {
  const new({
    required this.child,
    required this.actions,
    this.fullSwipe = false,
    this.enabled = true,
    super.key,
  });

  static const fullSwipeFraction = 0.6;

  final Widget child;
  final List<KoraSwipeAction> actions;
  final bool fullSwipe;
  final bool enabled;

  @override
  State<KoraSwipeActions> createState() => _KoraSwipeActionsState();
}

class _KoraSwipeActionsState extends State<KoraSwipeActions>
    with SingleTickerProviderStateMixin {
  late final AnimationController _extent = AnimationController.unbounded(
    vsync: this,
  );
  bool _armed = false;

  bool get _active => widget.enabled && widget.actions.isNotEmpty;

  double get _actionWidth {
    final spacing = context.kora.spacing;
    return spacing.xxxl + spacing.sm;
  }

  double get _reveal => _actionWidth * widget.actions.length;

  bool get _rtl => Directionality.of(context) == TextDirection.rtl;

  void _settle(double target, [double velocity = 0]) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) {
      _extent.value = target;
      return;
    }
    final spring = context.kora.motion.snappy;
    final simulation = SpringSimulation(
      spring,
      _extent.value,
      target,
      velocity,
    );
    unawaited(
      _extent.animateWith(simulation).then((_) => _extent.value = target),
    );
  }

  void close() {
    if (_armed) setState(() => _armed = false);
    _settle(0);
  }

  void _run(KoraSwipeAction action) {
    close();
    action.onPressed();
  }

  void _update(DragUpdateDetails details, double width) {
    final delta = _rtl ? details.delta.dx : -details.delta.dx;
    final limit = widget.fullSwipe ? width : _reveal;
    _extent.value = (_extent.value + delta).clamp(0, limit).toDouble();
    final armed =
        widget.fullSwipe &&
        _extent.value >= width * KoraSwipeActions.fullSwipeFraction;
    if (armed != _armed) {
      if (armed) unawaited(KoraHaptics.medium());
      setState(() => _armed = armed);
    }
  }

  void _end(DragEndDetails details) {
    final raw = details.velocity.pixelsPerSecond.dx;
    final velocity = _rtl ? raw : -raw;
    if (_armed) {
      _run(widget.actions.last);
      return;
    }
    final flung = velocity.abs() > kMinFlingVelocity;
    final open = flung ? velocity > 0 : _extent.value > _reveal / 2;
    _settle(open ? _reveal : 0, velocity);
  }

  @override
  void dispose() {
    _extent.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = _active;
    return MergeSemantics(
      child: Semantics(
        customSemanticsActions: active
            ? {
                for (final action in widget.actions)
                  CustomSemanticsAction(label: action.label): () =>
                      _run(action),
              }
            : null,
        child: TapRegion(
          onTapOutside: (_) {
            if (_extent.value > 0) close();
          },
          child: LayoutBuilder(
            builder: (context, constraints) => GestureDetector(
              onHorizontalDragUpdate: active
                  ? (details) => _update(details, constraints.maxWidth)
                  : null,
              onHorizontalDragEnd: active ? _end : null,
              child: AnimatedBuilder(
                animation: _extent,
                builder: (context, child) => _Track(
                  extent: math.max(0, _extent.value),
                  rtl: _rtl,
                  armed: _armed,
                  actions: widget.actions,
                  onAction: _run,
                  onClose: close,
                  child: child!,
                ),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Track extends StatelessWidget {
  const new({
    required this.extent,
    required this.rtl,
    required this.armed,
    required this.actions,
    required this.onAction,
    required this.onClose,
    required this.child,
  });

  final double extent;
  final bool rtl;
  final bool armed;
  final List<KoraSwipeAction> actions;
  final ValueChanged<KoraSwipeAction> onAction;
  final VoidCallback onClose;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final open = extent > 0;
    final shown = armed ? [actions.last] : actions;
    return Stack(
      children: [
        Transform.translate(
          offset: Offset(rtl ? extent : -extent, 0),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: open ? onClose : null,
            child: IgnorePointer(ignoring: open, child: child),
          ),
        ),
        if (open)
          PositionedDirectional(
            top: 0,
            bottom: 0,
            end: 0,
            width: extent,
            child: ExcludeSemantics(
              child: ClipRect(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final action in shown)
                      Expanded(
                        child: _ActionBlock(
                          action: action,
                          onPressed: () => onAction(action),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ActionBlock extends StatelessWidget {
  const new({required this.action, required this.onPressed});

  final KoraSwipeAction action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    final (background, foreground) = switch (action.tone) {
      KoraSwipeTone.neutral => (colors.fillStrong, colors.onSurface),
      KoraSwipeTone.primary => (colors.primary, colors.onPrimary),
      KoraSwipeTone.success => (colors.success, colors.onPrimary),
      KoraSwipeTone.danger => (colors.danger, colors.onDanger),
    };
    return KoraPressable(
      onTap: onPressed,
      semanticLabel: action.label,
      haptic: KoraHapticKind.impact,
      pressStyle: KoraPressStyle.dim,
      borderRadius: BorderRadius.zero,
      child: ColoredBox(
        color: background,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: EdgeInsets.all(spacing.sm),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(action.icon, size: spacing.lg, color: foreground),
                  SizedBox(height: spacing.xxs),
                  Text(
                    action.label,
                    maxLines: 1,
                    style: tokens.typography.caption.copyWith(
                      color: foreground,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
