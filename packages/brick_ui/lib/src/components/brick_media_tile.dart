import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickMediaTile extends StatelessWidget {
  const new({
    required this.placeholderIcon,
    this.image,
    this.badges = const [],
    this.caption,
    super.key,
  });

  final IconData placeholderIcon;
  final ImageProvider? image;
  final List<Widget> badges;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final image = this.image;
    final caption = this.caption;
    final placeholder = _Placeholder(icon: placeholderIcon);
    return ColoredBox(
      color: tokens.colors.surface,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (image == null)
            placeholder
          else
            Image(
              image: image,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => placeholder,
            ),
          if (badges.isNotEmpty)
            PositionedDirectional(
              top: tokens.spacing.xs,
              start: tokens.spacing.xs,
              end: tokens.spacing.xs,
              child: Wrap(
                spacing: tokens.spacing.xs,
                runSpacing: tokens.spacing.xs,
                children: badges,
              ),
            ),
          if (caption != null)
            PositionedDirectional(
              bottom: tokens.spacing.xs,
              end: tokens.spacing.xs,
              child: _Caption(text: caption),
            ),
        ],
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const new({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return Center(
      child: Icon(icon, size: tokens.spacing.xl, color: tokens.colors.muted),
    );
  }
}

class _Caption extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.colors.surfaceRaised,
        borderRadius: tokens.radius.pill,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: tokens.spacing.sm,
          vertical: tokens.spacing.xxs,
        ),
        child: Text(
          text,
          maxLines: 1,
          style: tokens.typography.caption.copyWith(
            color: tokens.colors.onSurface,
          ),
        ),
      ),
    );
  }
}
