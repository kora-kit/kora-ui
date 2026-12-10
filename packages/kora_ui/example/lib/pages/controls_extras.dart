import 'package:kora_ui/kora_ui.dart';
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
    final spacing = context.kora.spacing;
    final gap = SizedBox(height: spacing.md);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        gap,
        const KoraSectionHeader(eyebrow: 'Upgrade', title: 'Actions'),
        KoraButton(
          label: 'Unlock everything',
          badge: 'ONCE',
          onPressed: () {},
          expand: true,
        ),
        SizedBox(height: spacing.sm),
        KoraButton(
          label: 'Restore purchase',
          variant: KoraButtonVariant.outline,
          onPressed: () {},
          expand: true,
        ),
        gap,
        KoraListSection(
          header: 'Export',
          children: [
            KoraCheckItem(
              title: 'Recognise text',
              subtitle: 'Makes the PDF searchable',
              icon: Icons.text_fields,
              hue: KoraHue.indigo,
              value: _ocr,
              onChanged: (value) => setState(() => _ocr = value),
            ),
            KoraCheckItem(
              title: 'Number the pages',
              icon: Icons.format_list_numbered,
              hue: KoraHue.green,
              value: _pages,
              onChanged: (value) => setState(() => _pages = value),
            ),
          ],
        ),
        gap,
        KoraRadioGroup<String>(
          header: 'Quality',
          options: const [
            KoraRadioOption(value: 'small', title: 'Small file'),
            KoraRadioOption(value: 'balanced', title: 'Balanced'),
            KoraRadioOption(value: 'best', title: 'Best quality'),
          ],
          value: _quality,
          onChanged: (value) => setState(() => _quality = value),
        ),
        gap,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing.md),
          child: KoraSlider(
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
            KoraRating(
              value: _stars,
              semanticLabel: 'Rating',
              onChanged: (value) => setState(() => _stars = value),
            ),
            const Spacer(),
            KoraSwap(
              value: _dark,
              onIcon: Icons.dark_mode,
              offIcon: Icons.light_mode,
              semanticLabel: 'Dark pages',
              onChanged: (value) => setState(() => _dark = value),
            ),
          ],
        ),
        gap,
        const KoraSectionHeader(eyebrow: 'Lock', title: 'Passcode'),
        const KoraPasscode(semanticLabel: 'Passcode', obscure: true),
      ],
    );
  }
}
