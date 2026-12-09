import 'package:brick_ui/src/tokens/brick_colors.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

part 'brick_avatar_group.dart';
part 'brick_avatar_presence.dart';

enum BrickAvatarSize { small, medium, large }

enum BrickPresence { online, away, busy, offline }

class BrickAvatar extends StatelessWidget {
  const new({
    this.initials,
    this.image,
    this.icon,
    this.hue = BrickHue.accent,
    this.size = BrickAvatarSize.medium,
    this.status,
    this.statusLabel,
    this.semanticLabel,
    this.onRaised = false,
    super.key,
  }) : assert(
         status == null || statusLabel != null,
         'A status needs a statusLabel',
       );

  final String? initials;
  final ImageProvider? image;
  final IconData? icon;
  final BrickHue hue;
  final BrickAvatarSize size;
  final BrickPresence? status;
  final String? statusLabel;
  final String? semanticLabel;
  final bool onRaised;

  BrickAvatar sized(BrickAvatarSize size, {required bool onRaised}) =>
      BrickAvatar(
        initials: initials,
        image: image,
        icon: icon,
        hue: hue,
        size: size,
        status: status,
        statusLabel: statusLabel,
        semanticLabel: semanticLabel,
        onRaised: onRaised,
        key: key,
      );

  static double dimensionOf(BrickTokens tokens, BrickAvatarSize size) =>
      switch (size) {
        BrickAvatarSize.small => tokens.spacing.xl,
        BrickAvatarSize.medium => tokens.spacing.iconTile,
        BrickAvatarSize.large => tokens.spacing.xxxl,
      };

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final dimension = dimensionOf(tokens, size);
    final status = this.status;
    final label = [?semanticLabel, if (status != null) ?statusLabel].join(', ');
    final face = _Face(avatar: this, dimension: dimension);
    return Semantics(
      label: label.isEmpty ? null : label,
      image: image != null,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: dimension,
        child: status == null
            ? face
            : Stack(
                clipBehavior: Clip.none,
                children: [
                  face,
                  PositionedDirectional(
                    end: 0,
                    bottom: 0,
                    child: _PresenceDot(
                      presence: status,
                      dimension: dimension,
                      ring: onRaised
                          ? tokens.colors.surfaceRaised
                          : tokens.colors.surface,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _Face extends StatelessWidget {
  const new({required this.avatar, required this.dimension});

  final BrickAvatar avatar;
  final double dimension;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final fill = Color.alphaBlend(
      colors.hue(avatar.hue).withValues(alpha: colors.primaryTint.a * 2),
      colors.surfaceContainer,
    );
    final fallback = _Monogram(avatar: avatar, dimension: dimension);
    final image = avatar.image;
    return ClipOval(
      child: ColoredBox(
        color: fill,
        child: SizedBox.square(
          dimension: dimension,
          child: image == null
              ? fallback
              : Image(
                  image: image,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) => fallback,
                ),
        ),
      ),
    );
  }
}

class _Monogram extends StatelessWidget {
  const new({required this.avatar, required this.dimension});

  final BrickAvatar avatar;
  final double dimension;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final ink = tokens.colors.onSurface;
    final initials = avatar.initials;
    final style = switch (avatar.size) {
      BrickAvatarSize.small => tokens.typography.caption,
      BrickAvatarSize.medium => tokens.typography.label,
      BrickAvatarSize.large => tokens.typography.title,
    };
    return Padding(
      padding: EdgeInsets.all(dimension / 6),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: initials != null && initials.isNotEmpty
            ? Text(
                initials,
                maxLines: 1,
                textScaler: TextScaler.noScaling,
                style: style.copyWith(
                  color: ink,
                  fontWeight: tokens.typography.label.fontWeight,
                ),
              )
            : Icon(
                avatar.icon ?? Icons.person_rounded,
                size: dimension / 2,
                color: ink,
              ),
      ),
    );
  }
}
