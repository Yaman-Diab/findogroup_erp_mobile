import 'package:flutter/services.dart';

/// The only place the app vibrates: light when the user's action went
/// through, firmer when it did not. Never the only sign of either.
abstract final class AppHaptics {
  static void success() => HapticFeedback.lightImpact();

  static void error() => HapticFeedback.mediumImpact();
}
