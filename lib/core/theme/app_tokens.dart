import 'package:flutter/widgets.dart';

/// Spacing on a 4 px grid plus the few identity-carrying literals kept from
/// the web (DESIGN_SYSTEM.md §6.1, §6.7).
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;

  /// Page padding on a phone (web: 12).
  static const double page = 12;

  /// KPI / card grid gap on a phone (web: 7).
  static const double cardGap = 7;

  /// Panel padding on a phone (web: 13).
  static const double panel = 13;

  /// Dialog body padding (web: 23).
  static const double dialog = 23;

  /// Minimum touch target (visuals may be smaller; pad the hit area).
  static const double minTouchTarget = 48;
}

/// Corner radii (DESIGN_SYSTEM.md §6.2). Phone variants are used.
abstract final class AppRadii {
  static const double sm = 10;
  static const double md = 17; // fields, default
  static const double lg = 22;
  static const double xl = 28;
  static const double xxl = 32;

  static const double checkbox = 6;
  static const double textarea = 19;
  static const double menu = 20;
  static const double menuItem = 14;
  static const double tooltip = 11;
  static const double dialog = 32;
  static const double sheet = 24;
  static const double panel = 23;
  static const double card = 20;
  static const double kpi = 25;

  /// Large enough to render as a pill for any control height.
  static const double pill = 999;

  static const BorderRadius field = BorderRadius.all(Radius.circular(md));
  static const BorderRadius pillShape =
      BorderRadius.all(Radius.circular(pill));
}

/// Motion constants (DESIGN_SYSTEM.md §9). Non-essential animation must be
/// skipped when `MediaQuery.disableAnimationsOf(context)` is true.
abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration chart = Duration(milliseconds: 700);
}
