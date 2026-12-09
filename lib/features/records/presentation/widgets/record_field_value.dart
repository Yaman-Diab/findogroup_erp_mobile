import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/app_progress_bar.dart';
import 'package:findo_erp/core/format/app_format.dart';
import 'package:findo_erp/features/records/domain/entity_config.dart';
import 'package:findo_erp/features/records/domain/field_def.dart';
import 'package:findo_erp/features/records/domain/record_dto.dart';
import 'package:findo_erp/features/records/domain/record_response.dart';
import 'package:flutter/material.dart';

class RecordFieldValue extends StatelessWidget {
  const RecordFieldValue({
    super.key,
    required this.config,
    required this.field,
    required this.record,
    required this.refs,
    this.today,
  });

  final EntityConfig config;
  final FieldDef field;
  final RecordDto record;
  final RecordRefs refs;
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    final value = record[field.key];
    if (value == null || value == '') {
      return Text(
        context.tr('common.record_unspecified'),
        style: context.texts.bodySmall,
      );
    }
    final label = _label(context, value);
    final percentage = record.number(field.key);
    if (field.type == FieldType.percent && percentage != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xxs,
        children: [
          Text(label, style: context.texts.bodyMedium),
          AppProgressBar(
            value: percentage / 100,
            label: context.tr(field.labelKey(config.key)),
          ),
        ],
      );
    }
    return Text(
      label,
      style: context.texts.bodyMedium,
      textDirection: switch (field.type) {
        FieldType.email ||
        FieldType.link ||
        FieldType.phone => TextDirection.ltr,
        _ => null,
      },
    );
  }

  String _label(BuildContext context, Object value) {
    switch (field.type) {
      case FieldType.relation:
        final reference = refs[field.entityKey]?[value];
        if (reference == null || reference.deleted) {
          return context.tr('common.record_reference_unavailable');
        }
        return reference.name;
      case FieldType.enumChoice:
        final option = record.integer(field.key);
        if (option != null &&
            field.choices.any((choice) => choice.value == option)) {
          return context.tr(field.choiceKey(config.key, option));
        }
        return context.tr('common.record_unspecified');
      case FieldType.money:
        final amount = record.number(field.key);
        return amount == null
            ? value.toString()
            : AppFormat.money(
                amount,
                symbol: context.tr('common.currency_symbol'),
              );
      case FieldType.percent:
        final percentage = record.number(field.key);
        return percentage == null
            ? value.toString()
            : AppFormat.percent(percentage);
      case FieldType.number:
        final number = record.number(field.key);
        return number == null ? value.toString() : AppFormat.number(number);
      case FieldType.date:
        final date = record.date(field.key);
        if (date == null) return value.toString();
        if (field.key == 'due' && today != null) {
          return AppFormat.relativeDue(context, date, today!);
        }
        return AppFormat.date(date);
      case FieldType.file:
        final name = value is Map<String, Object?> ? value['name'] : null;
        if (name is String) return name;
        return context.tr('common.record_attachment');
      case FieldType.lineItems:
        return context.plural(
          'common.item_count',
          record.objects(field.key).length,
        );
      default:
        return value.toString();
    }
  }
}
