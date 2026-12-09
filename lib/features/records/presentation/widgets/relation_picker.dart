import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/app_bottom_sheet.dart';
import 'package:findo_erp/core/design_system/widgets/app_list_tile.dart';
import 'package:findo_erp/core/design_system/widgets/app_search_field.dart';
import 'package:findo_erp/core/design_system/widgets/empty_state.dart';
import 'package:findo_erp/core/design_system/widgets/error_state.dart';
import 'package:findo_erp/core/design_system/widgets/section_header.dart';
import 'package:findo_erp/core/design_system/widgets/skeleton_list.dart';
import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/features/records/domain/record_response.dart';
import 'package:findo_erp/features/records/domain/records_repository.dart';
import 'package:flutter/material.dart';

typedef _RelationChoice = ({RecordRef? value});

class RelationPicker extends StatelessWidget {
  const RelationPicker({
    super.key,
    required this.repository,
    required this.entityKey,
    required this.label,
    this.selected,
    this.onChanged,
  });

  final RecordsRepository repository;
  final String entityKey;
  final String label;
  final RecordRef? selected;
  final ValueChanged<RecordRef?>? onChanged;

  @override
  Widget build(BuildContext context) => AppListTile(
    title: label,
    subtitle: selected?.name ?? context.tr('common.record_choose'),
    trailingIcon: AppIcons.expand,
    onTap: onChanged == null ? null : () => _open(context),
  );

  Future<void> _open(BuildContext context) async {
    final choice = await showAppBottomSheet<_RelationChoice>(
      context,
      builder: (_) => _RelationSheet(
        repository: repository,
        entityKey: entityKey,
        title: label,
        selected: selected,
      ),
    );
    if (context.mounted && choice != null) onChanged?.call(choice.value);
  }
}

class _RelationSheet extends StatefulWidget {
  const _RelationSheet({
    required this.repository,
    required this.entityKey,
    required this.title,
    this.selected,
  });

  final RecordsRepository repository;
  final String entityKey;
  final String title;
  final RecordRef? selected;

  @override
  State<_RelationSheet> createState() => _RelationSheetState();
}

class _RelationSheetState extends State<_RelationSheet> {
  String _query = '';
  Result<List<RecordRef>>? _reply;
  Timer? _debounce;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final ticket = ++_request;
    final reply = await widget.repository.options(widget.entityKey, q: _query);
    if (mounted && ticket == _request) setState(() => _reply = reply);
  }

  void _search(String value) {
    _request++;
    _query = value.trim();
    _debounce?.cancel();
    setState(() => _reply = null);
    _debounce = Timer(
      const Duration(milliseconds: 300),
      () => unawaited(_load()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        SectionHeader(title: widget.title),
        AppSearchField(onChanged: _search),
        if (widget.selected != null)
          AppListTile(
            title: context.tr('common.record_clear_selection'),
            onTap: () =>
                Navigator.of(context).pop<_RelationChoice>((value: null)),
          ),
        ...switch (_reply) {
          null => [const SkeletonList(count: 2)],
          Err(:final failure) => [
            ErrorState(
              title: context.tr(failure.messageKey),
              onAction: () async {
                setState(() => _reply = null);
                await _load();
              },
            ),
          ],
          Ok(:final value) when value.isEmpty => [
            EmptyState(title: context.tr('common.empty_generic')),
          ],
          Ok(:final value) => [
            for (final option in value)
              AppListTile(
                title: option.name,
                subtitle: option.code,
                trailingIcon: option.id == widget.selected?.id
                    ? AppIcons.check
                    : null,
                onTap: () =>
                    Navigator.of(context).pop<_RelationChoice>((value: option)),
              ),
          ],
        },
      ],
    );
  }
}
