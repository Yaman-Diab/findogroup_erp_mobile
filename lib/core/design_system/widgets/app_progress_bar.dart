import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_radius.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:flutter/material.dart';

class AppProgressBar extends StatelessWidget {
  const AppProgressBar({super.key, this.value, this.label});

  final double? value;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return LinearProgressIndicator(
      value: value?.clamp(0, 1).toDouble(),
      color: context.colors.accentStrong,
      backgroundColor: AppColors.surface3,
      minHeight: AppSpacing.xs,
      borderRadius: AppRadius.pill.resolve(Directionality.of(context)),
      semanticsLabel: label,
    );
  }
}
