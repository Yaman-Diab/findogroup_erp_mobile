import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/app_toast.dart';
import 'package:findo_erp/core/design_system/widgets/empty_state.dart';
import 'package:findo_erp/core/design_system/widgets/glass_card.dart';
import 'package:findo_erp/core/design_system/widgets/stage_badge.dart';
import 'package:findo_erp/core/format/app_format.dart';
import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/features/records/domain/abilities.dart';
import 'package:findo_erp/features/records/domain/entity_config.dart';
import 'package:findo_erp/features/records/domain/record_dto.dart';
import 'package:findo_erp/features/records/domain/record_response.dart';
import 'package:findo_erp/features/records/domain/records_repository.dart';
import 'package:findo_erp/features/records/presentation/widgets/record_card.dart';
import 'package:flutter/material.dart';

typedef PipelineCardBuilder = Widget Function(
  BuildContext context,
  RecordDto record,
);

class PipelineBoard extends StatefulWidget {
  const PipelineBoard({
    super.key,
    required this.config,
    required this.records,
    required this.repository,
    required this.abilities,
    this.refs = const {},
    this.cardBuilder,
    this.showMoney = false,
    this.onMoved,
  });

  final EntityConfig config;
  final List<RecordDto> records;
  final RecordsRepository repository;
  final Map<String, Abilities> abilities;
  final RecordRefs refs;
  final PipelineCardBuilder? cardBuilder;
  final bool showMoney;
  final ValueChanged<RecordDto>? onMoved;

  @override
  State<PipelineBoard> createState() => _PipelineBoardState();
}

class _PipelineBoardState extends State<PipelineBoard> {
  final _controller = PageController(
    viewportFraction: AppSpacing.boardViewportFraction,
  );
  final _changes = <String, RecordDto>{};
  final _latestAbilities = <String, Abilities>{};
  final _moving = <String>{};

  @override
  void didUpdateWidget(covariant PipelineBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config.key != widget.config.key) {
      _changes.clear();
      _latestAbilities.clear();
      _moving.clear();
      return;
    }
    if (!identical(widget.records, oldWidget.records)) {
      final current = {
        for (final row in widget.records) row.id: row.lockVersion,
      };
      _changes.removeWhere((id, row) {
        final retired = (current[id] ?? row.lockVersion) >= row.lockVersion;
        if (retired) _latestAbilities.remove(id);
        return retired;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Abilities _abilitiesFor(RecordDto row) =>
      _latestAbilities[row.id] ?? widget.abilities[row.id] ?? const Abilities();

  bool _canMove(RecordDto row, int stage) =>
      row.status != stage &&
      !_moving.contains(row.id) &&
      _abilitiesFor(row).transitions.contains(stage);

  Future<void> _move(RecordDto row, int stage) async {
    if (!_canMove(row, stage)) return;
    final config = widget.config;
    final repository = widget.repository;
    setState(() => _moving.add(row.id));
    final result = await repository.transition(
      config.key,
      row.id,
      stage,
      lockVersion: row.lockVersion,
    );
    if (!mounted || config.key != widget.config.key) return;
    switch (result) {
      case Err(:final failure):
        setState(() => _moving.remove(row.id));
        showAppToast(context, context.tr(failure.messageKey));
      case Ok(:final value):
        setState(() => _changes[row.id] = value);
        final detail = await repository.get(config.key, value.id);
        if (!mounted || config.key != widget.config.key) return;
        setState(() {
          _moving.remove(row.id);
          _latestAbilities[row.id] = switch (detail) {
            Ok(:final value) => value.abilities,
            Err() => const Abilities(),
          };
        });
        widget.onMoved?.call(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rows = widget.records.map((row) => _changes[row.id] ?? row).toList();
    return PageView.builder(
      controller: _controller,
      padEnds: false,
      itemCount: widget.config.stages.length,
      itemBuilder: (context, index) {
        final stage = widget.config.stages[index];
        final stageRows = rows
            .where((row) => row.status == stage.index)
            .toList(growable: false);
        return DragTarget<RecordDto>(
          key: ValueKey('pipeline-stage-${stage.index}'),
          onWillAcceptWithDetails: (item) => _canMove(item.data, stage.index),
          onAcceptWithDetails: (item) =>
              unawaited(_move(item.data, stage.index)),
          builder: (context, candidates, rejected) {
            final amount = stageRows.fold<num>(
              0,
              (sum, row) => sum + (row.number('amount') ?? 0),
            );
            return Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
              child: ColoredBox(
                color: candidates.isEmpty
                    ? AppColors.transparent
                    : AppColors.harborSoft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.all(AppSpacing.xs),
                      child: Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xxs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          StageBadge(
                            label: context.tr(
                              widget.config.stageKey(stage.index),
                            ),
                            tone: stage.tone,
                          ),
                          Text(AppFormat.number(stageRows.length)),
                          if (widget.showMoney)
                            Text(
                              AppFormat.money(
                                amount,
                                symbol: context.tr('common.currency_symbol'),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: stageRows.isEmpty
                          ? Center(
                              child: EmptyState(
                                title: context.tr('common.empty_generic'),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsetsDirectional.all(
                                AppSpacing.xs,
                              ),
                              itemCount: stageRows.length,
                              itemBuilder: (context, rowIndex) =>
                                  _card(context, stageRows[rowIndex]),
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: AppSpacing.xs),
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _card(BuildContext context, RecordDto row) {
    final allowed = _abilitiesFor(row).transitions
        .where(
          (stage) => widget.config.stage(stage) != null && _canMove(row, stage),
        )
        .toList(growable: false);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (allowed.isNotEmpty)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: PopupMenuButton<int>(
              key: ValueKey('pipeline-move-${row.id}'),
              tooltip: context.tr('common.record_move'),
              icon: const Icon(AppIcons.more),
              itemBuilder: (context) => [
                for (final stage in allowed)
                  PopupMenuItem(
                    value: stage,
                    child: Text(context.tr(widget.config.stageKey(stage))),
                  ),
              ],
              onSelected: (stage) => unawaited(_move(row, stage)),
            ),
          ),
        widget.cardBuilder?.call(context, row) ??
            RecordCard(config: widget.config, record: row, refs: widget.refs),
      ],
    );
    if (allowed.isEmpty) return content;

    return LongPressDraggable<RecordDto>(
      key: ValueKey('pipeline-card-${row.id}'),
      data: row,
      maxSimultaneousDrags: 1,
      feedback: Material(
        type: MaterialType.transparency,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.boardFeedbackWidth,
          ),
          child: GlassCard(child: Text(row.name)),
        ),
      ),
      child: content,
    );
  }
}
