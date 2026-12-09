import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:flutter/material.dart';

class AppProgressRing extends StatelessWidget {
  const AppProgressRing({
    super.key,
    this.value,
    this.label,
    this.size = AppSpacing.touchTarget,
  });

  final double? value;
  final String? label;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CircularProgressIndicator(
        value: value?.clamp(0, 1).toDouble(),
        color: context.colors.accentStrong,
        backgroundColor: AppColors.surface3,
        semanticsLabel: label,
        strokeWidth: AppSpacing.xxs,
      ),
    );
  }
}
