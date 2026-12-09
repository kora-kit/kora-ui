import 'package:flutter/services.dart';

abstract final class BrickHaptics {
  static Future<void> selection() => HapticFeedback.selectionClick();

  static Future<void> tap() => HapticFeedback.lightImpact();

  static Future<void> impact() => HapticFeedback.mediumImpact();

  static Future<void> heavy() => HapticFeedback.heavyImpact();

  static Future<void> success() async {
    await HapticFeedback.mediumImpact();
    await Future<void>.delayed(const Duration(milliseconds: 90));
    await HapticFeedback.lightImpact();
  }
}
