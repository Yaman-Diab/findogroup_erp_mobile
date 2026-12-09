import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_radius.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/app_avatar.dart';
import 'package:findo_erp/core/design_system/widgets/glass_card.dart';
import 'package:findo_erp/core/design_system/widgets/stage_badge.dart';
import 'package:findo_erp/features/records/domain/entity_config.dart';
import 'package:findo_erp/features/records/domain/field_def.dart';
import 'package:findo_erp/features/records/domain/record_dto.dart';
import 'package:findo_erp/features/records/domain/record_response.dart';
import 'package:findo_erp/features/records/presentation/widgets/record_field_value.dart';
import 'package:flutter/material.dart';

class RecordCard extends StatelessWidget {
  const RecordCard({
    super.key,
    required this.config,
    required this.record,
    required this.refs,
    this.today,
    this.onTap,
  });

  final EntityConfig config;
  final RecordDto record;
  final RecordRefs refs;
  final DateTime? today;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final stage = config.stage(record.status);
    final ownerField = config.ownerField;
    final owner = ownerField == null
        ? null
        : refs['employees']?[record.text(ownerField)];
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        customBorder: const RoundedRectangleBorder(
          borderRadius: AppRadius.card,
        ),
        child: GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              Row(
                spacing: AppSpacing.xs,
                children: [
                  if (owner != null && !owner.deleted)
                    AppAvatar(name: owner.name),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(record.name, style: context.texts.titleLarge),
                        if (record.code.isNotEmpty)
                          Text(
                            record.code,
                            style: context.texts.bodySmall,
                            textDirection: TextDirection.ltr,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (stage != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: StageBadge(
                    label: context.tr(config.stageKey(stage.index)),
                    tone: stage.tone,
                  ),
                ),
              for (final key in config.cardFields)
                if (config.field(key) case final FieldDef field)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr(field.labelKey(config.key)),
                        style: context.texts.bodySmall,
                      ),
                      RecordFieldValue(
                        config: config,
                        field: field,
                        record: record,
                        refs: refs,
                        today: today,
                      ),
                    ],
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
