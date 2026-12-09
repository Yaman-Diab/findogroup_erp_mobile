import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/app_bottom_sheet.dart';
import 'package:findo_erp/core/design_system/widgets/app_list_tile.dart';
import 'package:findo_erp/core/design_system/widgets/empty_state.dart';
import 'package:findo_erp/core/design_system/widgets/section_header.dart';
import 'package:findo_erp/features/records/domain/abilities.dart';
import 'package:findo_erp/features/records/domain/entity_config.dart';
import 'package:flutter/material.dart';

class StageTransitionSheet extends StatelessWidget {
  const StageTransitionSheet({
    super.key,
    required this.config,
    required this.abilities,
  });

  final EntityConfig config;
  final Abilities abilities;

  static Future<int?> show(
    BuildContext context, {
    required EntityConfig config,
    required Abilities abilities,
  }) {
    return showAppBottomSheet<int>(
      context,
      builder: (_) =>
          StageTransitionSheet(config: config, abilities: abilities),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allowed = config.stages.where(
      (stage) => abilities.transitions.contains(stage.index),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        SectionHeader(title: context.tr('common.record_move')),
        if (allowed.isEmpty)
          EmptyState(title: context.tr('common.empty_generic')),
        for (final stage in allowed)
          AppListTile(
            title: context.tr(config.stageKey(stage.index)),
            onTap: () => Navigator.of(context).pop(stage.index),
          ),
      ],
    );
  }
}
