import 'package:brick_ui/brick_ui.dart';
import 'package:brick_ui_gallery/pages/lists_extras.dart';
import 'package:material_ui/material_ui.dart';

class ListsPage extends StatefulWidget {
  const new({required this.tabBar, super.key});

  final Widget tabBar;

  @override
  State<ListsPage> createState() => _ListsPageState();
}

class _ListsPageState extends State<ListsPage> {
  bool _autoCrop = true;
  bool _ocr = false;

  @override
  Widget build(BuildContext context) {
    return BrickScaffold.slivers(
      title: 'Library',
      largeTitle: true,
      actions: [
        BrickIconButton(icon: Icons.add, label: 'Add', onPressed: () {}),
      ],
      bottomNavigation: widget.tabBar,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(bottom: context.brick.spacing.sm),
            child: BrickSearchBar(hint: 'Search documents', onTap: () {}),
          ),
        ),
        SliverList.list(
          children: [
            BrickListSection(
              header: 'Recent',
              children: [
                BrickListItem(
                  title: 'Receipts',
                  subtitle: '14 pages · today',
                  icon: Icons.receipt_long,
                  hue: BrickHue.cobalt,
                  onTap: () {},
                ),
                BrickListItem(
                  title: 'Passport',
                  subtitle: '2 pages · yesterday',
                  icon: Icons.badge_outlined,
                  hue: BrickHue.lagoon,
                  onTap: () {},
                ),
                BrickListItem(
                  title: 'Lease agreement',
                  subtitle: '9 pages · 3 Dec',
                  icon: Icons.description_outlined,
                  hue: BrickHue.violet,
                  value: 'Locked',
                  onTap: () {},
                ),
              ],
            ),
            BrickListSection(
              header: 'Capture',
              footer: 'Text recognition runs on this device only.',
              children: [
                BrickSwitchItem(
                  title: 'Auto-crop',
                  icon: Icons.crop,
                  hue: BrickHue.amber,
                  value: _autoCrop,
                  onChanged: (value) => setState(() => _autoCrop = value),
                ),
                BrickSwitchItem(
                  title: 'Recognise text',
                  icon: Icons.text_fields,
                  hue: BrickHue.green,
                  value: _ocr,
                  onChanged: (value) => setState(() => _ocr = value),
                ),
                BrickListItem(
                  title: 'Default format',
                  icon: Icons.picture_as_pdf_outlined,
                  hue: BrickHue.rose,
                  value: 'PDF',
                  onTap: () {},
                ),
              ],
            ),
            BrickListSection(
              children: [
                BrickListItem(
                  title: 'Delete all documents',
                  destructive: true,
                  onTap: () {},
                ),
              ],
            ),
            const ListsExtras(),
            SizedBox(height: context.brick.spacing.xxxl * 2),
          ],
        ),
      ],
    );
  }
}
