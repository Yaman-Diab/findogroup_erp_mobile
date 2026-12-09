import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/app_bottom_sheet.dart';
import 'package:findo_erp/core/design_system/widgets/app_button.dart';
import 'package:findo_erp/core/design_system/widgets/section_header.dart';
import 'package:findo_erp/features/records/domain/record_attachment.dart';
import 'package:findo_erp/features/records/presentation/widgets/attachment_tile.dart';
import 'package:flutter/material.dart';

class AttachmentPicker extends StatelessWidget {
  const AttachmentPicker({super.key, this.value, this.onChanged});

  final RecordAttachment? value;
  final ValueChanged<RecordAttachment?>? onChanged;

  static const samples = [
    RecordAttachment(
      id: '01KD00000000000000000000F1',
      name: 'scope-summary.pdf',
      size: 64192,
      mime: 'application/pdf',
    ),
    RecordAttachment(
      id: '01KD00000000000000000000F2',
      name: 'task-breakdown.csv',
      size: 12983,
      mime: 'text/csv',
    ),
    RecordAttachment(
      id: '01KD00000000000000000000F3',
      name: 'wireframe.png',
      size: 320800,
      mime: 'image/png',
      image: true,
    ),
  ];

  Future<void> _pick(BuildContext context) async {
    final chosen = await showAppBottomSheet<RecordAttachment>(
      context,
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          SectionHeader(title: context.tr('common.record_attach')),
          for (final sample in samples)
            AttachmentTile(
              attachment: sample,
              onTap: () => Navigator.of(context).pop(sample),
            ),
        ],
      ),
    );
    if (context.mounted && chosen != null) onChanged?.call(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final selected = value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        if (selected != null) AttachmentTile(attachment: selected),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            AppButton(
              label: context.tr('common.record_attach'),
              leadingIcon: AppIcons.file,
              size: AppButtonSize.small,
              onPressed: onChanged == null ? null : () => _pick(context),
            ),
            if (selected != null && onChanged != null)
              AppButton(
                label: context.tr('common.record_clear_selection'),
                onPressed: () => onChanged!(null),
                tone: AppButtonTone.ghost,
                size: AppButtonSize.small,
              ),
          ],
        ),
      ],
    );
  }
}
