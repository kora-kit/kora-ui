import 'package:flutter/services.dart';
import 'package:kora_ui/src/tokens/kora_motion.dart';

abstract final class KoraHaptics {
  static Future<void> selection() => HapticFeedback.selectionClick();

  static Future<void> light() => HapticFeedback.lightImpact();

  static Future<void> medium() => HapticFeedback.mediumImpact();

  static Future<void> tap() => light();

  static Future<void> impact() => medium();

  static Future<void> heavy() => HapticFeedback.heavyImpact();

  static Future<void> success() async {
    await medium();
    await Future<void>.delayed(const KoraMotion().fast ~/ 2);
    await light();
  }

  static Future<void> warning() async {
    await heavy();
    await Future<void>.delayed(const KoraMotion().fast);
    await light();
  }
}
