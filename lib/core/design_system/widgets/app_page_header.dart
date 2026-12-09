import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/app_icon_button.dart';
import 'package:flutter/material.dart';

class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.onMenuPressed,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final VoidCallback? onMenuPressed;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final start =
        leading ??
        (onMenuPressed == null
            ? null
            : AppIconButton(
                icon: AppIcons.menu,
                tooltip: context.tr('common.open_menu'),
                onPressed: onMenuPressed,
              ));
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Row(
        children: [
          if (start != null) ...[start, const SizedBox(width: AppSpacing.sm)],
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(title, style: context.texts.headlineSmall),
                ),
                if (subtitle != null)
                  Text(subtitle!, style: context.texts.bodySmall),
              ],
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
