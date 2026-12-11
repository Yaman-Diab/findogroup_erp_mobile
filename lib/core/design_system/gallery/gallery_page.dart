import 'package:easy_localization/easy_localization.dart' hide NumberFormat;
import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/app_avatar.dart';
import 'package:findo_erp/core/design_system/widgets/app_bottom_sheet.dart';
import 'package:findo_erp/core/design_system/widgets/app_button.dart';
import 'package:findo_erp/core/design_system/widgets/app_icon_button.dart';
import 'package:findo_erp/core/design_system/widgets/app_list_tile.dart';
import 'package:findo_erp/core/design_system/widgets/app_page_header.dart';
import 'package:findo_erp/core/design_system/widgets/app_progress_bar.dart';
import 'package:findo_erp/core/design_system/widgets/app_progress_ring.dart';
import 'package:findo_erp/core/design_system/widgets/app_search_field.dart';
import 'package:findo_erp/core/design_system/widgets/app_segmented_control.dart';
import 'package:findo_erp/core/design_system/widgets/app_text_area.dart';
import 'package:findo_erp/core/design_system/widgets/app_text_field.dart';
import 'package:findo_erp/core/design_system/widgets/app_toast.dart';
import 'package:findo_erp/core/design_system/widgets/confirm_dialog.dart';
import 'package:findo_erp/core/design_system/widgets/confirm_sheet.dart';
import 'package:findo_erp/core/design_system/widgets/empty_state.dart';
import 'package:findo_erp/core/design_system/widgets/error_state.dart';
import 'package:findo_erp/core/design_system/widgets/filter_chips_row.dart';
import 'package:findo_erp/core/design_system/widgets/glass_card.dart';
import 'package:findo_erp/core/design_system/widgets/hero_card.dart';
import 'package:findo_erp/core/design_system/widgets/metric_tiles_row.dart';
import 'package:findo_erp/core/design_system/widgets/quick_tiles_grid.dart';
import 'package:findo_erp/core/design_system/widgets/section_header.dart';
import 'package:findo_erp/core/design_system/widgets/skeleton_box.dart';
import 'package:findo_erp/core/design_system/widgets/skeleton_list.dart';
import 'package:findo_erp/core/design_system/widgets/stage_badge.dart';
import 'package:findo_erp/core/design_system/widgets/stat_tile.dart';
import 'package:findo_erp/core/design_system/widgets/week_bars_card.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key, this.recordComponents});

  final Widget? recordComponents;

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  final Set<String> _filters = {'all'};
  String _view = 'list';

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
          (AppButtonTone.danger, context.tr('common.delete')),
        ]) ...[
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              AppButton(
                label: label,
                tone: tone,
                onPressed: () {},
                leadingIcon: AppIcons.check,
                size: AppButtonSize.small,
              ),
              AppButton(label: disabled, tone: tone, onPressed: null),
              AppButton(
                label: loading,
                tone: tone,
                onPressed: () {},
                isLoading: true,
                size: AppButtonSize.large,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        const SizedBox(height: AppSpacing.md),
        SectionHeader(title: context.tr('common.fields')),
        const SizedBox(height: AppSpacing.xs),
        AppSearchField(onChanged: (_) {}),
        const SizedBox(height: AppSpacing.md),
        AppTextArea(
          label: context.tr('common.gallery_notes'),
          helperText: context.tr('common.gallery_notes_hint'),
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
                subtitle: context.tr('common.details_hint'),
                leading: AppIconButton(
                  icon: AppIcons.back,
                  tooltip: context.tr('common.back'),
                  onPressed: () {},
                ),
                actions: [
                  AppIconButton(
                    onPressed: () {},
                    tooltip: context.tr('common.view'),
                    icon: AppIcons.next,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(title: context.tr('common.gallery_filters')),
        FilterChipsRow<String>(
          options: {
            'all': context.tr('common.gallery_all'),
            'ready': context.tr('common.gallery_done'),
            'pending': context.tr('common.neutral'),
          },
          selected: _filters,
          onChanged: (value, checked) => setState(() {
            if (checked) {
              _filters.add(value);
            } else {
              _filters.remove(value);
            }
          }),
        ),
        AppSegmentedControl<String>(
          options: {
            'list': context.tr('common.gallery_list'),
            'board': context.tr('common.gallery_board'),
          },
          selected: _view,
          onChanged: (value) => setState(() => _view = value),
        ),
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(title: context.tr('common.gallery_progress')),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AppAvatar(name: context.tr('common.gallery_person')),
            const AppAvatar(name: ''),
            AppProgressRing(
              value: 0.7,
              label: context.tr('common.gallery_progress'),
            ),
            AppProgressRing(label: context.tr('common.loading')),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        AppProgressBar(
          value: 0.7,
          label: context.tr('common.gallery_progress'),
        ),
        const SizedBox(height: AppSpacing.xs),
        AppProgressBar(label: context.tr('common.loading')),
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(title: context.tr('common.gallery_actions')),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            AppButton(
              key: const ValueKey('gallery-toast'),
              label: context.tr('common.gallery_toast'),
              onPressed: () =>
                  showAppToast(context, context.tr('common.gallery_saved')),
            ),
            AppButton(
              key: const ValueKey('gallery-dialog'),
              label: context.tr('common.gallery_dialog'),
              onPressed: () async {
                await showConfirmDialog(
                  context,
                  title: context.tr('common.gallery_dialog'),
                  message: context.tr('common.gallery_confirm_message'),
                  confirmLabel: context.tr('common.delete'),
                  danger: true,
                );
              },
            ),
            AppButton(
              key: const ValueKey('gallery-sheet'),
              label: context.tr('common.gallery_sheet'),
              onPressed: () async {
                await showAppBottomSheet<void>(
                  context,
                  builder: (context) =>
                      EmptyState(title: context.tr('common.empty')),
                );
              },
            ),
          ],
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
        const SkeletonList(count: 2),
        const SizedBox(height: AppSpacing.xs),
        const SkeletonBox(
          key: ValueKey('gallery-skeleton'),
          height: AppSpacing.touchTarget,
        ),
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(title: context.tr('common.gallery_dashboard')),
        const SizedBox(height: AppSpacing.xs),
        ..._dashboardSamples(context),
        if (widget.recordComponents case final Widget components) ...[
          const SizedBox(height: AppSpacing.xl),
          components,
        ],
      ],
    );
  }

  // Sample data only: the real screens pass server values.
  List<Widget> _dashboardSamples(BuildContext context) {
    final locale = context.locale.toString();
    final monday = DateTime(2026, 12, 7);
    const ratios = [1.0, 0.9, 1.0, 1.0, 0.0, 0.0, 0.5];
    return [
      HeroCard(
        icon: AppIcons.time,
        eyebrow: context.tr('attendance.today_shift'),
        badge: context.tr('attendance.status.ready'),
        value: '09:58',
        message: context.tr(
          'attendance.window',
          namedArgs: {'from': '09:00', 'to': '12:00'},
        ),
        primary: HeroAction(
          key: const ValueKey('gallery-confirm-sheet'),
          label: context.tr('attendance.check_in'),
          icon: AppIcons.time,
          onPressed: () => showConfirmSheet(
            context,
            title: context.tr('attendance.check_in'),
            confirmLabel: context.tr('attendance.check_in'),
            icon: AppIcons.check,
          ),
        ),
        secondary: HeroAction(
          label: context.tr('attendance.log'),
          onPressed: () {},
        ),
      ),
      const SizedBox(height: AppSpacing.xs),
      HeroCard(
        eyebrow: context.tr('attendance.today_shift'),
        badge: context.tr('attendance.status.late'),
        badgeTone: HeroBadgeTone.attention,
        value: '10:42',
        primary: HeroAction(
          label: context.tr('attendance.check_in'),
          busy: true,
          onPressed: () {},
        ),
      ),
      const SizedBox(height: AppSpacing.xs),
      MetricTilesRow(
        items: [
          MetricTileData(
            icon: AppIcons.time,
            value: '10:00',
            label: context.tr('attendance.shift_start'),
          ),
          MetricTileData(
            icon: AppIcons.info,
            value: '10:30',
            label: context.tr('attendance.shift_late'),
            tint: MetricTint.pink,
          ),
          MetricTileData(
            icon: AppIcons.calendar,
            value: '12:00',
            label: context.tr('attendance.shift_close'),
            tint: MetricTint.olive,
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.xs),
      QuickTilesGrid(
        items: [
          QuickTileData(
            icon: AppIcons.history,
            label: context.tr('attendance.history'),
            onTap: () {},
          ),
          QuickTileData(
            icon: AppIcons.leave,
            label: context.tr('attendance.leaves'),
            onTap: () {},
          ),
          QuickTileData(
            icon: AppIcons.team,
            label: context.tr('common.disabled'),
            onTap: null,
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.xs),
      WeekBarsCard(
        title: context.tr('attendance.weekly'),
        summary: '78%',
        highlightIndex: ratios.length - 1,
        bars: [
          for (final (i, ratio) in ratios.indexed)
            WeekBar(
              label: DateFormat.E(locale).format(monday.add(Duration(days: i))),
              ratio: ratio,
            ),
        ],
      ),
    ];
  }
}
