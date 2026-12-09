import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:flutter/material.dart';

typedef KeyValueRow = ({String label, Widget value});

class KeyValueRows extends StatelessWidget {
  const KeyValueRows({super.key, required this.rows});

  final List<KeyValueRow> rows;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, row) in rows.indexed) ...[
        if (index > 0) const Divider(),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            vertical: AppSpacing.xxs,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [
              Expanded(child: Text(row.label, style: context.texts.bodySmall)),
              Expanded(flex: 2, child: row.value),
            ],
          ),
        ),
      ],
    ],
  );
}
