import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:findogroup_erp_mobile/core/theme/app_colors.dart';
import 'package:findogroup_erp_mobile/core/theme/app_theme.dart';

void main() {
  group('AppColors (values from DESIGN_SYSTEM.md)', () {
    test('light brand tokens are exact', () {
      expect(AppColors.light.accent, const Color(0xFFED795F));
      expect(AppColors.light.accentStrong, const Color(0xFFA84731));
      expect(AppColors.light.background, const Color(0xFFE6E5E4));
      expect(AppColors.light.textPrimary, const Color(0xFF25343B));
    });

    test('dark brand tokens are exact', () {
      expect(AppColors.dark.accent, const Color(0xFFF08A70));
      expect(AppColors.dark.accentStrong, const Color(0xFFFFB19B));
      expect(AppColors.dark.background, const Color(0xFF152832));
      expect(AppColors.dark.textPrimary, const Color(0xFFEEF4F6));
    });

    test('"info" is terracotta, not blue', () {
      for (final c in [AppColors.light, AppColors.dark]) {
        expect(c.info, c.accentStrong);
        expect(c.toneColor(StatusTone.info), c.accentStrong);
        expect(c.toneColor(StatusTone.ember), c.accentStrong);
      }
    });

    test('every tone maps to a foreground and a soft tint', () {
      for (final tone in StatusTone.values) {
        expect(AppColors.light.toneColor(tone), isA<Color>());
        expect(AppColors.dark.toneSoftColor(tone), isA<Color>());
      }
    });
  });

  group('AppTheme', () {
    for (final isArabic in [true, false]) {
      test('builds light and dark (arabic: $isArabic)', () {
        final light = AppTheme.light(isArabic: isArabic);
        final dark = AppTheme.dark(isArabic: isArabic);
        expect(light.brightness, Brightness.light);
        expect(dark.brightness, Brightness.dark);
        expect(light.extension<AppColors>(), AppColors.light);
        expect(dark.extension<AppColors>(), AppColors.dark);
      });
    }

    test('negative letter-spacing only for English', () {
      final ar = AppTheme.light(isArabic: true).textTheme.displayLarge!;
      final en = AppTheme.light(isArabic: false).textTheme.displayLarge!;
      expect(ar.letterSpacing, 0);
      expect(en.letterSpacing, lessThan(0));
    });
  });
}
