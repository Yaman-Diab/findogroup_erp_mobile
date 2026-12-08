import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Typography roles (DESIGN_SYSTEM.md §5.7).
///
/// The web uses IBM Plex Sans Arabic for both scripts. The font files are not
/// bundled yet (pending the font-download decision); until then the platform
/// font is used. Sizes are the declared type scale rounded to whole logical
/// pixels. Negative letter-spacing is applied only to English — never to
/// Arabic, where it breaks letter joining.
@immutable
class AppTextStyles extends ThemeExtension<AppTextStyles> {
  const AppTextStyles({
    required this.display,
    required this.headline,
    required this.title,
    required this.sectionTitle,
    required this.subtitle,
    required this.body,
    required this.bodyStrong,
    required this.label,
    required this.bodySmall,
    required this.caption,
    required this.micro,
    required this.badge,
  });

  /// Font family name declared in `pubspec.yaml` once the fonts are bundled.
  static const String fontFamily = 'IBMPlexSansArabic';

  final TextStyle display;
  final TextStyle headline;
  final TextStyle title;
  final TextStyle sectionTitle;
  final TextStyle subtitle;
  final TextStyle body;
  final TextStyle bodyStrong;
  final TextStyle label;
  final TextStyle bodySmall;
  final TextStyle caption;
  final TextStyle micro;
  final TextStyle badge;

  factory AppTextStyles.build(AppColors c, {required bool isArabic}) {
    TextStyle s(
      double size,
      FontWeight weight,
      double height, {
      Color? color,
      double enTracking = 0,
      double? tracking,
      bool tabular = false,
    }) =>
        TextStyle(
          fontFamily: fontFamily,
          fontSize: size,
          fontWeight: weight,
          height: height,
          color: color ?? c.textPrimary,
          letterSpacing: tracking ?? (isArabic ? 0 : enTracking),
          fontFeatures:
              tabular ? const [FontFeature.tabularFigures()] : null,
        );

    return AppTextStyles(
      display: s(40, FontWeight.w700, 1.15,
          color: c.textHeading, enTracking: -0.6),
      headline: s(28, FontWeight.w700, 1.3,
          color: c.textHeading, enTracking: -0.7),
      title: s(23, FontWeight.w700, 1.25,
          color: c.textHeading, enTracking: -0.4),
      sectionTitle: s(19, FontWeight.w600, 1.5),
      subtitle: s(16, FontWeight.w700, 1.55),
      body: s(14, FontWeight.w400, 1.55),
      bodyStrong: s(14, FontWeight.w600, 1.55),
      label: s(13, FontWeight.w600, 1.43),
      bodySmall: s(13, FontWeight.w400, 1.43, color: c.textMuted),
      caption: s(12, FontWeight.w400, 1.33, color: c.textMuted),
      micro: s(11, FontWeight.w500, 1.4, color: c.textMuted, tracking: 0.55),
      badge: s(9, FontWeight.w700, 14 / 9),
    );
  }

  /// Same style with tabular (fixed-width) figures — for money, counts, dates.
  static TextStyle tabular(TextStyle style) => style.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  @override
  AppTextStyles copyWith() => this;

  @override
  AppTextStyles lerp(ThemeExtension<AppTextStyles>? other, double t) {
    if (other is! AppTextStyles) return this;
    return t < 0.5 ? this : other;
  }
}
