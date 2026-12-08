import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/catalog/catalog.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/stage_tones.dart';
import '../../../core/widgets/filter_pill.dart';
import '../../../core/widgets/state_views.dart';
import 'record_card.dart';
import 'record_list_cubit.dart';
import 'record_value_format.dart';

/// The generic list experience: search, stage filter pills, card list with
/// paging and pull-to-refresh. Reused by every entity page (and by the
/// creative-approvals tabs). Needs a [RecordListCubit] above it.
class RecordListView extends StatefulWidget {
  const RecordListView({
    super.key,
    required this.entity,
    required this.catalog,
    this.showStageFilter = true,
  });

  final EntityDef entity;
  final Catalog catalog;
  final bool showStageFilter;

  @override
  State<RecordListView> createState() => _RecordListViewState();
}

class _RecordListViewState extends State<RecordListView> {
  final _scroll = ScrollController();
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_maybeLoadMore);
    context.read<RecordListCubit>().load();
  }

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  void _maybeLoadMore() {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    if (position.pixels >= position.maxScrollExtent - 320) {
      context.read<RecordListCubit>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final cubit = context.read<RecordListCubit>();
    final formatter = FieldValueFormatter(
      catalog: widget.catalog,
      lang: lang,
      yes: 'common.yes'.tr(),
      no: 'common.no'.tr(),
    );
    final stageCount = widget.catalog.stageCount(widget.entity.statusSet);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.page,
            AppSpacing.xxs,
            AppSpacing.page,
            AppSpacing.xs,
          ),
          child: TextField(
            controller: _search,
            onChanged: cubit.setQuery,
            textInputAction: TextInputAction.search,
            style: context.text.body,
            decoration: InputDecoration(
              hintText: 'common.search_hint'.tr(),
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: ValueListenableBuilder<TextEditingValue>(
                valueListenable: _search,
                builder: (context, value, _) => value.text.isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(
                        tooltip: 'common.clear'.tr(),
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _search.clear();
                          cubit.setQuery('');
                        },
                      ),
              ),
            ),
          ),
        ),
        if (widget.showStageFilter && stageCount > 1)
          SizedBox(
            height: 46,
            child: BlocBuilder<RecordListCubit, RecordListState>(
              buildWhen: (a, b) => a.status != b.status,
              builder: (context, state) => ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.page,
                ),
                children: [
                  FilterPill(
                    label: 'common.all'.tr(),
                    selected: state.status == null,
                    onTap: () => cubit.setStatus(null),
                  ),
                  for (var i = 0; i < stageCount; i++) ...[
                    const SizedBox(width: AppSpacing.xs),
                    FilterPill(
                      label: widget.catalog.stageLabel(
                        widget.entity.statusSet,
                        i,
                        lang,
                      ),
                      tone: StageTones.of(widget.entity.statusSet, i),
                      selected: state.status == i,
                      onTap: () => cubit.setStatus(i),
                    ),
                  ],
                ],
              ),
            ),
          ),
        Expanded(
          child: BlocBuilder<RecordListCubit, RecordListState>(
            builder: (context, state) {
              if (state.loading && state.items.isEmpty) {
                return const SkeletonCardList();
              }
              if (state.failure != null && state.items.isEmpty) {
                return ErrorState(
                  message: state.failure!.message,
                  retryLabel: 'common.retry'.tr(),
                  onRetry: cubit.load,
                );
              }
              if (state.items.isEmpty) {
                return EmptyState(
                  icon: Icons.inbox_outlined,
                  title: state.query.isEmpty
                      ? 'common.empty_title'.tr()
                      : 'common.empty_search_title'.tr(),
                  message: state.query.isEmpty
                      ? 'common.empty_message'.tr()
                      : 'common.empty_search_message'.tr(),
                );
              }
              return RefreshIndicator(
                onRefresh: cubit.refresh,
                child: ListView.separated(
                  controller: _scroll,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.page,
                    AppSpacing.xs,
                    AppSpacing.page,
                    AppSpacing.xl,
                  ),
                  itemCount: state.items.length + (state.loadingMore ? 1 : 0),
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.cardGap),
                  itemBuilder: (context, i) {
                    if (i >= state.items.length) {
                      return const Padding(
                        padding: EdgeInsets.all(AppSpacing.md),
                        child: Center(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.4),
                          ),
                        ),
                      );
                    }
                    final record = state.items[i];
                    return RecordCard(
                      record: record,
                      entity: widget.entity,
                      refs: state.refs,
                      formatter: formatter,
                      lang: lang,
                      onTap: () =>
                          context.push('/r/${record.type}/${record.id}'),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
