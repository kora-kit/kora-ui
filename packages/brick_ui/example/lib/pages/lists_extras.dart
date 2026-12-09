import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class ListsExtras extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.brick.spacing;
    final gap = SizedBox(height: spacing.md);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        gap,
        BrickListSection(
          header: 'Swipe a row',
          children: [
            BrickSwipeActions(
              fullSwipe: true,
              actions: [
                BrickSwipeAction(
                  label: 'Pin',
                  icon: Icons.push_pin,
                  onPressed: () {},
                ),
                BrickSwipeAction(
                  label: 'Delete',
                  icon: Icons.delete,
                  tone: BrickSwipeTone.danger,
                  onPressed: () {},
                ),
              ],
              child: BrickListItem(
                title: 'Lease 2026',
                subtitle: '4 pages',
                icon: Icons.description,
                hue: BrickHue.cobalt,
                onTap: () {},
              ),
            ),
            const BrickExpandable(
              title: 'What gets kept?',
              icon: Icons.help_outline,
              hue: BrickHue.indigo,
              child: Text(
                'Only the pages you keep. Everything stays on this phone.',
              ),
            ),
          ],
        ),
        gap,
        const BrickListSection(
          header: 'Loading',
          children: [BrickSkeletonRow(), BrickSkeletonRow(showIcon: false)],
        ),
      ],
    );
  }
}
