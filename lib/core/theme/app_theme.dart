import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_page_transitions.dart';
import 'app_text_styles.dart';
import 'app_tokens.dart';

/// Builds the two Material 3 themes from the design tokens. Stock widgets are
/// themed here once so they never introduce foreign (Material blue/purple)
/// colours. All colours come from [AppColors].
abstract final class AppTheme {
  static ThemeData light({required bool isArabic}) =>
      _build(AppColors.light, Brightness.light, isArabic);

  static ThemeData dark({required bool isArabic}) =>
      _build(AppColors.dark, Brightness.dark, isArabic);

  static ThemeData _build(AppColors c, Brightness brightness, bool isArabic) {
    final text = AppTextStyles.build(c, isArabic: isArabic);

    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.accentStrong,
      onPrimary: c.onAccent,
      secondary: c.inverseSurface,
      onSecondary: c.onInverseSurface,
      error: c.danger,
      onError: c.onAccent,
      surface: c.surface,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textMuted,
      outline: c.dividerStrong,
      outlineVariant: c.divider,
      scrim: c.scrim,
    );

    final textTheme = TextTheme(
      displayLarge: text.display,
      headlineMedium: text.headline,
      titleLarge: text.title,
      titleMedium: text.sectionTitle,
      titleSmall: text.subtitle,
      bodyLarge: text.body,
      bodyMedium: text.body,
      bodySmall: text.bodySmall,
      labelLarge: text.label,
      labelMedium: text.caption,
      labelSmall: text.micro,
    );

    final fieldBorder = OutlineInputBorder(
      borderRadius: AppRadii.pillShape,
      borderSide: BorderSide(color: c.glassBorder, width: 1.5),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: AppTextStyles.fontFamily,
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      dividerColor: c.divider,
      textTheme: textTheme,
      extensions: [c, text],
      splashFactory: InkRipple.splashFactory,
      pageTransitionsTheme: appPageTransitions,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: c.textHeading,
        titleTextStyle: text.sectionTitle.copyWith(color: c.textHeading),
      ),
      cardTheme: CardThemeData(
        color: c.glass,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
          side: BorderSide(color: c.glassBorder),
        ),
      ),
      dividerTheme: DividerThemeData(color: c.divider, space: 1, thickness: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surfaceSoft,
        hintStyle: text.body.copyWith(color: c.textMuted.withValues(alpha: .8)),
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: c.focusRing, width: 2),
        ),
        errorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: c.danger, width: 1.5),
        ),
        focusedErrorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: c.danger, width: 2),
        ),
        errorStyle: text.bodySmall.copyWith(color: c.danger),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.accentStrong,
          foregroundColor: c.onAccent,
          disabledBackgroundColor: c.accentStrong.withValues(alpha: .42),
          disabledForegroundColor: c.onAccent.withValues(alpha: .42),
          minimumSize: const Size(0, AppSpacing.minTouchTarget),
          shape: const StadiumBorder(),
          textStyle: text.bodyStrong,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.textPrimary,
          minimumSize: const Size(0, AppSpacing.minTouchTarget),
          side: BorderSide(color: c.glassBorder, width: 1.5),
          shape: const StadiumBorder(),
          textStyle: text.bodyStrong,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.link,
          minimumSize: const Size(0, AppSpacing.minTouchTarget),
          shape: const StadiumBorder(),
          textStyle: text.bodyStrong,
        ),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? c.accentStrong
              : c.dividerStrong,
        ),
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? c.onAccent
              : c.surface,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.inverseSurface,
        contentTextStyle: text.body.copyWith(color: c.onInverseSurface),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

/// `context.colors` / `context.text` — the only way widgets read tokens.
extension AppThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  AppTextStyles get text => Theme.of(this).extension<AppTextStyles>()!;
}
