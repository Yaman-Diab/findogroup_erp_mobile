import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/clock/clock.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/app_button.dart';
import 'package:findo_erp/core/design_system/widgets/empty_state.dart';
import 'package:findo_erp/core/design_system/widgets/error_state.dart';
import 'package:findo_erp/core/design_system/widgets/section_header.dart';
import 'package:findo_erp/core/design_system/widgets/skeleton_list.dart';
import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/features/records/domain/abilities.dart';
import 'package:findo_erp/features/records/domain/default_entity_registry.dart';
import 'package:findo_erp/features/records/domain/line_item.dart';
import 'package:findo_erp/features/records/domain/record_attachment.dart';
import 'package:findo_erp/features/records/domain/record_dto.dart';
import 'package:findo_erp/features/records/domain/record_query.dart';
import 'package:findo_erp/features/records/domain/record_response.dart';
import 'package:findo_erp/features/records/domain/records_repository.dart';
import 'package:findo_erp/features/records/presentation/widgets/activity_timeline.dart';
import 'package:findo_erp/features/records/presentation/widgets/attachment_picker.dart';
import 'package:findo_erp/features/records/presentation/widgets/attachment_tile.dart';
import 'package:findo_erp/features/records/presentation/widgets/comments_section.dart';
import 'package:findo_erp/features/records/presentation/widgets/date_field.dart';
import 'package:findo_erp/features/records/presentation/widgets/decision_sheet.dart';
import 'package:findo_erp/features/records/presentation/widgets/key_value_rows.dart';
import 'package:findo_erp/features/records/presentation/widgets/line_items_editor.dart';
import 'package:findo_erp/features/records/presentation/widgets/money_field.dart';
import 'package:findo_erp/features/records/presentation/widgets/percent_slider.dart';
import 'package:findo_erp/features/records/presentation/widgets/pipeline_board.dart';
import 'package:findo_erp/features/records/presentation/widgets/related_records_section.dart';
import 'package:findo_erp/features/records/presentation/widgets/relation_picker.dart';
import 'package:findo_erp/features/records/presentation/widgets/stage_transition_sheet.dart';
import 'package:findo_erp/features/records/presentation/widgets/time_field.dart';
import 'package:findo_erp/features/records/presentation/widgets/warning_banner.dart';
import 'package:flutter/material.dart';

typedef _BoardData = ({RecordsPage page, Map<String, Abilities> abilities});

class RecordComponentsGallery extends StatefulWidget {
  const RecordComponentsGallery({
    super.key,
    required this.repository,
    required this.clock,
  });

  final RecordsRepository repository;
  final Clock clock;

  @override
  State<RecordComponentsGallery> createState() =>
      _RecordComponentsGalleryState();
}

class _RecordComponentsGalleryState extends State<RecordComponentsGallery> {
  final _leads = defaultEntityRegistry['leads']!;
  final _money = TextEditingController(text: '1250.50');
  late Future<Result<_BoardData>> _board = _loadBoard();
  late DateTime _date = widget.clock.now();
  TimeOfDay _time = const TimeOfDay(hour: 9, minute: 30);
  RecordRef? _relation;
  RecordAttachment? _attachment = AttachmentPicker.samples.first;
  double _progress = 65;
  List<LineItem>? _items;
  var _commentId = 0;

  Future<Result<_BoardData>> _loadBoard() async {
    final reply = await widget.repository.list(
      _leads.key,
      const RecordQuery(perPage: 5, sort: 'code', dir: SortDirection.asc),
    );
    switch (reply) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        final replies = await Future.wait(
          value.data.map((row) async {
            return (row.id, await widget.repository.get(_leads.key, row.id));
          }),
        );
        return Ok((
          page: value,
          abilities: {
            for (final (id, result) in replies)
              if (result case Ok(:final value)) id: value.abilities,
          },
        ));
    }
  }

  @override
  void dispose() {
    _money.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = widget.clock.now();
    final sample = context.tr('common.record_sample_title');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        SectionHeader(title: context.tr('common.record_components')),
        SizedBox(
          height: AppSpacing.boardGalleryHeight,
          child: FutureBuilder<Result<_BoardData>>(
            future: _board,
            builder: (context, snapshot) => switch (snapshot.data) {
              null => const SkeletonList(),
              Err(:final failure) => ErrorState(
                title: context.tr(failure.messageKey),
                onAction: () => setState(() => _board = _loadBoard()),
              ),
              Ok(:final value) when value.page.data.isEmpty => EmptyState(
                title: context.tr('common.empty_generic'),
              ),
              Ok(:final value) => PipelineBoard(
                config: _leads,
                records: value.page.data,
                refs: value.page.refs,
                abilities: value.abilities,
                repository: widget.repository,
              ),
            },
          ),
        ),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            AppButton(
              label: context.tr('common.record_move'),
              onPressed: () async {
                await StageTransitionSheet.show(
                  context,
                  config: _leads,
                  abilities: const Abilities(transitions: [1, 5]),
                );
              },
            ),
            AppButton(
              label: context.tr('common.record_decision'),
              onPressed: () async {
                await DecisionSheet.show(context);
              },
            ),
          ],
        ),
        RelationPicker(
          repository: widget.repository,
          entityKey: 'leads',
          label: context.tr('entity.leads'),
          selected: _relation,
          onChanged: (value) => setState(() => _relation = value),
        ),
        AttachmentTile(attachment: AttachmentPicker.samples.last),
        AttachmentPicker(
          value: _attachment,
          onChanged: (value) => setState(() => _attachment = value),
        ),
        LineItemsEditor(
          items: _items ?? [LineItem(name: sample, qty: 2, price: 700)],
          onChanged: (value) => setState(() => _items = value),
        ),
        DateField(
          label: context.tr('field.calendar.date'),
          today: now,
          value: _date,
          onChanged: (value) => setState(() => _date = value),
        ),
        TimeField(
          label: context.tr('field.calendar.time'),
          value: _time,
          onChanged: (value) => setState(() => _time = value),
        ),
        MoneyField(label: context.tr('field.deals.amount'), controller: _money),
        PercentSlider(
          label: context.tr('field.projects.progress'),
          value: _progress,
          onChanged: (value) => setState(() => _progress = value),
        ),
        WarningBanner(message: context.tr('common.record_sample_warning')),
        KeyValueRows(
          rows: [(label: context.tr('field.leads.name'), value: Text(sample))],
        ),
        CommentsSection(
          comments: const [],
          abilities: const Abilities(comment: true),
          onSubmit: (body) async => Ok(
            RecordComment(
              id: 'sample-${++_commentId}',
              authorId: 'sample',
              body: body,
              createdAt: now,
            ),
          ),
        ),
        ActivityTimeline(
          activity: [
            RecordActivity(
              action: ActivityAction.created,
              authorId: 'sample',
              createdAt: now,
            ),
          ],
        ),
        RelatedRecordsSection(
          groups: [
            RelatedRecords('leads', [
              RecordDto({'name': sample, 'code': 'LD-0001'}),
            ]),
          ],
        ),
      ],
    );
  }
}
