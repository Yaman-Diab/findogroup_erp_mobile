import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/app_bottom_sheet.dart';
import 'package:findo_erp/core/design_system/widgets/app_button.dart';
import 'package:findo_erp/core/design_system/widgets/app_list_tile.dart';
import 'package:findo_erp/core/design_system/widgets/app_progress_ring.dart';
import 'package:findo_erp/core/design_system/widgets/app_search_field.dart';
import 'package:findo_erp/core/design_system/widgets/empty_state.dart';
import 'package:findo_erp/core/design_system/widgets/error_state.dart';
import 'package:findo_erp/core/design_system/widgets/filter_chips_row.dart';
import 'package:findo_erp/core/design_system/widgets/section_header.dart';
import 'package:findo_erp/core/design_system/widgets/skeleton_list.dart';
import 'package:findo_erp/core/state/load_status.dart';
import 'package:findo_erp/features/records/domain/entity_config.dart';
import 'package:findo_erp/features/records/domain/record_dto.dart';
import 'package:findo_erp/features/records/domain/record_query.dart';
import 'package:findo_erp/features/records/presentation/cubit/record_list_cubit.dart';
import 'package:findo_erp/features/records/presentation/widgets/record_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RecordListView extends StatefulWidget {
  const RecordListView({
    super.key,
    required this.config,
    this.onRecord,
    this.today,
    this.onCreate,
  });

  final EntityConfig config;
  final ValueChanged<RecordDto>? onRecord;
  final DateTime? today;
  final VoidCallback? onCreate;

  @override
  State<RecordListView> createState() => _RecordListViewState();
}

class _RecordListViewState extends State<RecordListView> {
  final _scroll = ScrollController();
  late final TextEditingController _search;

  @override
  void initState() {
    super.initState();
    _search = TextEditingController(
      text: context.read<RecordListCubit>().state.query.q,
    );
    _scroll.addListener(_checkNextPage);
  }

  void _checkNextPage() {
    if (!_scroll.hasClients ||
        _scroll.position.extentAfter > AppSpacing.paginationThreshold) {
      return;
    }
    final cubit = context.read<RecordListCubit>();
    if (cubit.state.failure == null) unawaited(cubit.loadMore());
  }

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RecordListCubit>();
    return BlocBuilder<RecordListCubit, RecordListState>(
      builder: (context, state) => RefreshIndicator(
        onRefresh: cubit.refresh,
        child: CustomScrollView(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.lg,
              ),
              sliver: SliverToBoxAdapter(child: _tools(context, cubit, state)),
            ),
            ..._body(context, cubit, state),
            // Keeps the end of the list clear of the floating bottom bar.
            SliverToBoxAdapter(child: SizedBox(height: context.bottomInset)),
          ],
        ),
      ),
    );
  }

  Widget _tools(
    BuildContext context,
    RecordListCubit cubit,
    RecordListState state,
  ) {
    final stages = state.query.statuses;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        AppSearchField(controller: _search, onChanged: cubit.search),
        FilterChipsRow<int?>(
          options: {
            null: context.tr('common.record_all'),
            for (final stage in widget.config.stages)
              stage.index: context.tr(widget.config.stageKey(stage.index)),
          },
          selected: stages.isEmpty ? const {null} : stages,
          onChanged: (stage, selected) async {
            final next = {...stages};
            if (stage == null) {
              next.clear();
            } else if (selected) {
              next.add(stage);
            } else {
              next.remove(stage);
            }
            await cubit.setStatuses(next);
          },
        ),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (widget.config.ownerField != null)
              FilterChip(
                label: Text(context.tr('common.record_mine')),
                selected: state.query.mine,
                onSelected: cubit.setMine,
              ),
            AppButton(
              label: context.tr('common.record_sort'),
              leadingIcon: AppIcons.sort,
              size: AppButtonSize.small,
              tone: AppButtonTone.ghost,
              onPressed: () => _showSort(context, cubit, state.query),
            ),
            if (state.rows.isNotEmpty &&
                state.canCreate &&
                widget.onCreate != null)
              _createButton(context),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
      ],
    );
  }

  List<Widget> _body(
    BuildContext context,
    RecordListCubit cubit,
    RecordListState state,
  ) {
    if (state.status == LoadStatus.loading) {
      return [
        const SliverPadding(
          padding: EdgeInsetsDirectional.all(AppSpacing.lg),
          sliver: SliverToBoxAdapter(child: SkeletonList()),
        ),
      ];
    }
    if (state.status == LoadStatus.failure) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: ErrorState(
              title: context.tr(
                state.failure?.messageKey ?? 'common.error_generic',
              ),
              onAction: cubit.load,
            ),
          ),
        ),
      ];
    }
    if (state.rows.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              EmptyState(title: context.tr('common.empty_generic')),
              if (state.canCreate && widget.onCreate != null)
                _createButton(context),
            ],
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        sliver: SliverList.builder(
          itemCount: state.rows.length,
          itemBuilder: (context, index) {
            final record = state.rows[index];
            return Padding(
              padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xs),
              child: RecordCard(
                config: widget.config,
                record: record,
                refs: state.refs,
                today: widget.today,
                onTap: widget.onRecord == null
                    ? null
                    : () => widget.onRecord!(record),
              ),
            );
          },
        ),
      ),
      if (state.loadingMore)
        SliverToBoxAdapter(
          child: Center(
            child: AppProgressRing(
              label: context.tr('common.loading'),
              size: AppSpacing.xxl,
            ),
          ),
        ),
      if (!state.loadingMore && state.failure != null)
        SliverToBoxAdapter(
          child: ErrorState(
            title: context.tr(state.failure!.messageKey),
            onAction: cubit.loadMore,
          ),
        ),
    ];
  }

  Widget _createButton(BuildContext context) => AppButton(
    label: context.tr('common.record_create'),
    leadingIcon: AppIcons.add,
    size: AppButtonSize.small,
    onPressed: widget.onCreate,
  );

  Future<void> _showSort(
    BuildContext context,
    RecordListCubit cubit,
    RecordQuery query,
  ) async {
    final sort = await showAppBottomSheet<(String, SortDirection)>(
      context,
      builder: (sheetContext) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          SectionHeader(title: sheetContext.tr('common.record_sort')),
          for (final (field, direction, label) in const [
            ('updated_at', SortDirection.desc, 'common.record_newest'),
            ('updated_at', SortDirection.asc, 'common.record_oldest'),
            ('name', SortDirection.asc, 'common.record_name_asc'),
            ('name', SortDirection.desc, 'common.record_name_desc'),
            ('status', SortDirection.asc, 'common.record_stage_order'),
          ])
            AppListTile(
              title: sheetContext.tr(label),
              trailingIcon: query.sort == field && query.dir == direction
                  ? AppIcons.check
                  : null,
              onTap: () => Navigator.of(sheetContext).pop((field, direction)),
            ),
        ],
      ),
    );
    if (sort != null && mounted) await cubit.setSort(sort.$1, sort.$2);
  }
}
