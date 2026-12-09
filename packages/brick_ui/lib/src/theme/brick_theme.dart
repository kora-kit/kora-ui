import 'package:brick_ui/src/tokens/brick_colors.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

abstract final class BrickTheme {
  static ThemeData light({BrickAccent? accent}) => from(
    accent == null
        ? BrickTokens.light
        : BrickTokens.forAccent(accent, Brightness.light),
    Brightness.light,
  );

  static ThemeData dark({BrickAccent? accent}) => from(
    accent == null
        ? BrickTokens.dark
        : BrickTokens.forAccent(accent, Brightness.dark),
    Brightness.dark,
  );

  static ThemeData from(BrickTokens tokens, Brightness brightness) {
    final c = tokens.colors;
    final t = tokens.typography;
    final r = tokens.radius;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      primaryContainer: c.primaryContainer,
      onPrimaryContainer: c.onPrimaryContainer,
      secondary: c.primary,
      onSecondary: c.onPrimary,
      secondaryContainer: c.primaryContainer,
      onSecondaryContainer: c.onPrimaryContainer,
      error: c.danger,
      onError: c.onDanger,
      errorContainer: c.dangerContainer,
      surface: c.surface,
      onSurface: c.onSurface,
      surfaceContainerLowest: c.surfaceRaised,
      surfaceContainerLow: c.surfaceRaised,
      surfaceContainer: c.surfaceContainer,
      surfaceContainerHigh: c.surfaceContainerHigh,
      surfaceContainerHighest: c.surfaceContainerHigh,
      onSurfaceVariant: c.muted,
      outline: c.outline,
      outlineVariant: c.outline,
      scrim: c.scrim,
    );
    final text = TextTheme(
      displayLarge: t.hero,
      displayMedium: t.display,
      displaySmall: t.title1,
      headlineLarge: t.title1,
      headlineMedium: t.title,
      headlineSmall: t.title3,
      titleSmall: t.subheadline,
      titleLarge: t.title,
      titleMedium: t.heading,
      bodyLarge: t.body,
      bodyMedium: t.callout,
      labelLarge: t.label,
      labelMedium: t.footnote,
      labelSmall: t.caption2,
      bodySmall: t.footnote,
    ).apply(bodyColor: c.onSurface, displayColor: c.onSurface);
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.surface,
      textTheme: text,
      splashFactory: NoSplash.splashFactory,
      highlightColor: c.fill,
      hoverColor: c.fill,
      focusColor: c.primaryTint,
      platform: TargetPlatform.iOS,
      typography: Typography.material2021(platform: TargetPlatform.iOS),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
          TargetPlatform.fuchsia: CupertinoPageTransitionsBuilder(),
        },
      ),
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: brightness,
        primaryColor: c.primary,
        scaffoldBackgroundColor: c.surface,
        barBackgroundColor: c.bar,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.surface,
        foregroundColor: c.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: t.heading.copyWith(color: c.onSurface),
      ),
      iconTheme: IconThemeData(color: c.onSurface),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.primary,
        linearTrackColor: c.surfaceContainerHigh,
        circularTrackColor: c.surfaceContainerHigh,
        strokeCap: StrokeCap.round,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? c.onPrimary : c.muted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? c.primary
              : c.surfaceContainerHigh,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: c.primary,
        inactiveTrackColor: c.surfaceContainerHigh,
        thumbColor: c.surfaceRaised,
        trackHeight: 4,
        overlayShape: SliderComponentShape.noOverlay,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.primary,
        selectionColor: c.primaryTint,
        selectionHandleColor: c.primary,
      ),
      dividerTheme: DividerThemeData(
        color: c.separator,
        thickness: tokens.spacing.hairline,
        space: tokens.spacing.md,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: c.muted,
        shape: RoundedSuperellipseBorder(borderRadius: r.control),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surfaceRaised,
        modalBackgroundColor: c.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        shape: RoundedSuperellipseBorder(borderRadius: r.sheet),
        showDragHandle: false,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.chrome,
        elevation: 0,
        contentTextStyle: t.label.copyWith(color: c.onSurface),
        shape: RoundedSuperellipseBorder(borderRadius: r.pill),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(color: c.onSurface, borderRadius: r.small),
        textStyle: t.caption.copyWith(color: c.surface),
      ),
      extensions: [tokens],
    );
  }
}
