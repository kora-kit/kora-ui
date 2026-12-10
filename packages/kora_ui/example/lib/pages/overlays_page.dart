import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class OverlaysPage extends StatelessWidget {
  const new({required this.tabBar, super.key});

  final Widget tabBar;

  @override
  Widget build(BuildContext context) {
    return KoraScaffold(
      title: 'Overlays',
      largeTitle: true,
      bottomNavigation: tabBar,
      body: ListView(
        children: [
          KoraListSection(
            header: 'Present',
            children: [
              KoraListItem(
                title: 'Sheet',
                icon: Icons.vertical_align_top,
                hue: KoraHue.cobalt,
                onTap: () => KoraBottomSheet.show<void>(
                  context: context,
                  title: 'Export',
                  closeLabel: 'Done',
                  grouped: true,
                  builder: (context) => const _SheetBody(),
                ),
              ),
              KoraListItem(
                title: 'Action sheet',
                icon: Icons.more_horiz,
                onTap: () => KoraActionSheet.show<String>(
                  context: context,
                  title: 'Lease agreement',
                  message: '9 pages',
                  cancelLabel: 'Cancel',
                  actions: const [
                    KoraSheetAction(value: 'share', label: 'Share'),
                    KoraSheetAction(value: 'rename', label: 'Rename'),
                    KoraSheetAction(
                      value: 'delete',
                      label: 'Delete',
                      destructive: true,
                    ),
                  ],
                ),
              ),
              KoraListItem(
                title: 'Alert',
                icon: Icons.warning_amber_rounded,
                hue: KoraHue.amber,
                onTap: () => KoraAlert.show<bool>(
                  context,
                  title: 'Delete 3 documents?',
                  message: 'They are removed from this phone for good.',
                  actions: const [
                    KoraAlertAction(value: false, label: 'Cancel'),
                    KoraAlertAction(
                      value: true,
                      label: 'Delete',
                      destructive: true,
                    ),
                  ],
                ),
              ),
              KoraListItem(
                title: 'Toast',
                icon: Icons.notifications_none,
                hue: KoraHue.green,
                onTap: () => KoraToast.show(
                  context,
                  message: 'Saved to Library',
                  icon: Icons.check_circle,
                  tone: KoraTone.success,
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
    final spacing = context.kora.spacing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        KoraListSection(
          children: [
            KoraListItem(title: 'PDF', value: '2.1 MB', onTap: () {}),
            KoraListItem(title: 'Images', value: '9 files', onTap: () {}),
            KoraListItem(title: 'Text', value: '14 KB', onTap: () {}),
          ],
        ),
        SizedBox(height: spacing.md),
        KoraButton(label: 'Export', onPressed: () {}, expand: true),
      ],
    );
  }
}
