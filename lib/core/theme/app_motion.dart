import 'package:flutter/material.dart';

/// The one source of motion values (DESIGN_SYSTEM.md §9). Widgets never
/// write their own `Duration` or `Curve`.
///
/// Reduced motion is `MediaQuery.disableAnimations`, which the app sets to
/// "OS setting or the in-app switch" (see `FindoApp`). Decorative motion is
/// skipped; a change the user must see happens at once ([resolve]). Spinners
/// are essential and keep moving.
abstract final class AppMotion {
  static const Duration press = Duration(milliseconds: 180);
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration base = Duration(milliseconds: 320);

  /// One item of a screen's arrival; [stagger] separates the items.
  static const Duration entrance = Duration(milliseconds: 400);
  static const Duration stagger = Duration(milliseconds: 50);

  /// The sliding selection pill of a segmented control.
  static const Duration segment = Duration(milliseconds: 450);

  static const Duration sheetIn = Duration(milliseconds: 300);
  static const Duration sheetOut = Duration(milliseconds: 200);

  /// Half a skeleton pulse (it runs there and back).
  static const Duration pulse = Duration(milliseconds: 1100);

  /// The web's default ease (`power3.out`).
  static const Curve ease = Curves.easeOutQuart;

  /// A light overshoot, for the segmented pill only.
  static const Curve spring = Cubic(0.34, 1.36, 0.64, 1);

  static const double pressDrop = 1;
  static const double rise = 12;
  static const double shake = 6;
  static const double swapScale = 0.96;

  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  static Duration resolve(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;
}
