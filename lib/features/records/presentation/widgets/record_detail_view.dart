import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/app_avatar.dart';
import 'package:findo_erp/core/design_system/widgets/app_button.dart';
import 'package:findo_erp/core/design_system/widgets/app_toast.dart';
import 'package:findo_erp/core/design_system/widgets/confirm_dialog.dart';
import 'package:findo_erp/core/design_system/widgets/error_state.dart';
import 'package:findo_erp/core/design_system/widgets/glass_card.dart';
import 'package:findo_erp/core/design_system/widgets/section_header.dart';
import 'package:findo_erp/core/design_system/widgets/skeleton_list.dart';
import 'package:findo_erp/core/design_system/widgets/stage_badge.dart';
import 'package:findo_erp/core/error/failure.dart';
import 'package:findo_erp/core/state/load_status.dart';
import 'package:findo_erp/features/records/domain/entity_config.dart';
import 'package:findo_erp/features/records/domain/field_def.dart';
import 'package:findo_erp/features/records/domain/record_attachment.dart';
import 'package:findo_erp/features/records/domain/record_response.dart';
import 'package:findo_erp/features/records/presentation/cubit/record_detail_cubit.dart';
import 'package:findo_erp/features/records/presentation/widgets/activity_timeline.dart';
import 'package:findo_erp/features/records/presentation/widgets/attachment_tile.dart';
import 'package:findo_erp/features/records/presentation/widgets/comments_section.dart';
import 'package:findo_erp/features/records/presentation/widgets/decision_sheet.dart';
import 'package:findo_erp/features/records/presentation/widgets/key_value_rows.dart';
import 'package:findo_erp/features/records/presentation/widgets/record_field_value.dart';
import 'package:findo_erp/features/records/presentation/widgets/related_records_section.dart';
import 'package:findo_erp/features/records/presentation/widgets/stage_transition_sheet.dart';
import 'package:findo_erp/features/records/presentation/widgets/warning_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

typedef OpenRecord = void Function(String entityKey, String id);

class RecordDetailView extends StatelessWidget {
  const RecordDetailView({
    super.key,
    required this.config,
    this.today,
    this.onOpenRecord,
    this.onEdit,
    this.onDeleted,
    this.onBackToList,
  });

