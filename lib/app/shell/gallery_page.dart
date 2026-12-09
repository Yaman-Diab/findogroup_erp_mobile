import 'package:easy_localization/easy_localization.dart' hide NumberFormat;
import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/app_button.dart';
import 'package:findo_erp/core/design_system/widgets/app_list_tile.dart';
import 'package:findo_erp/core/design_system/widgets/app_page_header.dart';
import 'package:findo_erp/core/design_system/widgets/app_text_field.dart';
import 'package:findo_erp/core/design_system/widgets/empty_state.dart';
import 'package:findo_erp/core/design_system/widgets/error_state.dart';
import 'package:findo_erp/core/design_system/widgets/glass_card.dart';
import 'package:findo_erp/core/design_system/widgets/section_header.dart';
import 'package:findo_erp/core/design_system/widgets/skeleton_box.dart';
import 'package:findo_erp/core/design_system/widgets/stage_badge.dart';
import 'package:findo_erp/core/design_system/widgets/stat_tile.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = context.tr('common.primary');
    final accent = context.tr('common.accent');
    final ghost = context.tr('common.ghost');
    final disabled = context.tr('common.disabled');
    final loading = context.tr('common.loading_button');
    final count = NumberFormat.decimalPattern(context.locale.languageCode)
        .format(3);

    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      children: [
        SectionHeader(title: context.tr('common.buttons')),
        const SizedBox(height: AppSpacing.xs),
        for (final (tone, label) in [
          (AppButtonTone.primary, primary),
          (AppButtonTone.accent, accent),
          (AppButtonTone.ghost, ghost),
        ]) ...[
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              AppButton(label: label, tone: tone, onPressed: () {}),
              AppButton(label: disabled, tone: tone, onPressed: null),
              AppButton(
                label: loading,
                tone: tone,
                onPressed: () {},
                isLoading: true,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        const SizedBox(height: AppSpacing.md),
        SectionHeader(title: context.tr('common.fields')),
        const SizedBox(height: AppSpacing.xs),
        AppTextField(
          label: context.tr('common.search'),
          hint: context.tr('common.search_hint'),
          leadingIcon: AppIcons.search,
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: context.tr('common.email'),
          leadingIcon: AppIcons.mail,
          enabled: false,
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: context.tr('common.email'),
          errorText: context.tr('common.required_field'),
        ),
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(title: context.tr('common.stages')),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            StageBadge(label: context.tr('common.neutral')),
            StageBadge(label: context.tr('common.ok'), tone: StageTone.ok),
            StageBadge(label: context.tr('common.warn'), tone: StageTone.warn),
            StageBadge(label: context.tr('common.bad'), tone: StageTone.bad),
            StageBadge(
              label: context.tr('common.violet'),
              tone: StageTone.violet,
            ),
            StageBadge(
              label: context.tr('common.ember'),
              tone: StageTone.ember,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(
          title: context.tr('common.summary'),
          action: TextButton(
            onPressed: () {},
            child: Text(context.tr('common.view')),
          ),
        ),
        StatTile(
          label: context.plural('common.item_count', 3, args: [count]),
          value: count,
          icon: AppIcons.check,
        ),
        const SizedBox(height: AppSpacing.md),
        AppListTile(
          title: context.tr('common.details'),
          subtitle: context.tr('common.details_hint'),
          leadingIcon: AppIcons.search,
          trailingIcon: AppIcons.next,
          onTap: () {},
        ),
        const SizedBox(height: AppSpacing.xl),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(title: context.tr('common.gallery_card')),
              AppPageHeader(
                title: context.tr('common.summary'),
                onMenuPressed: Scaffold.of(context).openDrawer,
                actions: [
                  IconButton(
                    onPressed: () {},
                    tooltip: context.tr('common.view'),
                    icon: const Icon(AppIcons.next),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(title: context.tr('common.states')),
        const SizedBox(height: AppSpacing.xs),
        EmptyState(
          title: context.tr('common.empty'),
          message: context.tr('common.empty_message'),
        ),
        ErrorState(
          title: context.tr('common.error'),
          message: context.tr('common.error_message'),
          onAction: () {},
        ),
        const SkeletonBox(height: AppSpacing.touchTarget),
      ],
    );
  }
}
