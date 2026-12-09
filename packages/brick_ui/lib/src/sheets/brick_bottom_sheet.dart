import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:brick_ui/src/components/brick_button.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

part 'brick_action_sheet.dart';
part 'brick_sheet_buttons.dart';

AnimationStyle _sheetMotion(BrickTokens tokens) => AnimationStyle(
  duration: tokens.motion.slow,
  reverseDuration: tokens.motion.standard,
  curve: tokens.motion.springCurve(tokens.motion.smooth),
  reverseCurve: tokens.motion.exit,
);

class BrickBottomSheet extends StatelessWidget {
  const new({
    required this.title,
    required this.child,
    this.closeLabel,
    super.key,
  });

  final String title;
  final Widget child;
  final String? closeLabel;

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required WidgetBuilder builder,
    bool dismissible = true,
    String? closeLabel,
    bool grouped = false,
  }) {
    final tokens = context.brick;
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      isDismissible: dismissible,
      enableDrag: dismissible,
      useSafeArea: true,
      showDragHandle: false,
      elevation: 0,
      backgroundColor: grouped
          ? tokens.colors.surface
          : tokens.colors.surfaceRaised,
      barrierColor: tokens.colors.scrim,
      shape: RoundedRectangleBorder(borderRadius: tokens.radius.sheet),
      clipBehavior: Clip.antiAlias,
      sheetAnimationStyle: _sheetMotion(tokens),
      builder: (context) => BrickBottomSheet(
        title: title,
        closeLabel: closeLabel,
        child: builder(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final spacing = tokens.spacing;
    final media = MediaQuery.of(context);
    final bottom = math.max(media.viewInsets.bottom, media.viewPadding.bottom);
    return Padding(
      padding: EdgeInsets.only(
        left: spacing.page,
        right: spacing.page,
        top: spacing.sm,
        bottom: spacing.md + bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Grabber(),
          SizedBox(height: spacing.sm),
          _TitleRow(title: title, closeLabel: closeLabel),
          SizedBox(height: spacing.md),
          Flexible(child: SingleChildScrollView(child: child)),
        ],
      ),
    );
  }
}

class _Grabber extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final spacing = tokens.spacing;
    return ExcludeSemantics(
      child: Center(
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: tokens.colors.fillStrong,
            shape: const StadiumBorder(),
          ),
          child: SizedBox(
            width: spacing.xl + spacing.xs,
            height: spacing.xs + spacing.hairline * 2,
          ),
        ),
      ),
    );
  }
}

class _TitleRow extends StatelessWidget {
  const new({required this.title, required this.closeLabel});

  final String title;
  final String? closeLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final closeLabel = this.closeLabel;
    final close = closeLabel == null
        ? null
        : BrickButton(
            label: closeLabel,
            variant: BrickButtonVariant.quiet,
            onPressed: () => Navigator.of(context).pop(),
          );
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: tokens.spacing.minTapTarget),
      child: Row(
        children: [
          if (close != null)
            ExcludeSemantics(
              child: IgnorePointer(
                child: Visibility.maintain(visible: false, child: close),
              ),
            ),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: tokens.typography.heading.copyWith(
                  color: tokens.colors.onSurface,
                ),
              ),
            ),
          ),
          ?close,
        ],
      ),
    );
  }
}
