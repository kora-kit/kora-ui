import 'package:kora_ui/kora_ui.dart';
import 'package:kora_ui_gallery/pages/controls_extras.dart';
import 'package:material_ui/material_ui.dart';

class ControlsPage extends StatefulWidget {
  const new({required this.tabBar, super.key});

  final Widget tabBar;

  @override
  State<ControlsPage> createState() => _ControlsPageState();
}

class _ControlsPageState extends State<ControlsPage> {
  String _mode = 'doc';
  double _brightness = 0.6;
  int _copies = 2;
  bool _flash = true;
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final spacing = context.kora.spacing;
    final gap = SizedBox(height: spacing.md);
    return KoraScaffold(
      title: 'Controls',
      largeTitle: true,
      bottomNavigation: widget.tabBar,
      body: ListView(
        padding: EdgeInsets.only(bottom: spacing.xxxl * 2),
        children: [
          KoraSegmentedChoice<String>(
            segments: const [
              KoraSegment(value: 'doc', label: 'Document'),
              KoraSegment(value: 'id', label: 'ID card'),
              KoraSegment(value: 'book', label: 'Book'),
            ],
            selected: _mode,
            onChanged: (value) => setState(() => _mode = value),
          ),
          gap,
          KoraButton(label: 'Scan document', onPressed: () {}, expand: true),
          SizedBox(height: spacing.sm),
          Row(
            children: [
              Expanded(
                child: KoraButton(
                  label: 'Import',
                  icon: Icons.photo_library_outlined,
                  variant: KoraButtonVariant.secondary,
                  onPressed: () {},
                  expand: true,
                ),
              ),
              SizedBox(width: spacing.sm),
              Expanded(
                child: KoraButton(
                  label: 'Share',
                  icon: Icons.ios_share,
                  variant: KoraButtonVariant.gray,
                  onPressed: () {},
                  expand: true,
                ),
              ),
            ],
          ),
          SizedBox(height: spacing.sm),
          Wrap(
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            children: [
              KoraButton(
                label: 'Plain',
                variant: KoraButtonVariant.quiet,
                size: KoraButtonSize.small,
                onPressed: () {},
              ),
              KoraButton(
                label: 'Delete',
                variant: KoraButtonVariant.danger,
                size: KoraButtonSize.small,
                onPressed: () {},
              ),
              KoraButton(
                label: 'Saving',
                size: KoraButtonSize.small,
                loading: true,
                onPressed: () {},
              ),
            ],
          ),
          gap,
          Wrap(
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            children: [
              for (final label in const ['All', 'Receipts', 'IDs', 'Notes'])
                KoraChip(
                  label: label,
                  selected: _filter == label,
                  onTap: () => setState(() => _filter = label),
                ),
            ],
          ),
          gap,
          KoraListSection(
            header: 'Adjust',
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: spacing.md),
                child: KoraSlider(
                  value: _brightness,
                  semanticLabel: 'Brightness',
                  leadingIcon: Icons.brightness_low,
                  trailingIcon: Icons.brightness_high,
                  onChanged: (value) => setState(() => _brightness = value),
                ),
              ),
              KoraListItem(
                title: 'Copies',
                icon: Icons.copy_all_outlined,
                hue: KoraHue.indigo,
                trailing: KoraStepper(
                  value: _copies,
                  min: 1,
                  max: 9,
                  decreaseLabel: 'Fewer copies',
                  increaseLabel: 'More copies',
                  onChanged: (value) => setState(() => _copies = value),
                ),
              ),
              KoraListItem(
                title: 'Flash',
                icon: Icons.flash_on,
                hue: KoraHue.amber,
                trailing: KoraSwitch(
                  value: _flash,
                  semanticLabel: 'Flash',
                  onChanged: (value) => setState(() => _flash = value),
                ),
              ),
            ],
          ),
          gap,
          const KoraInput(label: 'Document name', hint: 'Untitled scan'),
          SizedBox(height: spacing.sm),
          const KoraInput(
            label: 'Password',
            hint: 'At least 8 characters',
            errorText: 'Too short',
          ),
          const ControlsExtras(),
        ],
      ),
    );
  }
}
