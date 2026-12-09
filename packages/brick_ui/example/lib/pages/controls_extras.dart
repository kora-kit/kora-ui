import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class ControlsExtras extends StatefulWidget {
  const new({super.key});

  @override
  State<ControlsExtras> createState() => _ControlsExtrasState();
}

class _ControlsExtrasState extends State<ControlsExtras> {
  bool _ocr = true;
  bool _pages = false;
  String _quality = 'balanced';
  int _stars = 4;
  bool _dark = false;
  double _size = 0.42;

  @override
  Widget build(BuildContext context) {
    final spacing = context.brick.spacing;
    final gap = SizedBox(height: spacing.md);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        gap,
        const BrickSectionHeader(eyebrow: 'Upgrade', title: 'Actions'),
        BrickButton(
          label: 'Unlock everything',
          badge: 'ONCE',
          onPressed: () {},
          expand: true,
        ),
        SizedBox(height: spacing.sm),
        BrickButton(
          label: 'Restore purchase',
          variant: BrickButtonVariant.outline,
          onPressed: () {},
          expand: true,
        ),
        gap,
        BrickListSection(
          header: 'Export',
          children: [
            BrickCheckItem(
              title: 'Recognise text',
              subtitle: 'Makes the PDF searchable',
              icon: Icons.text_fields,
              hue: BrickHue.indigo,
              value: _ocr,
              onChanged: (value) => setState(() => _ocr = value),
            ),
            BrickCheckItem(
              title: 'Number the pages',
              icon: Icons.format_list_numbered,
              hue: BrickHue.green,
              value: _pages,
              onChanged: (value) => setState(() => _pages = value),
            ),
          ],
        ),
        gap,
        BrickRadioGroup<String>(
          header: 'Quality',
          options: const [
            BrickRadioOption(value: 'small', title: 'Small file'),
            BrickRadioOption(value: 'balanced', title: 'Balanced'),
            BrickRadioOption(value: 'best', title: 'Best quality'),
          ],
          value: _quality,
          onChanged: (value) => setState(() => _quality = value),
        ),
        gap,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing.md),
          child: BrickSlider(
            value: _size,
            label: 'Margin',
            valueLabel: '${(_size * 24).round()} mm',
            semanticLabel: 'Margin',
            onChanged: (value) => setState(() => _size = value),
          ),
        ),
        gap,
        Row(
          children: [
            BrickRating(
              value: _stars,
              semanticLabel: 'Rating',
              onChanged: (value) => setState(() => _stars = value),
            ),
            const Spacer(),
            BrickSwap(
              value: _dark,
              onIcon: Icons.dark_mode,
              offIcon: Icons.light_mode,
              semanticLabel: 'Dark pages',
              onChanged: (value) => setState(() => _dark = value),
            ),
          ],
        ),
        gap,
        const BrickSectionHeader(eyebrow: 'Lock', title: 'Passcode'),
        const BrickPasscode(semanticLabel: 'Passcode', obscure: true),
      ],
    );
  }
}
