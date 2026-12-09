import 'package:brick_ui/src/theme/brick_theme.dart';
import 'package:brick_ui/src/tokens/brick_colors.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class BrickDarkZone extends StatelessWidget {
  const new({required this.child, this.accent, super.key});

  final Widget child;
  final BrickAccent? accent;

  @override
  Widget build(BuildContext context) {
    final data = BrickTheme.dark(accent: accent);
    final tokens = data.extension<BrickTokens>() ?? BrickTokens.dark;
    return Theme(
      data: data,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: DefaultTextStyle.merge(
          style: TextStyle(color: tokens.colors.onSurface),
          child: child,
        ),
      ),
    );
  }
}
