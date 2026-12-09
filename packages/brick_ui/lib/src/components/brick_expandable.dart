import 'dart:async';

import 'package:brick_ui/src/components/brick_list_item.dart';
import 'package:brick_ui/src/components/brick_list_section.dart';
import 'package:brick_ui/src/tokens/brick_colors.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

class BrickExpandable extends StatefulWidget {
  const new({
    required this.title,
    required this.child,
    this.subtitle,
    this.icon,
    this.hue = BrickHue.slate,
    this.initiallyExpanded = false,
    this.onChanged,
    super.key,
  });

  final String title;
  final Widget child;
  final String? subtitle;
  final IconData? icon;
  final BrickHue hue;
  final bool initiallyExpanded;
  final ValueChanged<bool>? onChanged;

  @override
  State<BrickExpandable> createState() => _BrickExpandableState();
}

class _BrickExpandableState extends State<BrickExpandable>
    with SingleTickerProviderStateMixin {
  late bool _expanded = widget.initiallyExpanded;
  late final AnimationController _reveal = AnimationController(
    vsync: this,
    value: widget.initiallyExpanded ? 1 : 0,
  );

  void _toggle() {
    setState(() => _expanded = !_expanded);
    final target = _expanded ? 1.0 : 0.0;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) {
      _reveal.value = target;
    } else {
      final spring = context.brick.motion.smooth;
      final simulation = SpringSimulation(spring, _reveal.value, target, 0);
      unawaited(
        _reveal.animateWith(simulation).then((_) => _reveal.value = target),
      );
    }
    widget.onChanged?.call(_expanded);
  }

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final scope = BrickListSectionScope.maybeOf(context);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        MergeSemantics(
          child: Semantics(
            expanded: _expanded,
            child: BrickListSectionScope(
              separated: false,
              child: BrickListItem(
                title: widget.title,
                subtitle: widget.subtitle,
                icon: widget.icon,
                hue: widget.hue,
                showChevron: false,
                onTap: _toggle,
                trailing: _Chevron(expanded: _expanded),
              ),
            ),
          ),
        ),
        AnimatedBuilder(
          animation: _reveal,
          builder: (context, child) => _reveal.value == 0
              ? const SizedBox.shrink()
              : FadeTransition(
                  opacity: _reveal,
                  child: SizeTransition(
                    sizeFactor: _reveal,
                    alignment: AlignmentDirectional.topCenter,
                    child: child,
                  ),
                ),
          child: _Body(child: widget.child),
        ),
      ],
    );
    if (scope != null) return content;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: tokens.colors.surfaceRaised,
        shape: tokens.radius.shape(tokens.radius.group),
      ),
      child: ClipRSuperellipse(
        borderRadius: tokens.radius.group,
        child: content,
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final spacing = tokens.spacing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(start: spacing.md),
          child: SizedBox(
            height: spacing.hairline,
            child: ColoredBox(color: tokens.colors.separator),
          ),
        ),
        Padding(padding: EdgeInsetsDirectional.all(spacing.md), child: child),
      ],
    );
  }
}

class _Chevron extends StatelessWidget {
  const new({required this.expanded});

  static const _quarterTurn = 0.25;

  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final motion = tokens.motion;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final turn = rtl ? -_quarterTurn : _quarterTurn;
    return ExcludeSemantics(
      child: AnimatedRotation(
        turns: expanded ? turn : 0,
        duration: motion.slow,
        curve: motion.springCurve(motion.springy),
        child: Icon(
          rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
          size: tokens.spacing.lg,
          color: tokens.colors.tertiary,
        ),
      ),
    );
  }
}
