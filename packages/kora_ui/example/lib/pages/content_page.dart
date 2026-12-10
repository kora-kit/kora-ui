import 'package:kora_ui/kora_ui.dart';
import 'package:kora_ui_gallery/pages/content_extras.dart';
import 'package:material_ui/material_ui.dart';

class ContentPage extends StatelessWidget {
  const new({required this.tabBar, super.key});

  final Widget tabBar;

  @override
  Widget build(BuildContext context) {
    final spacing = context.kora.spacing;
    final gap = SizedBox(height: spacing.md);
    return KoraScaffold(
      title: 'Overview',
      subtitle: 'Wednesday 9 December',
      largeTitle: true,
      bottomNavigation: tabBar,
      body: ListView(
        padding: EdgeInsets.only(bottom: spacing.xxxl * 2),
        children: [
          KoraHero(
            label: 'Space you can free',
            figure: '2.4 GB',
            detail: '312 duplicates and blurry shots',
            side: KoraStatRing(
              fraction: 0.68,
              value: '68%',
              label: 'full',
              size: spacing.xxxl + spacing.xl,
              onHero: true,
            ),
            action: KoraButton(
              label: 'Review',
              variant: KoraButtonVariant.inverse,
              size: KoraButtonSize.small,
              onPressed: () {},
            ),
          ),
          gap,
          const KoraStatusBanner(
            message: 'Backup finished. 1,204 items are safe on this phone.',
            tone: KoraTone.success,
          ),
          gap,
          KoraSectionHeader(
            title: 'Highlights',
            actionLabel: 'See all',
            onAction: () {},
          ),
          KoraCardItem(
            title: 'Similar photos',
            subtitle: '48 groups',
            icon: Icons.photo_library,
            hue: KoraHue.violet,
            value: '1.1 GB',
            onTap: () {},
          ),
          SizedBox(height: spacing.sm),
          KoraCardItem(
            title: 'Large videos',
            subtitle: '12 clips',
            icon: Icons.movie,
            hue: KoraHue.rose,
            value: '860 MB',
            onTap: () {},
          ),
          gap,
          const KoraStorageMeter(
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
              KoraBadge(label: 'On device', icon: Icons.lock_outline),
              KoraBadge(label: 'Synced', tone: KoraBadgeTone.success),
              KoraBadge(label: 'Needs review', tone: KoraBadgeTone.warning),
            ],
          ),
          gap,
          const KoraProgress(label: 'Recognising text', value: 0.42),
          gap,
          const ContentExtras(),
          SizedBox(height: spacing.xxxl * 2),
        ],
      ),
    );
  }
}
