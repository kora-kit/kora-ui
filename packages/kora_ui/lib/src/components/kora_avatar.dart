import 'package:kora_ui/src/tokens/kora_colors.dart';
import 'package:kora_ui/src/tokens/kora_tokens.dart';
import 'package:material_ui/material_ui.dart';

part 'kora_avatar_group.dart';
part 'kora_avatar_presence.dart';

enum KoraAvatarSize { small, medium, large }

enum KoraPresence { online, away, busy, offline }

class KoraAvatar extends StatelessWidget {
  const new({
    this.initials,
    this.image,
    this.icon,
    this.hue = KoraHue.accent,
    this.size = KoraAvatarSize.medium,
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
  final KoraHue hue;
  final KoraAvatarSize size;
  final KoraPresence? status;
  final String? statusLabel;
  final String? semanticLabel;
  final bool onRaised;

  KoraAvatar sized(KoraAvatarSize size, {required bool onRaised}) => KoraAvatar(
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

  static double dimensionOf(KoraTokens tokens, KoraAvatarSize size) =>
      switch (size) {
        KoraAvatarSize.small => tokens.spacing.xl,
        KoraAvatarSize.medium => tokens.spacing.iconTile,
        KoraAvatarSize.large => tokens.spacing.xxxl,
      };

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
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

  final KoraAvatar avatar;
  final double dimension;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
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

  final KoraAvatar avatar;
  final double dimension;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
    final ink = tokens.colors.onSurface;
    final initials = avatar.initials;
    final style = switch (avatar.size) {
      KoraAvatarSize.small => tokens.typography.caption,
      KoraAvatarSize.medium => tokens.typography.label,
      KoraAvatarSize.large => tokens.typography.title,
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
