import 'package:brick_ui/brick_ui.dart';
import 'package:brick_ui_gallery/pages/content_extras.dart';
import 'package:material_ui/material_ui.dart';

class ContentPage extends StatelessWidget {
  const new({required this.tabBar, super.key});

  final Widget tabBar;

  @override
  Widget build(BuildContext context) {
    final spacing = context.brick.spacing;
    final gap = SizedBox(height: spacing.md);
    return BrickScaffold(
      title: 'Overview',
      subtitle: 'Wednesday 9 December',
      largeTitle: true,
      bottomNavigation: tabBar,
      body: ListView(
        padding: EdgeInsets.only(bottom: spacing.xxxl * 2),
        children: [
          BrickHero(
            label: 'Space you can free',
            figure: '2.4 GB',
            detail: '312 duplicates and blurry shots',
            side: BrickStatRing(
              fraction: 0.68,
              value: '68%',
              label: 'full',
              size: spacing.xxxl + spacing.xl,
              onHero: true,
            ),
            action: BrickButton(
              label: 'Review',
              variant: BrickButtonVariant.inverse,
              size: BrickButtonSize.small,
              onPressed: () {},
            ),
          ),
          gap,
          const BrickStatusBanner(
            message: 'Backup finished. 1,204 items are safe on this phone.',
            tone: BrickTone.success,
          ),
          gap,
          BrickSectionHeader(
            title: 'Highlights',
            actionLabel: 'See all',
            onAction: () {},
          ),
          BrickCardItem(
            title: 'Similar photos',
            subtitle: '48 groups',
            icon: Icons.photo_library,
            hue: BrickHue.violet,
            value: '1.1 GB',
            onTap: () {},
          ),
          SizedBox(height: spacing.sm),
          BrickCardItem(
            title: 'Large videos',
            subtitle: '12 clips',
            icon: Icons.movie,
            hue: BrickHue.rose,
            value: '860 MB',
            onTap: () {},
          ),
          gap,
          const BrickStorageMeter(
            label: 'Storage',
            valueLabel: '96 of 128 GB',
            fraction: 0.75,
            detail: 'Photos take most of the space',
          ),
          gap,
          Wrap(
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            children: const [
              BrickBadge(label: 'On device', icon: Icons.lock_outline),
              BrickBadge(label: 'Synced', tone: BrickBadgeTone.success),
              BrickBadge(label: 'Needs review', tone: BrickBadgeTone.warning),
            ],
          ),
          gap,
          const BrickProgress(label: 'Recognising text', value: 0.42),
          gap,
          const ContentExtras(),
          SizedBox(height: spacing.xxxl * 2),
        ],
      ),
    );
  }
}
