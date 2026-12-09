import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/core/design_system/widgets/app_list_tile.dart';
import 'package:flutter/material.dart';

class TimeField extends StatelessWidget {
  const TimeField({super.key, required this.label, this.value, this.onChanged});

  final String label;
  final TimeOfDay? value;
  final ValueChanged<TimeOfDay>? onChanged;

  static String format(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final time = value;
    return AppListTile(
      title: label,
      subtitle: time == null
          ? context.tr('common.record_choose')
          : format(time),
      leadingIcon: AppIcons.time,
      onTap: onChanged == null
          ? null
          : () async {
              final chosen = await showTimePicker(
                context: context,
                initialTime: time ?? const TimeOfDay(hour: 9, minute: 0),
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(alwaysUse24HourFormat: true),
                  child: child!,
                ),
              );
              if (context.mounted && chosen != null) onChanged?.call(chosen);
            },
    );
  }
}