  final EntityConfig config;
  final DateTime? today;
  final OpenRecord? onOpenRecord;
  final VoidCallback? onEdit;
  final VoidCallback? onDeleted;
  final VoidCallback? onBackToList;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RecordDetailCubit>();
    return BlocBuilder<RecordDetailCubit, RecordDetailState>(
      builder: (context, state) {
        final detail = state.detail;
        if (state.status == LoadStatus.loading) {
          return const Padding(
            padding: EdgeInsetsDirectional.all(AppSpacing.lg),
            child: SkeletonList(),
          );
        }
        if (detail == null) {
          final failure = state.failure;
          final permanent =
              failure is NotFound ||
              failure is Forbidden ||
              failure is Unauthorized;
          return Center(
            child: ErrorState(
              title: context.tr(failure?.messageKey ?? 'common.error_generic'),
              actionLabel: permanent
                  ? context.tr('common.record_back_to_list')
                  : null,
              onAction: permanent ? onBackToList : cubit.load,
            ),
          );
        }
        return _content(context, cubit, state, detail);
      },
    );
  }

  Widget _content(
    BuildContext context,
    RecordDetailCubit cubit,
    RecordDetailState state,
    RecordDetail detail,
  ) {
    final attachments = [
      for (final field in config.fields)
        if (RecordAttachment.fromValue(detail.data[field.key])
            case final RecordAttachment file)
          file,
    ];
    final factFields = [
      for (final key in config.cardFields)
        if (config.field(key) case final FieldDef field) field,
    ];
    final fields = config.fields.where(
      (field) => field.key != 'name' && field.type != FieldType.file,
    );
    return RefreshIndicator(
      onRefresh: state.busy ? () async {} : () => cubit.load(preserve: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg + context.bottomInset,
        ),
        children: [
          _header(context, detail),
          const SizedBox(height: AppSpacing.md),
          if (state.actionFailure is Conflict) ...[
            WarningBanner(message: context.tr('common.error_conflict')),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppButton(
                label: context.tr('common.record_reload'),
                onPressed: cubit.load,
              ),
            ),
          ],
          _actions(context, cubit, state, detail),
          const SizedBox(height: AppSpacing.md),
          for (final warning in detail.warnings) ...[
            WarningBanner(message: context.tr(warning)),
            const SizedBox(height: AppSpacing.xs),
          ],
          if (factFields.isNotEmpty) ...[
            _facts(context, factFields, detail),
            const SizedBox(height: AppSpacing.md),
          ],
          SectionHeader(title: context.tr('common.details')),
          const SizedBox(height: AppSpacing.xs),
          GlassCard(
            child: KeyValueRows(
              rows: [
                for (final field in fields)
                  (
                    label: context.tr(field.labelKey(config.key)),
                    value: _fieldValue(context, field, detail),
                  ),
              ],
            ),
          ),
          if (attachments.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            SectionHeader(title: context.tr('common.record_attachments')),
            for (final file in attachments) AttachmentTile(attachment: file),
          ],
          const SizedBox(height: AppSpacing.lg),
          RelatedRecordsSection(
            groups: detail.related,
            onOpen: onOpenRecord == null
                ? null
                : (entity, row) => onOpenRecord!(entity, row.id),
          ),
          if (detail.comments case final List<RecordComment> comments) ...[
            const SizedBox(height: AppSpacing.lg),
            CommentsSection(
              comments: comments,
              abilities: detail.abilities,
              refs: detail.refs,
              onSubmit: cubit.addComment,
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          ActivityTimeline(
            activity: detail.activity,
            refs: detail.refs,
            config: config,
          ),
        ],
      ),
    );
  }

  Widget _actions(
    BuildContext context,
    RecordDetailCubit cubit,
    RecordDetailState state,
    RecordDetail detail,
  ) {
    final abilities = detail.abilities;
    final blocked = state.busy || state.actionFailure is Conflict;
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        if (abilities.edit && onEdit != null)
          AppButton(
            label: context.tr('common.record_edit'),
            tone: AppButtonTone.ghost,
            onPressed: blocked ? null : onEdit,
          ),
        if (abilities.delete)
          AppButton(
            label: context.tr('common.delete'),
            tone: AppButtonTone.danger,
            onPressed: blocked ? null : () => _delete(context, cubit),
          ),
        if (abilities.transitions.isNotEmpty)
          AppButton(
            label: context.tr('common.record_move'),
            tone: AppButtonTone.ghost,
            onPressed: blocked
                ? null
                : () async {
                    final stage = await StageTransitionSheet.show(
                      context,
                      config: config,
                      abilities: abilities,
                    );
                    if (stage != null && context.mounted) {
                      await _report(context, cubit, cubit.move(stage));
                    }
                  },
          ),
        if (abilities.approve)
          AppButton(
            label: context.tr('common.record_decision'),
            onPressed: blocked
                ? null
                : () async {
                    final decision = await DecisionSheet.show(context);
                    if (decision != null && context.mounted) {
                      await _report(
                        context,
                        cubit,
                        cubit.decide(decision.decision, decision.note),
                      );
                    }
                  },
          ),
      ],
    );
  }

  Future<bool> _report(
    BuildContext context,
    RecordDetailCubit cubit,
    Future<bool> operation, {
    String successKey = 'common.record_action_done',
  }) async {
    final success = await operation;
    if (!context.mounted) return success;
    if (success) {
      showAppToast(context, context.tr(successKey));
    } else if (cubit.state.actionFailure case final Failure failure
        when failure is! Conflict) {
      showAppToast(context, context.tr(failure.messageKey));
    }
    return success;
  }

  Future<void> _delete(BuildContext context, RecordDetailCubit cubit) async {
    final confirmed = await showConfirmDialog(
      context,
      title: context.tr('common.delete'),
      message: context.tr('common.record_confirm_delete'),
      confirmLabel: context.tr('common.delete'),
      danger: true,
    );
    if (!confirmed || !context.mounted) return;
    final removed = await _report(
      context,
      cubit,
      cubit.delete(),
      successKey: 'common.record_deleted',
    );
    if (removed && context.mounted) onDeleted?.call();
  }

  Widget _header(BuildContext context, RecordDetail detail) {
    final record = detail.data;
    final ownerField = config.ownerField;
    final owner = ownerField == null
        ? null
        : detail.refs['employees']?[record.text(ownerField)];
    final stage = config.stage(record.status);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          Semantics(
            header: true,
            child: Text(record.name, style: context.texts.headlineSmall),
          ),
          if (record.code.isNotEmpty)
            Text(
              record.code,
              style: context.texts.bodySmall,
              textDirection: TextDirection.ltr,
            ),
          if (stage != null)
            StageBadge(
              label: context.tr(config.stageKey(stage.index)),
              tone: stage.tone,
            ),
          if (owner != null && !owner.deleted)
            Row(
              spacing: AppSpacing.xs,
              children: [
                AppAvatar(name: owner.name),
                Expanded(child: Text(owner.name)),
              ],
            ),
        ],
      ),
    );
  }

  Widget _facts(
    BuildContext context,
    List<FieldDef> fields,
    RecordDetail detail,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final span =
            constraints.maxWidth >=
                AppSpacing.recordFactMinWidth * 2 + AppSpacing.xs
            ? 2
            : 1;
        final width =
            (constraints.maxWidth - (span - 1) * AppSpacing.xs) / span;
        return Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final field in fields)
              SizedBox(
                width: width,
                child: GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr(field.labelKey(config.key)),
                        style: context.texts.bodySmall,
                      ),
                      _fieldValue(context, field, detail),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _fieldValue(
    BuildContext context,
    FieldDef field,
    RecordDetail detail,
  ) {
    final open = onOpenRecord;
    final target = field.entityKey;
    final id = detail.data.text(field.key);
    final reference = detail.refs[target]?[id];
    if (open != null &&
        target != null &&
        id != null &&
        reference != null &&
        !reference.deleted) {
      return TextButton(
        onPressed: () => open(target, id),
        child: Text(reference.name, textAlign: TextAlign.start),
      );
    }
    return RecordFieldValue(
      config: config,
      field: field,
      record: detail.data,
      refs: detail.refs,
      today: today,
    );
  }
}
