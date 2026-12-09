import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/section_header.dart';
import 'package:findo_erp/core/format/app_format.dart';
import 'package:findo_erp/features/records/domain/entity_config.dart';
import 'package:findo_erp/features/records/domain/record_response.dart';
import 'package:flutter/material.dart';

class ActivityTimeline extends StatelessWidget {
  const ActivityTimeline({
    super.key,
    required this.activity,
    this.refs = const {},
    this.config,
  });

  final List<RecordActivity> activity;
  final RecordRefs refs;
  final EntityConfig? config;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.xs,
    children: [
      SectionHeader(title: context.tr('common.record_activity')),
      if (activity.isEmpty)
        Text(
          context.tr('common.record_no_activity'),
          style: context.texts.bodySmall,
        ),
      for (final event in activity.reversed)
        Container(
          padding: const EdgeInsetsDirectional.only(
            start: AppSpacing.md,
            bottom: AppSpacing.xs,
          ),
          decoration: const BoxDecoration(
            border: BorderDirectional(
              start: BorderSide(color: AppColors.lineStrong),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('common.record_activity_${event.action.name}'),
                style: context.texts.titleMedium,
              ),
              Wrap(
                spacing: AppSpacing.xs,
                children: [
                  if (refs['employees']?[event.authorId]
                      case final RecordRef actor)
                    Text(actor.name),
                  Text(
                    AppFormat.date(event.createdAt),
                    style: context.texts.bodySmall,
                  ),
                ],
              ),
              if (config != null && event.toStatus != null)
                Text(context.tr(config!.stageKey(event.toStatus!))),
              if (event.note case final String note when note.isNotEmpty)
                Text(note),
            ],
          ),
        ),
    ],
  );
}
