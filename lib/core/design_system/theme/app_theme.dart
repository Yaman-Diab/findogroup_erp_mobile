import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_radius.dart';
import 'package:findo_erp/core/design_system/tokens/app_shadows.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/tokens/app_text_styles.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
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
        onSecondary: AppColors.onAccent,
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
        filled: true,
        fillColor: AppColors.glass,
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
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: buttonShape,
          foregroundColor: AppColors.navyInk,
          backgroundColor: colors.heading,
          textStyle: texts.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: buttonShape,
          side: const BorderSide(color: AppColors.lineStrong),
          foregroundColor: colors.heading,
          textStyle: texts.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: buttonShape,
          foregroundColor: colors.heading,
          textStyle: texts.labelLarge,
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.sheet,
        surfaceTintColor: AppColors.transparent,
        barrierColor: AppColors.backdrop,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.line,
        thickness: AppSpacing.highlightWidth,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.chip,
        selectedColor: AppColors.emberSoft,
        disabledColor: AppColors.surface3,
        side: rim,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.pill),
        labelStyle: texts.labelMedium,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: colors.heading,
          borderRadius: AppRadius.base,
        ),
        textStyle: texts.bodySmall!.copyWith(color: AppColors.navyInk),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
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
