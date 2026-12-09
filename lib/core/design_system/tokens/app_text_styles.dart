import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:flutter/material.dart';

abstract final class AppTextStyles {
  static const fontFamily = 'IBMPlexSansArabic';
  static const fontFamilyFallback = ['Segoe UI', 'Tahoma', 'system-ui'];

  static const body = TextStyle(fontSize: 14, fontWeight: FontWeight.w400);
  static const button = TextStyle(fontSize: 14.56, fontWeight: FontWeight.w500);
  static const h1 = TextStyle(fontSize: 24, fontWeight: FontWeight.w700);
  static const h2 = TextStyle(fontSize: 18.24, fontWeight: FontWeight.w700);
  static const caption = TextStyle(fontSize: 12, fontWeight: FontWeight.w400);

  static const bodyStrong = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );
  static const small = TextStyle(fontSize: 13, fontWeight: FontWeight.w400);
  static const h3 = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);

  static TextTheme theme(AppColors colors) {
    return TextTheme(
      headlineSmall: h1.copyWith(color: colors.heading),
      titleLarge: h2.copyWith(color: colors.heading),
      headlineMedium: h3.copyWith(color: colors.heading),
      labelMedium: bodyStrong.copyWith(color: colors.ink),
      labelSmall: small.copyWith(color: colors.muted),
      titleMedium: body.copyWith(
        color: colors.heading,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: body.copyWith(color: colors.ink),
      bodyMedium: body.copyWith(color: colors.ink),
      bodySmall: caption.copyWith(color: colors.muted),
      labelLarge: button.copyWith(color: colors.ink),
    ).apply(fontFamily: fontFamily, fontFamilyFallback: fontFamilyFallback);
  }
}
