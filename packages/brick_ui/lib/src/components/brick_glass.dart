import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:brick_ui/src/feedback/brick_pressable.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

enum BrickGlassThickness { thin, regular, thick }

enum BrickGlassTint { bar, chrome }

enum BrickGlassEdge { none, all, top, bottom }

class BrickGlass extends StatelessWidget {
  const new({
    required this.child,
    this.thickness = BrickGlassThickness.regular,
    this.tint = BrickGlassTint.bar,
    this.edge = BrickGlassEdge.none,
    this.borderRadius,
    this.floating = false,
    super.key,
  });

  final Widget child;
  final BrickGlassThickness thickness;
  final BrickGlassTint tint;
  final BrickGlassEdge edge;
  final BorderRadius? borderRadius;
  final bool floating;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final materials = tokens.materials;
    final sigma = switch (thickness) {
      BrickGlassThickness.thin => materials.thinBlur,
      BrickGlassThickness.regular => materials.barBlur,
      BrickGlassThickness.thick => materials.thickBlur,
    };
    final side = BorderSide(
      color: colors.separator,
      width: tokens.spacing.hairline,
    );
    final radius = borderRadius ?? BorderRadius.zero;
    final edgeBorder = switch (edge) {
      BrickGlassEdge.none => null,
      BrickGlassEdge.all => null,
      BrickGlassEdge.top => Border(top: side),
      BrickGlassEdge.bottom => Border(bottom: side),
    };
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: tokens.radius.shape(radius),
        shadows: floating ? tokens.depth.floating : null,
      ),
      child: ClipRSuperellipse(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ui.ImageFilter.compose(
            outer: _saturation(materials.barSaturation),
            inner: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          ),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: edgeBorder == null
                ? ShapeDecoration(
                    shape: tokens.radius.shape(
                      radius,
                      side: edge == BrickGlassEdge.all ? side : BorderSide.none,
                    ),
                  )
                : BoxDecoration(border: edgeBorder),
            child: ColoredBox(
              color: tint == BrickGlassTint.bar ? colors.bar : colors.chrome,
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  static ColorFilter _saturation(double s) {
    final r = 0.2126 * (1 - s);
    final g = 0.7152 * (1 - s);
    final b = 0.0722 * (1 - s);
    return ColorFilter.matrix(<double>[
      ...[r + s, g, b, 0, 0],
      ...[r, g + s, b, 0, 0],
      ...[r, g, b + s, 0, 0],
      ...[0, 0, 0, 1, 0],
    ]);
  }
}

class BrickTopBar extends StatelessWidget {
  const new({
    this.title,
    this.showTitle = true,
    this.titleIsHeader = true,
    this.scrolled = false,
    this.actions = const [],
    this.showBack,
    super.key,
  });

  final String? title;
  final bool showTitle;
  final bool titleIsHeader;
  final bool scrolled;
  final List<Widget> actions;
  final bool? showBack;

  static double extentOf(BuildContext context) {
    final tokens = context.brick;
    final heading = tokens.typography.heading;
    final size = heading.fontSize ?? tokens.spacing.md;
    final line =
        MediaQuery.textScalerOf(context).scale(size) * (heading.height ?? 1);
    return math.max(tokens.spacing.barHeight, line + tokens.spacing.md);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final spacing = tokens.spacing;
    final back =
        showBack ?? ModalRoute.of(context)?.impliesAppBarDismissal ?? false;
    final title = this.title;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: tokens.colors.isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedOpacity(
              opacity: scrolled ? 1 : 0,
              duration: tokens.motion.standard,
              curve: tokens.motion.curve,
              child: const BrickGlass(
                edge: BrickGlassEdge.bottom,
                child: SizedBox.expand(),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: SizedBox(
              height: extentOf(context),
              child: NavigationToolbar(
                leading: back ? const _BackChevron() : null,
                middle: title == null
                    ? null
                    : _InlineTitle(
                        title: title,
                        visible: showTitle,
                        header: titleIsHeader,
                      ),
                trailing: actions.isEmpty
                    ? null
                    : Padding(
                        padding: EdgeInsetsDirectional.only(end: spacing.sm),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: actions,
                        ),
                      ),
                middleSpacing: spacing.sm,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineTitle extends StatelessWidget {
  const new({required this.title, required this.visible, required this.header});

  final String title;
  final bool visible;
  final bool header;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final text = Text(
      title,
      key: const ValueKey(true),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: tokens.typography.heading.copyWith(color: tokens.colors.onSurface),
    );
    return AnimatedSwitcher(
      duration: tokens.motion.fast,
      switchInCurve: tokens.motion.curve,
      switchOutCurve: tokens.motion.exit,
      child: !visible
          ? const SizedBox.shrink()
          : header
          ? Semantics(header: true, child: text)
          : ExcludeSemantics(child: text),
    );
  }
}

class _BackChevron extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final label = MaterialLocalizations.of(context).backButtonTooltip;
    return Padding(
      padding: EdgeInsetsDirectional.only(start: tokens.spacing.xs),
      child: Tooltip(
        message: label,
        child: BrickPressable(
          onTap: () => Navigator.maybePop(context),
          borderRadius: tokens.radius.pill,
          child: SizedBox.square(
            dimension: tokens.spacing.minTapTarget,
            child: Icon(
              Icons.chevron_left_rounded,
              size: tokens.spacing.xl + tokens.spacing.xs,
              color: tokens.colors.primary,
            ),
          ),
        ),
      ),
    );
  }
}
