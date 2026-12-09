import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/l10n/app_localization.dart';
import 'package:flutter/material.dart';

class SidebarFooter extends StatelessWidget {
  const SidebarFooter({super.key, required this.version});

  final String version;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale == AppLocalization.arabic;
    final nextLocale = isArabic
        ? AppLocalization.english
        : AppLocalization.arabic;
    final label = context.tr(
      isArabic ? 'common.language_en' : 'common.language_ar',
    );

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: AppSpacing.xs, color: AppColors.line),
          TextButton.icon(
            onPressed: () async => context.setLocale(nextLocale),
            icon: const Icon(AppIcons.language),
            label: Text(
              label,
              semanticsLabel: '${context.tr('common.language')} $label',
            ),
          ),
          Text(
            context.tr('common.version', args: [version]),
            style: context.texts.bodySmall,
          ),
        ],
      ),
    );
  }
}
