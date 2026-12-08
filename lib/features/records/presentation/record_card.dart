import 'package:flutter/material.dart';

import '../../../core/catalog/catalog.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/stage_tones.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../domain/records_models.dart';
import 'record_value_format.dart';

/// Default list card (FLUTTER_ARCHITECTURE.md §5.2): code + status pill on
/// top, the name, then the entity's first list `columns` as "label: value"
/// facts. Per-entity overrides can replace this later.
class RecordCard extends StatelessWidget {
  const RecordCard({
    super.key,
    required this.record,
    required this.entity,
    required this.refs,
    required this.formatter,
    required this.lang,
    required this.onTap,
  });

  final ErpRecord record;
  final EntityDef entity;
  final RefIndex refs;
  final FieldValueFormatter formatter;
  final String lang;
  final VoidCallback onTap;

  /// Up to three non-empty facts from the entity's list columns.
  List<(String label, FieldDisplay value)> _facts() {
    final facts = <(String, FieldDisplay)>[];
    for (final key in entity.columns) {
      if (key == 'name' || facts.length == 3) continue;
      final field = entity.field(key);
      if (field == null) continue;
      final shown = formatter.format(field, record[key], refs);
      if (shown.text == null) continue;
      facts.add((field.label.of(lang), shown));
    }
    return facts;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.text;
    final facts = _facts();

    return GlassCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  record.code,
                  style: text.micro,
                ),
              ),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: StatusChip(
                    label: formatter.catalog.stageLabel(
                      entity.statusSet,
                      record.status,
                      lang,
                    ),
                    tone: StageTones.of(entity.statusSet, record.status),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            record.name,
            style: text.bodyStrong.copyWith(color: c.textPrimary),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (facts.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: 2,
              children: [
                for (final (label, value) in facts)
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: '$label: ', style: text.caption),
                        TextSpan(
                          text: value.text,
                          style: text.caption.copyWith(
                            color: c.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    textDirection: value.ltr ? TextDirection.ltr : null,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
