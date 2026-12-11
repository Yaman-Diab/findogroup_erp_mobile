import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:flutter/material.dart';

extension ThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  TextTheme get texts => Theme.of(this).textTheme;
  AppSpacing get spacing => const AppSpacing();

  /// Space a scroll view keeps after its last item so it clears what floats
  /// over the page's bottom edge (the shell's bottom bar, the system inset).
  double get bottomInset => MediaQuery.paddingOf(this).bottom;
}
