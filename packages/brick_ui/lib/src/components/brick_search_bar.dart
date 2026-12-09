import 'package:brick_ui/src/feedback/brick_pressable.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickSearchBar extends StatelessWidget {
  const new({required this.hint, required this.onTap, super.key});

  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    return Semantics(
      textField: true,
      child: BrickPressable(
        onTap: onTap,
        semanticLabel: hint,
        borderRadius: tokens.radius.control,
        child: ExcludeSemantics(
          child: Container(
            constraints: BoxConstraints(
              minHeight: tokens.spacing.controlHeight - tokens.spacing.sm,
            ),
            padding: EdgeInsets.symmetric(horizontal: tokens.spacing.md),
            decoration: BoxDecoration(
              color: colors.surfaceContainer,
              borderRadius: tokens.radius.control,
              border: Border.all(color: colors.outline),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.search_rounded,
                  color: colors.muted,
                  size: tokens.spacing.lg - tokens.spacing.xxs,
                ),
                SizedBox(width: tokens.spacing.sm),
                Expanded(
                  child: Text(
                    hint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.body.copyWith(color: colors.muted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
