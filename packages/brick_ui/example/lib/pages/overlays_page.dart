import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class OverlaysPage extends StatelessWidget {
  const new({required this.tabBar, super.key});

  final Widget tabBar;

  @override
  Widget build(BuildContext context) {
    return BrickScaffold(
      title: 'Overlays',
      largeTitle: true,
      bottomNavigation: tabBar,
      body: ListView(
        children: [
          BrickListSection(
            header: 'Present',
            children: [
              BrickListItem(
                title: 'Sheet',
                icon: Icons.vertical_align_top,
                hue: BrickHue.cobalt,
                onTap: () => BrickBottomSheet.show<void>(
                  context: context,
                  title: 'Export',
                  closeLabel: 'Done',
                  grouped: true,
                  builder: (context) => const _SheetBody(),
                ),
              ),
              BrickListItem(
                title: 'Action sheet',
                icon: Icons.more_horiz,
                onTap: () => BrickActionSheet.show<String>(
                  context: context,
                  title: 'Lease agreement',
                  message: '9 pages',
                  cancelLabel: 'Cancel',
                  actions: const [
                    BrickSheetAction(value: 'share', label: 'Share'),
                    BrickSheetAction(value: 'rename', label: 'Rename'),
                    BrickSheetAction(
                      value: 'delete',
                      label: 'Delete',
                      destructive: true,
                    ),
                  ],
                ),
              ),
              BrickListItem(
                title: 'Alert',
                icon: Icons.warning_amber_rounded,
                hue: BrickHue.amber,
                onTap: () => BrickAlert.show<bool>(
                  context,
                  title: 'Delete 3 documents?',
                  message: 'They are removed from this phone for good.',
                  actions: const [
                    BrickAlertAction(value: false, label: 'Cancel'),
                    BrickAlertAction(
                      value: true,
                      label: 'Delete',
                      destructive: true,
                    ),
                  ],
                ),
              ),
              BrickListItem(
                title: 'Toast',
                icon: Icons.notifications_none,
                hue: BrickHue.green,
                onTap: () => BrickToast.show(
                  context,
                  message: 'Saved to Library',
                  icon: Icons.check_circle,
                  tone: BrickTone.success,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SheetBody extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final spacing = context.brick.spacing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        BrickListSection(
          children: [
            BrickListItem(title: 'PDF', value: '2.1 MB', onTap: () {}),
            BrickListItem(title: 'Images', value: '9 files', onTap: () {}),
            BrickListItem(title: 'Text', value: '14 KB', onTap: () {}),
          ],
        ),
        SizedBox(height: spacing.md),
        BrickButton(label: 'Export', onPressed: () {}, expand: true),
      ],
    );
  }
}
