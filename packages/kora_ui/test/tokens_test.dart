import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

double _luminance(Color color) => color.computeLuminance();

double _contrast(Color a, Color b) {
  final high = math.max(_luminance(a), _luminance(b));
  final low = math.min(_luminance(a), _luminance(b));
  return (high + 0.05) / (low + 0.05);
}

void main() {
  for (final (name, colors) in [
    ('light', KoraColors.light),
    ('dark', KoraColors.dark),
  ]) {
    test('$name text colours are readable on their backgrounds', () {
      final pairs = [
        (colors.onSurface, colors.surface),
        (colors.onSurface, colors.surfaceRaised),
        (colors.muted, colors.surface),
        (colors.muted, colors.surfaceRaised),
        (colors.onPrimary, colors.primary),
        (colors.onDanger, colors.danger),
        (colors.primary, colors.surface),
        (colors.danger, colors.surfaceRaised),
      ];
      for (final (foreground, background) in pairs) {
        expect(_contrast(foreground, background), greaterThanOrEqualTo(4.5));
      }
    });
  }

  testWidgets('context.kora follows the active theme', (tester) async {
    late KoraTokens seen;
    Widget app(ThemeData theme) => MaterialApp(
      theme: theme,
      home: Builder(
        builder: (context) {
          seen = context.kora;
          return const SizedBox();
        },
      ),
    );
    await tester.pumpWidget(app(KoraTheme.light()));
    final light = seen.colors.surface;
    await tester.pumpWidget(app(KoraTheme.dark()));
    await tester.pumpAndSettle();
    expect(seen.colors.surface, isNot(light));
  });
}
