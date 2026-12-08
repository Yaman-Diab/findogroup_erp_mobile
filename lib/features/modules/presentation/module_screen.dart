import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/catalog/catalog.dart';
import '../../../core/catalog/catalog_gate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/state_views.dart';
import 'module_icons.dart';
import 'page_target.dart';

/// The pages of one module (`/m/:module`).
class ModuleScreen extends StatelessWidget {
  const ModuleScreen({super.key, required this.module});

  final String module;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    return CatalogGate(
      builder: (context, catalog) {
        final def = catalog.module(module);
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
          body: ListView.separated(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.page,
              AppSpacing.xs,
              AppSpacing.page,
              AppSpacing.xl,
            ),
            itemCount: def.pages.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppSpacing.cardGap),
            itemBuilder: (context, i) => _PageTile(
              module: def.key,
              page: def.pages[i],
              catalog: catalog,
              lang: lang,
            ),
          ),
        );
      },
    );
  }
}

class _PageTile extends StatelessWidget {
  const _PageTile({
    required this.module,
    required this.page,
    required this.catalog,
    required this.lang,
  });

  final String module;
  final PageDef page;
  final Catalog catalog;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.text;
    final available = resolvePage(catalog, page) is! UnavailableTarget;

    return Opacity(
      opacity: available ? 1 : 0.62,
      child: GlassCard(
        onTap: () => context.push('/m/$module/${page.key}'),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: c.accentSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                ModuleIcons.forPage(page.kind),
                size: 20,
                color: c.accentStrong,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(page.label.of(lang), style: text.bodyStrong),
                  if (!available)
                    Text('common.soon_title'.tr(), style: text.caption),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: c.textMuted,
              textDirection: Directionality.of(context),
            ),
          ],
        ),
      ),
    );
  }
}
