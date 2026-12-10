import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/catalog/catalog.dart';
import '../../../core/catalog/catalog_gate.dart';
import '../../../core/di/injector.dart';
import '../../../core/l10n/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/stage_tones.dart';
import '../../../core/widgets/app_avatar.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_haptics.dart';
import '../../../core/widgets/filter_pill.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/motion.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/status_chip.dart';
import '../domain/records_models.dart';
import '../domain/records_repository.dart';
import 'decision_sheet.dart';
import 'record_detail_cubit.dart';
import 'record_value_format.dart';

/// `/r/:type/:id` — one record: header, approval / stage actions, fields,
/// comments and activity. Which buttons exist comes only from `abilities`.
class RecordDetailScreen extends StatelessWidget {
  const RecordDetailScreen({super.key, required this.type, required this.id});

  final String type;
  final String id;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          RecordDetailCubit(getIt<RecordsRepository>(), type: type, id: id)
            ..load(),
      child: CatalogGate(
        builder: (context, catalog) {
          final entity = catalog.entity(type);
          if (entity == null) {
            return AppScaffold(
              appBar: AppBar(),
              body: EmptyState(
                icon: Icons.search_off_rounded,
                title: 'common.not_found_title'.tr(),
                message: 'common.not_found_message'.tr(),
              ),
            );
          }
          return _DetailBody(entity: entity, catalog: catalog);
        },
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.entity, required this.catalog});

  final EntityDef entity;
  final Catalog catalog;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final cubit = context.read<RecordDetailCubit>();

    return AppScaffold(
      appBar: AppBar(title: Text(entity.label.of(lang))),
      body: BlocConsumer<RecordDetailCubit, RecordDetailState>(
        listenWhen: (a, b) =>
            b.actionFailure != null && a.actionFailure != b.actionFailure,
        listener: (context, state) {
          AppHaptics.error();
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(state.actionFailure!.message)),
            );
          cubit.actionFailureShown();
        },
        builder: (context, state) {
          final detail = state.detail;
          if (detail == null) {
            if (state.failure != null) {
              return ErrorState(
                message: state.failure!.message,
                retryLabel: 'common.retry'.tr(),
                onRetry: cubit.load,
              );
            }
            return const SkeletonCardList(count: 3);
          }
          return FadeIn(
            child: RefreshIndicator(
              onRefresh: cubit.load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.page,
                  AppSpacing.xs,
                  AppSpacing.page,
                  AppSpacing.xl,
                ),
                children: [
                  _Header(entity: entity, catalog: catalog, detail: detail),
                  SmoothSize(
                    child: _Actions(
                      entity: entity,
                      catalog: catalog,
                      detail: detail,
                      busy: state.busy,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.cardGap),
                  _Fields(entity: entity, catalog: catalog, detail: detail),
                  if (entity.comments) ...[
                    const SizedBox(height: AppSpacing.cardGap),
                    _Comments(detail: detail, busy: state.busy),
                  ],
                  if (detail.activity.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.cardGap),
                    _Activity(detail: detail, lang: lang),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.entity,
    required this.catalog,
    required this.detail,
  });

  final EntityDef entity;
  final Catalog catalog;
  final RecordDetail detail;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final record = detail.record;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(record.code, style: context.text.micro),
              ),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Swap(
                    alignment: AlignmentDirectional.centerEnd,
                    child: StatusChip(
                      key: ValueKey(record.status),
                      label: catalog.stageLabel(
                        entity.statusSet,
                        record.status,
                        lang,
                      ),
                      tone: StageTones.of(entity.statusSet, record.status),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(record.name, style: context.text.title),
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({
    required this.entity,
    required this.catalog,
    required this.detail,
    required this.busy,
  });

  final EntityDef entity;
  final Catalog catalog;
  final RecordDetail detail;
  final bool busy;

  Future<void> _decide(BuildContext context, {required bool approve}) async {
    final cubit = context.read<RecordDetailCubit>();
    final note = await showDecisionSheet(context, approve: approve);
    if (note == null) return;
    final done = await cubit.decide(
      approve: approve,
      note: note.isEmpty ? null : note,
    );
    if (done) AppHaptics.success();
  }

  Future<void> _move(BuildContext context, int target) async {
    final done = await context.read<RecordDetailCubit>().transition(target);
    if (done) AppHaptics.success();
  }

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final abilities = detail.abilities;
    final hasMoves = abilities.transitions.isNotEmpty;
    if (!abilities.approve && !hasMoves) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsetsDirectional.only(top: AppSpacing.cardGap),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (abilities.approve)
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'record.reject'.tr(),
                      kind: AppButtonKind.secondary,
                      icon: Icons.close_rounded,
                      onPressed: busy
                          ? null
                          : () => _decide(context, approve: false),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: AppButton(
                      label: 'record.approve'.tr(),
                      icon: Icons.check_rounded,
                      loading: busy,
                      onPressed: busy
                          ? null
                          : () => _decide(context, approve: true),
                    ),
                  ),
                ],
              ),
            if (abilities.approve && hasMoves)
              const SizedBox(height: AppSpacing.md),
            if (hasMoves) ...[
              Text('record.move_to'.tr(), style: context.text.label),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final target in abilities.transitions)
                    FilterPill(
                      label: catalog.stageLabel(entity.statusSet, target, lang),
                      tone: StageTones.of(entity.statusSet, target),
                      selected: false,
                      onTap: busy ? () {} : () => _move(context, target),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Fields extends StatelessWidget {
  const _Fields({
    required this.entity,
    required this.catalog,
    required this.detail,
  });

  final EntityDef entity;
  final Catalog catalog;
  final RecordDetail detail;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final c = context.colors;
    final text = context.text;
    final formatter = FieldValueFormatter(
      catalog: catalog,
      lang: lang,
      yes: 'common.yes'.tr(),
      no: 'common.no'.tr(),
    );

    final rows = <Widget>[];
    for (final field in entity.fields) {
      if (field.key == 'name') continue;
      final shown = formatter.format(
        field,
        detail.record[field.key],
        detail.refs,
      );
      if (rows.isNotEmpty) rows.add(Divider(height: 1, color: c.divider));
      rows.add(
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 4,
                child: Text(field.label.of(lang), style: text.bodySmall),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                flex: 6,
                child: Text(
                  shown.text ?? '—',
                  textDirection: shown.ltr ? TextDirection.ltr : null,
                  textAlign: shown.ltr ? TextAlign.left : TextAlign.start,
                  style: text.bodyStrong.copyWith(
                    color: shown.text == null ? c.textMuted : c.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('record.details'.tr(), style: text.subtitle),
          const SizedBox(height: AppSpacing.xxs),
          ...rows,
        ],
      ),
    );
  }
}

class _Comments extends StatefulWidget {
  const _Comments({required this.detail, required this.busy});

  final RecordDetail detail;
  final bool busy;

  @override
  State<_Comments> createState() => _CommentsState();
}

class _CommentsState extends State<_Comments> {
  final _controller = TextEditingController();

  /// Comments that were already there; only later ones animate in.
  late final Set<String> _initial;

  @override
  void initState() {
    super.initState();
    _initial = {for (final comment in widget.detail.comments) comment.id};
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final body = _controller.text.trim();
    if (body.isEmpty) return;
    _controller.clear();
    await context.read<RecordDetailCubit>().addComment(body);
  }

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final c = context.colors;
    final text = context.text;
    final comments = widget.detail.comments;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('record.comments'.tr(), style: text.subtitle),
          const SizedBox(height: AppSpacing.xs),
          if (comments.isEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(vertical: 6),
              child: Text('record.no_comments'.tr(), style: text.bodySmall),
            ),
          for (final comment in comments)
            GrowIn(
              key: ValueKey(comment.id),
              animate: !_initial.contains(comment.id),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  bottom: AppSpacing.sm,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppAvatar(name: comment.authorName ?? '?', size: 32),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: comment.authorName ?? '—',
                                  style: text.label,
                                ),
                                if (comment.createdAt != null)
                                  TextSpan(
                                    text:
                                        '  ${AppFormatters.date(comment.createdAt!, lang)} · ${AppFormatters.time(comment.createdAt!)}',
                                    style: text.caption,
                                  ),
                              ],
                            ),
                          ),
                          Text(comment.body, style: text.body),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (widget.detail.abilities.comment) ...[
            Divider(height: AppSpacing.md, color: c.divider),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.newline,
                    style: text.body,
                    decoration: InputDecoration(
                      hintText: 'record.write_comment'.tr(),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                IconButton.filled(
                  tooltip: 'common.send'.tr(),
                  onPressed: widget.busy ? null : _send,
                  icon: const Icon(Icons.send_rounded, size: 20),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Activity extends StatelessWidget {
  const _Activity({required this.detail, required this.lang});

  final RecordDetail detail;
  final String lang;

  /// Known audit actions get a translated sentence; anything else is shown
  /// as the server wrote it.
  static String _actionLabel(String action) => switch (action) {
    'created' => 'record.action_created'.tr(),
    'status' => 'record.action_status'.tr(),
    'approved' => 'record.action_approved'.tr(),
    'rejected' => 'record.action_rejected'.tr(),
    'comment' => 'record.action_comment'.tr(),
    _ => action,
  };

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final c = context.colors;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('record.activity'.tr(), style: text.subtitle),
          const SizedBox(height: AppSpacing.xs),
          for (final entry in detail.activity)
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(vertical: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    margin: const EdgeInsetsDirectional.only(top: 7, end: 10),
                    decoration: BoxDecoration(
                      color: c.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_actionLabel(entry.action), style: text.body),
                        Text(
                          [
                            if (entry.actor != null) entry.actor!,
                            if (entry.at != null)
                              '${AppFormatters.date(entry.at!, lang)} · ${AppFormatters.time(entry.at!)}',
                          ].join(' · '),
                          style: text.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
