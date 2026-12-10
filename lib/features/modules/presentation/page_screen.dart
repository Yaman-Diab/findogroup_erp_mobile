import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/catalog/catalog.dart';
import '../../../core/catalog/catalog_gate.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/state_views.dart';
import '../../records/presentation/creative_approvals_view.dart';
import '../../records/presentation/record_list_pane.dart';
import 'page_target.dart';

/// One catalog page (`/m/:module/:page`): resolves the page's `kind` to a
/// supported screen, or says the page is not available in the app yet.
class PageScreen extends StatelessWidget {
  const PageScreen({super.key, required this.module, required this.page});

  final String module;
  final String page;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    return CatalogGate(
      builder: (context, catalog) {
        final def = catalog.page(module, page);
        if (def == null) {
          return AppScaffold(
            appBar: AppBar(),
            body: EmptyState(
              icon: Icons.search_off_rounded,
              title: 'common.not_found_title'.tr(),
              message: 'common.not_found_message'.tr(),
            ),
          );
        }
        return AppScaffold(
          appBar: AppBar(title: Text(def.label.of(lang))),
          body: _body(catalog, def),
        );
      },
    );
  }

  Widget _body(Catalog catalog, PageDef def) {
    return switch (resolvePage(catalog, def)) {
      ListTarget(:final entityKey, :final filters) => RecordListPane(
          key: ValueKey('$module/$page'),
          entity: catalog.entity(entityKey)!,
          catalog: catalog,
          filters: filters,
        ),
      ApprovalsTarget() => CreativeApprovalsView(catalog: catalog),
      UnavailableTarget() => EmptyState(
          icon: Icons.hourglass_empty_rounded,
          title: 'common.soon_title'.tr(),
          message: 'common.soon_message'.tr(),
        ),
    };
  }
}
