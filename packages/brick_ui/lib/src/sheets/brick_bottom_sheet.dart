import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickBottomSheet extends StatelessWidget {
  const new({required this.title, required this.child, super.key});

  final String title;
  final Widget child;

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required WidgetBuilder builder,
    bool dismissible = true,
  }) {
    final tokens = context.brick;
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      isDismissible: dismissible,
      useSafeArea: true,
      backgroundColor: tokens.colors.surfaceRaised,
      barrierColor: tokens.colors.scrim,
      shape: RoundedRectangleBorder(borderRadius: tokens.radius.sheet),
      builder: (context) =>
          BrickBottomSheet(title: title, child: builder(context)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final spacing = tokens.spacing;
    return Padding(
      padding: EdgeInsets.only(
        left: spacing.md,
        right: spacing.md,
        top: spacing.sm,
        bottom: spacing.md + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: spacing.xl,
              height: spacing.xs,
              decoration: BoxDecoration(
                color: tokens.colors.outline,
                borderRadius: tokens.radius.pill,
              ),
            ),
          ),
          SizedBox(height: spacing.md),
          Semantics(
            header: true,
            child: Text(
              title,
              style: tokens.typography.heading.copyWith(
                color: tokens.colors.onSurface,
              ),
            ),
          ),
          SizedBox(height: spacing.md),
          Flexible(child: SingleChildScrollView(child: child)),
        ],
      ),
    );
  }
}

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
  const new({required this.actions, super.key});

  final List<BrickSheetAction<T>> actions;

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required List<BrickSheetAction<T>> actions,
  }) {
    return BrickBottomSheet.show<T>(
      context: context,
      title: title,
      builder: (_) => BrickActionSheet<T>(actions: actions),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final action in actions)
          ListTile(
            minTileHeight: tokens.spacing.minTapTarget,
            contentPadding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(borderRadius: tokens.radius.control),
            leading: action.icon == null ? null : Icon(action.icon),
            iconColor: action.destructive
                ? tokens.colors.danger
                : tokens.colors.onSurface,
            title: Text(
              action.label,
              style: tokens.typography.body.copyWith(
                color: action.destructive
                    ? tokens.colors.danger
                    : tokens.colors.onSurface,
              ),
            ),
            onTap: () => Navigator.of(context).pop(action.value),
          ),
      ],
    );
  }
}
