import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class ListsExtras extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.kora.spacing;
    final gap = SizedBox(height: spacing.md);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        gap,
        KoraListSection(
          header: 'Swipe a row',
          children: [
            KoraSwipeActions(
              fullSwipe: true,
              actions: [
                KoraSwipeAction(
                  label: 'Pin',
                  icon: Icons.push_pin,
                  onPressed: () {},
                ),
                KoraSwipeAction(
                  label: 'Delete',
                  icon: Icons.delete,
                  tone: KoraSwipeTone.danger,
                  onPressed: () {},
                ),
              ],
              child: KoraListItem(
                title: 'Lease 2026',
                subtitle: '4 pages',
                icon: Icons.description,
                hue: KoraHue.cobalt,
                onTap: () {},
              ),
            ),
            const KoraExpandable(
              title: 'What gets kept?',
              icon: Icons.help_outline,
              hue: KoraHue.indigo,
              child: Text(
                'Only the pages you keep. Everything stays on this phone.',
              ),
            ),
          ],
        ),
        gap,
        const KoraListSection(
          header: 'Loading',
          children: [KoraSkeletonRow(), KoraSkeletonRow(showIcon: false)],
        ),
      ],
    );
  }
}
