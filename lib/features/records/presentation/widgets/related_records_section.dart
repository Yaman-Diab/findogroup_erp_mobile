import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/app_list_tile.dart';
import 'package:findo_erp/core/design_system/widgets/section_header.dart';
import 'package:findo_erp/features/records/domain/record_dto.dart';
import 'package:findo_erp/features/records/domain/record_response.dart';
import 'package:flutter/material.dart';

class RelatedRecordsSection extends StatelessWidget {
  const RelatedRecordsSection({super.key, required this.groups, this.onOpen});

  final List<RelatedRecords> groups;
  final void Function(String entityKey, RecordDto item)? onOpen;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.xs,
    children: [
      SectionHeader(title: context.tr('common.record_related')),
      if (groups.isEmpty)
        Text(
          context.tr('common.empty_generic'),
          style: context.texts.bodySmall,
        ),
      for (final group in groups) ...[
        Text(
          context.tr('entity.${group.entityKey}'),
          style: context.texts.titleMedium,
        ),
        for (final item in group.data)
          AppListTile(
            title: item.name,
            subtitle: item.code,
            trailingIcon: onOpen == null ? null : AppIcons.next,
            onTap: onOpen == null ? null : () => onOpen!(group.entityKey, item),
          ),
      ],
    ],
  );
}
