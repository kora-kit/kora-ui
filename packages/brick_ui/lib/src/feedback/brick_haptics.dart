import 'package:brick_ui/src/tokens/brick_motion.dart';
import 'package:flutter/services.dart';

abstract final class BrickHaptics {
  static Future<void> selection() => HapticFeedback.selectionClick();

  static Future<void> light() => HapticFeedback.lightImpact();

  static Future<void> medium() => HapticFeedback.mediumImpact();

  static Future<void> tap() => light();

  static Future<void> impact() => medium();

  static Future<void> heavy() => HapticFeedback.heavyImpact();

  static Future<void> success() async {
    await medium();
    await Future<void>.delayed(const BrickMotion().fast ~/ 2);
    await light();
  }

  static Future<void> warning() async {
    await heavy();
    await Future<void>.delayed(const BrickMotion().fast);
    await light();
  }
}
