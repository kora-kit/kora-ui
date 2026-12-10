import 'package:flutter/services.dart';
import 'package:kora_ui/src/theme/kora_theme.dart';
import 'package:kora_ui/src/tokens/kora_colors.dart';
import 'package:kora_ui/src/tokens/kora_tokens.dart';
import 'package:material_ui/material_ui.dart';

class KoraDarkZone extends StatelessWidget {
  const new({required this.child, this.accent, super.key});

  final Widget child;
  final KoraAccent? accent;

  @override
  Widget build(BuildContext context) {
    final data = KoraTheme.dark(accent: accent);
    final tokens = data.extension<KoraTokens>() ?? KoraTokens.dark;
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
