import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_radius.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/tokens/stage_tone.dart';
import 'package:flutter/material.dart';

export 'package:findo_erp/core/design_system/tokens/stage_tone.dart';

class StageBadge extends StatelessWidget {
  const StageBadge({
    super.key,
    required this.label,
    this.tone = StageTone.neutral,
  });

  final String label;
  final StageTone tone;

  @override
  Widget build(BuildContext context) {
    final (foreground, background) = switch (tone) {
      StageTone.neutral => (context.colors.muted, AppColors.surface3),
      StageTone.ok => (AppColors.ok, AppColors.okSoft),
      StageTone.warn => (AppColors.warn, AppColors.warnSoft),
      StageTone.bad => (AppColors.bad, AppColors.badSoft),
      StageTone.violet => (AppColors.violet, AppColors.violetSoft),
      StageTone.ember => (context.colors.accentStrong, AppColors.emberSoft),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.pill,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs,
        ),
        child: Text(
          label,
          style: context.texts.bodySmall!.copyWith(
            color: foreground,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
