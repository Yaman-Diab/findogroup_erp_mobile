import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_radius.dart';
import 'package:findo_erp/core/design_system/tokens/app_shadows.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/tokens/app_text_styles.dart';
import 'package:flutter/material.dart';

abstract final class AppTheme {
  static ThemeData light() {
    const colors = AppColors();
    final texts = AppTextStyles.theme(colors);
    const rim = BorderSide(color: AppColors.rim, width: AppSpacing.borderWidth);
    const outline = OutlineInputBorder(
      borderRadius: AppRadius.input,
      borderSide: rim,
    );
    const buttonShape = RoundedRectangleBorder(
      borderRadius: AppRadius.button,
      side: rim,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.light(
        primary: colors.heading,
        onPrimary: AppColors.navyInk,
        secondary: colors.accent,
        onSecondary: AppColors.ptBlack,
        surface: AppColors.surface,
        onSurface: colors.ink,
        onSurfaceVariant: colors.muted,
        outline: AppColors.lineStrong,
        error: AppColors.bad,
        onError: AppColors.surface,
        shadow: AppShadows.pop.color,
        scrim: AppColors.backdrop,
        surfaceTint: AppColors.transparent,
      ),
      extensions: const [colors],
      fontFamily: AppTextStyles.fontFamily,
      fontFamilyFallback: AppTextStyles.fontFamilyFallback,
      textTheme: texts,
      scaffoldBackgroundColor: colors.canvasColor,
      inputDecorationTheme: InputDecorationThemeData(
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        hintStyle: texts.bodyMedium!.copyWith(color: colors.muted),
        border: outline,
        enabledBorder: outline,
        disabledBorder: outline,
        focusedBorder: outline.copyWith(
          borderSide: BorderSide(color: colors.accentStrong),
        ),
        errorBorder: outline.copyWith(
          borderSide: const BorderSide(color: AppColors.bad),
        ),
        focusedErrorBorder: outline.copyWith(
          borderSide: const BorderSide(color: AppColors.bad, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          textStyle: texts.labelLarge,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          minimumSize: const Size(
            AppSpacing.touchTarget,
            AppSpacing.touchTarget,
          ),
          shape: buttonShape,
          side: rim,
          backgroundColor: colors.heading,
          foregroundColor: AppColors.navyInk,
          disabledBackgroundColor: AppColors.surface3,
          disabledForegroundColor: colors.muted,
        ),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.glass,
        elevation: 0,
        margin: EdgeInsetsDirectional.zero,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.card, side: rim),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        modalBarrierColor: AppColors.backdrop,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.sheet),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.heading,
        contentTextStyle: texts.bodyMedium!.copyWith(color: AppColors.navyInk),
        actionTextColor: colors.accent,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.base),
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: AppColors.transparent,
        scrimColor: AppColors.backdrop,
        elevation: 0,
        shape: RoundedRectangleBorder(),
      ),
    );
  }
}
