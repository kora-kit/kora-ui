import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickSectionHeader extends StatelessWidget {
  const new({required this.title, this.detail, this.action, super.key});

  final String title;
  final String? detail;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final detail = this.detail;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        top: tokens.spacing.lg,
        bottom: tokens.spacing.sm,
        start: tokens.spacing.xs,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: tokens.typography.title.copyWith(
                      color: tokens.colors.onSurface,
                    ),
                  ),
                  if (detail != null)
                    Text(
                      detail,
                      style: tokens.typography.caption.copyWith(
                        color: tokens.colors.muted,
                      ),
                    ),
                ],
              ),
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}
