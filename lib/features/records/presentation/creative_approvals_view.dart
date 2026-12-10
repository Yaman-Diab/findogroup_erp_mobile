import 'package:flutter/material.dart';

import '../../../core/catalog/catalog.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../modules/presentation/page_target.dart';
import 'record_list_pane.dart';

/// "Creative approvals": one tab per request type, each showing only the
/// records waiting for a decision (the entity's `approval.pending` stage).
class CreativeApprovalsView extends StatelessWidget {
  const CreativeApprovalsView({super.key, required this.catalog});

  final Catalog catalog;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final entities = [
      for (final key in approvalEntities)
        if (catalog.entity(key)?.approval != null) catalog.entity(key)!,
    ];
    final c = context.colors;

    return DefaultTabController(
      length: entities.length,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.page,
            ),
            child: TabBar(
              dividerColor: Colors.transparent,
              indicatorColor: c.accentStrong,
              labelColor: c.accentStrong,
              unselectedLabelColor: c.textMuted,
              labelStyle: context.text.label,
              tabs: [for (final e in entities) Tab(text: e.label.of(lang))],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                for (final e in entities)
                  RecordListPane(
                    key: ValueKey('approvals-${e.key}'),
                    entity: e,
                    catalog: catalog,
                    fixedStatuses: [e.approval!.pending],
                    showStageFilter: false,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
