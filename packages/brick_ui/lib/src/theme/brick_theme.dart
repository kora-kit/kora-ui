import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

abstract final class BrickTheme {
  static ThemeData light() => from(BrickTokens.light, Brightness.light);

  static ThemeData dark() => from(BrickTokens.dark, Brightness.dark);

  static ThemeData from(BrickTokens tokens, Brightness brightness) {
    final c = tokens.colors;
    final t = tokens.typography;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      secondary: c.primary,
      onSecondary: c.onPrimary,
      error: c.danger,
      onError: c.onDanger,
      surface: c.surface,
      onSurface: c.onSurface,
      surfaceContainer: c.surfaceRaised,
      onSurfaceVariant: c.muted,
      outline: c.outline,
      scrim: c.scrim,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.surface,
      textTheme: TextTheme(
        displaySmall: t.display,
        titleLarge: t.title,
        titleMedium: t.heading,
        bodyLarge: t.body,
        bodyMedium: t.body,
        labelLarge: t.label,
        bodySmall: t.caption,
      ).apply(bodyColor: c.onSurface, displayColor: c.onSurface),
      extensions: [tokens],
    );
  }
}
