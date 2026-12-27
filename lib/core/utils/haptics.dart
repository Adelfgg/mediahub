import 'package:flutter/services.dart';

/// Thin wrapper over [HapticFeedback] so all haptics can be toggled in one place.
abstract final class Haptics {
  static bool enabled = true;

  static Future<void> selection() async {
    if (enabled) await HapticFeedback.selectionClick();
  }

  static Future<void> light() async {
    if (enabled) await HapticFeedback.lightImpact();
  }

  static Future<void> medium() async {
    if (enabled) await HapticFeedback.mediumImpact();
  }

  static Future<void> heavy() async {
    if (enabled) await HapticFeedback.heavyImpact();
  }

  static Future<void> success() async {
    if (!enabled) return;
    await HapticFeedback.mediumImpact();
    await Future<void>.delayed(const Duration(milliseconds: 80));
    await HapticFeedback.lightImpact();
  }
}
