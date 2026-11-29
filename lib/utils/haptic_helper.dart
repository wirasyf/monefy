import 'package:flutter/services.dart';

/// Centralized Haptic Feedback helper for the Neubrutalism UI experience.
class AppHaptics {
  static bool enabled = true;

  /// Light tactile feedback for standard button taps, quick increment chips, and list interactions.
  static void light() {
    if (!enabled) return;
    HapticFeedback.lightImpact();
  }

  /// Medium tactile feedback for keypad digits, calculator keys, and primary action buttons.
  static void medium() {
    if (!enabled) return;
    HapticFeedback.mediumImpact();
  }

  /// Heavy tactile feedback for destructive actions (e.g. Delete, Reset).
  static void heavy() {
    if (!enabled) return;
    HapticFeedback.heavyImpact();
  }

  /// Click feedback for selection controls (tabs, radio items, switches, filter chips).
  static void selection() {
    if (!enabled) return;
    HapticFeedback.selectionClick();
  }

  /// Error feedback (vibrate) for incorrect PIN, failed validations, or overbudget warnings.
  static void error() {
    if (!enabled) return;
    HapticFeedback.vibrate();
  }

  /// Success feedback for successful authentication, transaction save, or goal achievement.
  static void success() {
    if (!enabled) return;
    HapticFeedback.mediumImpact();
  }
}
