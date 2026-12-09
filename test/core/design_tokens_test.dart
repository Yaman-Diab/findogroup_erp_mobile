import 'package:findo_erp/core/design_system/theme/app_theme.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('alpha tokens preserve their exact ARGB values', () {
    const expected = <(Color, int)>[
      (AppColors.surface2, 0x5CFFFFFF),
      (AppColors.surface3, 0x1459717C),
      (AppColors.hover, 0x9CFFFFFF),
      (AppColors.chip, 0xCFFFFFFF),
      (AppColors.glass, 0x40FFFFFF),
      (AppColors.rim, 0xB8FFFFFF),
      (AppColors.line, 0x208796A3),
      (AppColors.lineStrong, 0x478796A3),
      (AppColors.backdrop, 0x36243E4D),
      (AppColors.emberSoft, 0x1FED795F),
      (AppColors.harborSoft, 0x1AA84731),
      (AppColors.okSoft, 0x1708725C),
      (AppColors.warnSoft, 0x17855006),
      (AppColors.badSoft, 0x17A13D39),
      (AppColors.violetSoft, 0x176445A0),
    ];
    for (final (color, argb) in expected) {
      expect(color.toARGB32(), argb);
    }
  });

  test('the light theme applies the bundled font and fallback', () {
    final theme = AppTheme.light();
    expect(theme.brightness, Brightness.light);
    expect(theme.textTheme.bodyMedium?.fontFamily, AppTextStyles.fontFamily);
    expect(
      theme.textTheme.bodyMedium?.fontFamilyFallback,
      AppTextStyles.fontFamilyFallback,
    );
    expect(theme.textTheme.titleLarge?.fontFamily, AppTextStyles.fontFamily);
  });
}
