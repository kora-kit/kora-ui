import 'package:kora_ui/kora_ui.dart';
import 'package:kora_ui_gallery/pages/lists_extras.dart';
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
    return KoraScaffold.slivers(
      title: 'Library',
      largeTitle: true,
      actions: [
        KoraIconButton(icon: Icons.add, label: 'Add', onPressed: () {}),
      ],
      bottomNavigation: widget.tabBar,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(bottom: context.kora.spacing.sm),
            child: KoraSearchBar(hint: 'Search documents', onTap: () {}),
          ),
        ),
        SliverList.list(
          children: [
            KoraListSection(
              header: 'Recent',
              children: [
                KoraListItem(
                  title: 'Receipts',
                  subtitle: '14 pages · today',
                  icon: Icons.receipt_long,
                  hue: KoraHue.cobalt,
                  onTap: () {},
                ),
                KoraListItem(
                  title: 'Passport',
                  subtitle: '2 pages · yesterday',
                  icon: Icons.badge_outlined,
                  hue: KoraHue.lagoon,
                  onTap: () {},
                ),
                KoraListItem(
                  title: 'Lease agreement',
                  subtitle: '9 pages · 3 Dec',
                  icon: Icons.description_outlined,
                  hue: KoraHue.violet,
                  value: 'Locked',
                  onTap: () {},
                ),
              ],
            ),
            KoraListSection(
              header: 'Capture',
              footer: 'Text recognition runs on this device only.',
              children: [
                KoraSwitchItem(
                  title: 'Auto-crop',
                  icon: Icons.crop,
                  hue: KoraHue.amber,
                  value: _autoCrop,
                  onChanged: (value) => setState(() => _autoCrop = value),
                ),
                KoraSwitchItem(
                  title: 'Recognise text',
                  icon: Icons.text_fields,
                  hue: KoraHue.green,
                  value: _ocr,
                  onChanged: (value) => setState(() => _ocr = value),
                ),
                KoraListItem(
                  title: 'Default format',
                  icon: Icons.picture_as_pdf_outlined,
                  hue: KoraHue.rose,
                  value: 'PDF',
                  onTap: () {},
                ),
              ],
            ),
            KoraListSection(
              children: [
                KoraListItem(
                  title: 'Delete all documents',
                  destructive: true,
                  onTap: () {},
                ),
              ],
            ),
            const ListsExtras(),
            SizedBox(height: context.kora.spacing.xxxl * 2),
          ],
        ),
      ],
    );
  }
}
