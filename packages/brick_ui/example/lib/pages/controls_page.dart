import 'package:brick_ui/brick_ui.dart';
import 'package:brick_ui_gallery/pages/controls_extras.dart';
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
    final spacing = context.brick.spacing;
    final gap = SizedBox(height: spacing.md);
    return BrickScaffold(
      title: 'Controls',
      largeTitle: true,
      bottomNavigation: widget.tabBar,
      body: ListView(
        padding: EdgeInsets.only(bottom: spacing.xxxl * 2),
        children: [
          BrickSegmentedChoice<String>(
            segments: const [
              BrickSegment(value: 'doc', label: 'Document'),
              BrickSegment(value: 'id', label: 'ID card'),
              BrickSegment(value: 'book', label: 'Book'),
            ],
            selected: _mode,
            onChanged: (value) => setState(() => _mode = value),
          ),
          gap,
          BrickButton(label: 'Scan document', onPressed: () {}, expand: true),
          SizedBox(height: spacing.sm),
          Row(
            children: [
              Expanded(
                child: BrickButton(
                  label: 'Import',
                  icon: Icons.photo_library_outlined,
                  variant: BrickButtonVariant.secondary,
                  onPressed: () {},
                  expand: true,
                ),
              ),
              SizedBox(width: spacing.sm),
              Expanded(
                child: BrickButton(
                  label: 'Share',
                  icon: Icons.ios_share,
                  variant: BrickButtonVariant.gray,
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
              BrickButton(
                label: 'Plain',
                variant: BrickButtonVariant.quiet,
                size: BrickButtonSize.small,
                onPressed: () {},
              ),
              BrickButton(
                label: 'Delete',
                variant: BrickButtonVariant.danger,
                size: BrickButtonSize.small,
                onPressed: () {},
              ),
              BrickButton(
                label: 'Saving',
                size: BrickButtonSize.small,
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
                BrickChip(
                  label: label,
                  selected: _filter == label,
                  onTap: () => setState(() => _filter = label),
                ),
            ],
          ),
          gap,
          BrickListSection(
            header: 'Adjust',
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: spacing.md),
                child: BrickSlider(
                  value: _brightness,
                  semanticLabel: 'Brightness',
                  leadingIcon: Icons.brightness_low,
                  trailingIcon: Icons.brightness_high,
                  onChanged: (value) => setState(() => _brightness = value),
                ),
              ),
              BrickListItem(
                title: 'Copies',
                icon: Icons.copy_all_outlined,
                hue: BrickHue.indigo,
                trailing: BrickStepper(
                  value: _copies,
                  min: 1,
                  max: 9,
                  decreaseLabel: 'Fewer copies',
                  increaseLabel: 'More copies',
                  onChanged: (value) => setState(() => _copies = value),
                ),
              ),
              BrickListItem(
                title: 'Flash',
                icon: Icons.flash_on,
                hue: BrickHue.amber,
                trailing: BrickSwitch(
                  value: _flash,
                  semanticLabel: 'Flash',
                  onChanged: (value) => setState(() => _flash = value),
                ),
              ),
            ],
          ),
          gap,
          const BrickInput(label: 'Document name', hint: 'Untitled scan'),
          SizedBox(height: spacing.sm),
          const BrickInput(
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
