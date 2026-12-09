part of 'brick_bottom_sheet.dart';

@immutable
class BrickSheetAction<T> {
  const new({
    required this.value,
    required this.label,
    this.icon,
    this.destructive = false,
  });

  final T value;
  final String label;
  final IconData? icon;
  final bool destructive;
}

class BrickActionSheet<T> extends StatelessWidget {
  const new({
    required this.actions,
    this.title,
    this.message,
    this.cancelLabel,
    super.key,
  });

  final List<BrickSheetAction<T>> actions;
  final String? title;
  final String? message;
  final String? cancelLabel;

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required List<BrickSheetAction<T>> actions,
    String? message,
    String? cancelLabel,
  }) {
    final tokens = context.brick;
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: false,
      elevation: 0,
      backgroundColor: Colors.transparent,
      barrierColor: tokens.colors.scrim,
      clipBehavior: Clip.none,
      sheetAnimationStyle: _sheetMotion(tokens),
      builder: (_) => BrickActionSheet<T>(
        title: title,
        message: message,
        actions: actions,
        cancelLabel: cancelLabel,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final spacing = tokens.spacing;
    final cancelLabel = this.cancelLabel;
    return SafeArea(
      top: false,
      minimum: EdgeInsets.all(spacing.sm),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: spacing.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: _ActionGroup<T>(
                title: title,
                message: message,
                actions: actions,
              ),
            ),
            if (cancelLabel != null) ...[
              SizedBox(height: spacing.sm),
              _CancelCapsule(label: cancelLabel),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActionGroup<T> extends StatelessWidget {
  const new({
    required this.title,
    required this.message,
    required this.actions,
  });

  final String? title;
  final String? message;
  final List<BrickSheetAction<T>> actions;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final blur = tokens.materials.thickBlur;
    final hasHeader = title != null || message != null;
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: tokens.radius.shape(tokens.radius.large),
        shadows: tokens.depth.floating,
      ),
      child: ClipRSuperellipse(
        borderRadius: tokens.radius.large,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: ColoredBox(
            color: tokens.colors.chrome,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (hasHeader) _SheetHeader(title: title, message: message),
                  for (final (index, action) in actions.indexed) ...[
                    if (hasHeader || index > 0) const _Hairline(),
                    _ActionRow<T>(action: action),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  const new({required this.title, required this.message});

  final String? title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final style = tokens.typography.footnote.copyWith(
      color: tokens.colors.muted,
    );
    final title = this.title;
    final message = this.message;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.md,
        vertical: tokens.spacing.md - tokens.spacing.xxs,
      ),
      child: Column(
        children: [
          if (title != null)
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: style.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          if (title != null && message != null)
            SizedBox(height: tokens.spacing.xs),
          if (message != null)
            Text(message, textAlign: TextAlign.center, style: style),
        ],
      ),
    );
  }
}
