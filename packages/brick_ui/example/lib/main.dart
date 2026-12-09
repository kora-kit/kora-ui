import 'package:brick_ui/brick_ui.dart';
import 'package:brick_ui_gallery/pages/content_page.dart';
import 'package:brick_ui_gallery/pages/controls_page.dart';
import 'package:brick_ui_gallery/pages/lists_page.dart';
import 'package:brick_ui_gallery/pages/overlays_page.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const GalleryApp());

class GalleryApp extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Brick UI',
    theme: BrickTheme.light(accent: BrickAccent.ember),
    darkTheme: BrickTheme.dark(accent: BrickAccent.ember),
    home: const GalleryHome(),
  );
}

class GalleryHome extends StatefulWidget {
  const new({super.key});

  @override
  State<GalleryHome> createState() => _GalleryHomeState();
}

class _GalleryHomeState extends State<GalleryHome> {
  int _tab = 0;

  static const _items = [
    BrickTabItem(
      icon: Icons.list_alt_outlined,
      selectedIcon: Icons.list_alt,
      label: 'Lists',
    ),
    BrickTabItem(
      icon: Icons.tune_outlined,
      selectedIcon: Icons.tune,
      label: 'Controls',
    ),
    BrickTabItem(
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard,
      label: 'Content',
    ),
    BrickTabItem(
      icon: Icons.layers_outlined,
      selectedIcon: Icons.layers,
      label: 'Overlays',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final bar = BrickTabBar(
      items: _items,
      selectedIndex: _tab,
      onSelected: (index) => setState(() => _tab = index),
      centerAction: BrickTabAction(
        icon: Icons.add,
        label: 'New scan',
        onPressed: () => BrickToast.show(
          context,
          message: 'Scanning 3 of 12',
          icon: Icons.document_scanner_outlined,
          live: true,
        ),
      ),
    );
    return switch (_tab) {
      0 => ListsPage(tabBar: bar),
      1 => ControlsPage(tabBar: bar),
      2 => ContentPage(tabBar: bar),
      _ => OverlaysPage(tabBar: bar),
    };
  }
}
