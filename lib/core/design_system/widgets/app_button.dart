import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:flutter/material.dart';

enum AppButtonTone { primary, accent, ghost, danger }

enum AppButtonSize { small, regular, large }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.tone = AppButtonTone.primary,
    this.size = AppButtonSize.regular,
    this.leadingIcon,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonTone tone;
  final AppButtonSize size;
  final IconData? leadingIcon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (tone) {
      AppButtonTone.primary => (context.colors.heading, AppColors.navyInk),
      AppButtonTone.accent => (context.colors.accent, AppColors.ptBlack),
      AppButtonTone.ghost => (AppColors.glass, context.colors.heading),
      AppButtonTone.danger => (AppColors.bad, AppColors.onAccent),
    };
    final (horizontal, vertical) = switch (size) {
      AppButtonSize.small => (AppSpacing.md, AppSpacing.xs),
      AppButtonSize.regular => (AppSpacing.lg, AppSpacing.sm),
      AppButtonSize.large => (AppSpacing.xl, AppSpacing.md),
    };

    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: horizontal,
          vertical: vertical,
        ),
        backgroundColor: background,
        foregroundColor: foreground,
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xxs,
        children: [
          if (isLoading)
            SizedBox.square(
              dimension: AppSpacing.lg,
              child: CircularProgressIndicator(
                strokeWidth: AppSpacing.progressStroke,
                color: context.colors.muted,
                semanticsLabel: context.tr('common.loading'),
              ),
            )
          else if (leadingIcon != null)
            Icon(leadingIcon, size: AppSpacing.xl),
          Text(label, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
