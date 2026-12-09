import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/core/design_system/tokens/app_radius.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:flutter/material.dart';

class WarningBanner extends StatelessWidget {
  const WarningBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.warnSoft,
          borderRadius: AppRadius.base,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.md),
          child: Row(
            spacing: AppSpacing.xs,
            children: [
              const Icon(AppIcons.warning, color: AppColors.warn),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(color: AppColors.warn),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
