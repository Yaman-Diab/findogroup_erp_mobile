import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/core/design_system/widgets/app_list_tile.dart';
import 'package:findo_erp/core/format/app_format.dart';
import 'package:flutter/material.dart';

class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.today,
    this.value,
    this.onChanged,
  });

  final String label;
  final DateTime today;
  final DateTime? value;
  final ValueChanged<DateTime>? onChanged;

  @override
  Widget build(BuildContext context) {
    final date = value;
    return AppListTile(
      title: label,
      subtitle: date == null
          ? context.tr('common.record_choose')
          : AppFormat.date(date),
      leadingIcon: AppIcons.calendar,
      onTap: onChanged == null
          ? null
          : () async {
              final initial = date ?? today;
              final chosen = await showDatePicker(
                context: context,
                initialDate: initial,
                currentDate: today,
                firstDate: DateTime(initial.year - 50),
                lastDate: DateTime(initial.year + 50, 12, 31),
              );
              if (context.mounted && chosen != null) onChanged?.call(chosen);
            },
    );
  }
}
