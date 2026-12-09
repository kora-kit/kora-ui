import 'package:brick_ui/src/theme/brick_theme.dart';
import 'package:brick_ui/src/tokens/brick_colors.dart';
import 'package:material_ui/material_ui.dart';

class BrickDarkZone extends StatelessWidget {
  const new({required this.child, this.accent, super.key});

  final Widget child;
  final BrickAccent? accent;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: BrickTheme.dark(accent: accent),
      child: child,
    );
  }
}
