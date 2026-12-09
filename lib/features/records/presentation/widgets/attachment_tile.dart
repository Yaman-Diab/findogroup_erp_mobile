import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/core/design_system/widgets/app_list_tile.dart';
import 'package:findo_erp/core/format/app_format.dart';
import 'package:findo_erp/features/records/domain/record_attachment.dart';
import 'package:flutter/material.dart';

class AttachmentTile extends StatelessWidget {
  const AttachmentTile({super.key, required this.attachment, this.onTap});

  final RecordAttachment attachment;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final mime = attachment.mime;
    final icon = mime.startsWith('image/')
        ? AppIcons.image
        : mime == 'text/csv'
        ? AppIcons.table
        : AppIcons.file;
    final size = attachment.size;
    final (value, unit) = switch (size) {
      >= 1048576 => (size / 1048576, 'common.record_mb'),
      >= 1024 => (size / 1024, 'common.record_kb'),
      _ => (size, 'common.record_bytes'),
    };
    return AppListTile(
      title: attachment.name,
      subtitle: '${AppFormat.number(value)} ${context.tr(unit)}',
      leadingIcon: icon,
      onTap: onTap,
    );
  }
}
