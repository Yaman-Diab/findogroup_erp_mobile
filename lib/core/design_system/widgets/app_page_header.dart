import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/core/design_system/tokens/app_radius.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:flutter/material.dart';

class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    required this.title,
    required this.onMenuPressed,
    this.actions = const [],
  });

  final String title;
  final VoidCallback onMenuPressed;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: context.tr('common.open_menu'),
            style: IconButton.styleFrom(
              minimumSize: const Size.square(AppSpacing.touchTarget),
              backgroundColor: AppColors.glass,
              foregroundColor: context.colors.heading,
              shape: const RoundedRectangleBorder(borderRadius: AppRadius.pill),
            ),
            onPressed: onMenuPressed,
            icon: const Icon(AppIcons.menu),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            flex: 3,
            child: Semantics(
              header: true,
              child: Text(title, style: context.texts.headlineSmall),
            ),
          ),
          if (actions.isNotEmpty)
            Flexible(
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: AppSpacing.xs,
                children: actions,
              ),
            ),
        ],
      ),
    );
  }
}
