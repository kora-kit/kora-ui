import 'dart:ui' show ImageFilter;

import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

part 'brick_alert_actions.dart';

@immutable
class BrickAlertAction<T> {
  const new({
    required this.value,
    required this.label,
    this.isDefault = false,
    this.destructive = false,
  });

  final T value;
  final String label;
  final bool isDefault;
  final bool destructive;
}

class BrickAlert<T> extends StatelessWidget {
  const new({
    required this.title,
    required this.actions,
    this.message,
    super.key,
  });

  final String title;
  final String? message;
  final List<BrickAlertAction<T>> actions;

  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required List<BrickAlertAction<T>> actions,
    String? message,
    bool dismissible = false,
  }) {
    final tokens = context.brick;
    final motion = tokens.motion;
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: dismissible,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: tokens.colors.scrim,
      transitionDuration: motion.standard,
      pageBuilder: (_, _, _) =>
          BrickAlert<T>(title: title, message: message, actions: actions),
      transitionBuilder: (context, animation, _, child) {
        final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
        final scale = Tween<double>(
          begin: 1 / motion.pressScale,
          end: 1,
        ).chain(CurveTween(curve: motion.springCurve(motion.snappy)));
        return FadeTransition(
          opacity: animation.drive(CurveTween(curve: motion.curve)),
          child: reduce
              ? child
              : ScaleTransition(scale: animation.drive(scale), child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final spacing = tokens.spacing;
    final blur = tokens.materials.thickBlur;
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final width = large
        ? spacing.ring * 2
        : spacing.ring + spacing.xxxl + spacing.xl + spacing.sm;
    return SafeArea(
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(spacing.lg),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width),
            child: Semantics(
              scopesRoute: true,
              namesRoute: true,
              explicitChildNodes: true,
              label: title,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: tokens.radius.shape(tokens.radius.large),
                  shadows: tokens.depth.floating,
                ),
                child: ClipRSuperellipse(
                  borderRadius: tokens.radius.large,
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                    child: Material(
                      color: tokens.colors.chrome,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Flexible(
                            child: _AlertText(title: title, message: message),
                          ),
                          const _Hairline(),
                          Flexible(child: _AlertActions<T>(actions: actions)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AlertText extends StatelessWidget {
  const new({required this.title, required this.message});

  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final spacing = tokens.spacing;
    final colors = tokens.colors;
    final message = this.message;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        spacing.md,
        spacing.page,
        spacing.md,
        spacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: tokens.typography.heading.copyWith(
                color: colors.onSurface,
              ),
            ),
          ),
          if (message != null) ...[
            SizedBox(height: spacing.xs),
            Text(
              message,
              textAlign: TextAlign.center,
              style: tokens.typography.footnote.copyWith(
                color: colors.onSurface,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
