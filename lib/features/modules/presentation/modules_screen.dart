import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/catalog/catalog.dart';
import '../../../core/catalog/catalog_gate.dart';
import '../../../core/config/mobile_scope.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_avatar.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/motion.dart';
import '../../auth/presentation/session_cubit.dart';
import 'module_icons.dart';

/// Home: greeting + the modules the app opens (`MobileScope`).
class ModulesScreen extends StatelessWidget {
  const ModulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final session = context.watch<SessionCubit>().state;
    final user = session is SessionSignedIn ? session.user : null;
    final text = context.text;

    return AppScaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.page,
                AppSpacing.md,
                AppSpacing.page,
                AppSpacing.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'modules.greeting'.tr(
                            namedArgs: {'name': user?.firstName ?? ''},
                          ),
                          style: text.headline,
                        ),
                        const SizedBox(height: 2),
                        Text('modules.subtitle'.tr(), style: text.bodySmall),
                      ],
                    ),
                  ),
                  if (user != null)
                    InkResponse(
                      onTap: () => context.push('/account'),
                      radius: 28,
                      child: Semantics(
                        button: true,
                        label: 'account.title'.tr(),
                        child: AppAvatar(name: user.name, size: 44),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: CatalogGate(
                builder: (context, catalog) =>
                    _ModuleGrid(catalog: catalog, lang: lang),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModuleGrid extends StatelessWidget {
  const _ModuleGrid({required this.catalog, required this.lang});

  final Catalog catalog;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final modules = [
      for (final key in MobileScope.modules)
        if (catalog.module(key) != null) catalog.module(key)!,
    ];
    return GridView.builder(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.page,
        0,
        AppSpacing.page,
        AppSpacing.xl,
      ),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.cardGap,
        crossAxisSpacing: AppSpacing.cardGap,
        childAspectRatio: 1.1,
      ),
      itemCount: modules.length,
      itemBuilder: (context, i) {
        final module = modules[i];
        final c = context.colors;
        return RiseIn(
          index: i,
          child: GlassCard(
            onTap: () => context.push('/m/${module.key}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: c.accentSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    ModuleIcons.forModule(module.key),
                    color: c.accentStrong,
                  ),
                ),
                const Spacer(),
                Text(
                  module.label.of(lang),
                  style: context.text.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'modules.pages_count'.tr(
                    namedArgs: {'count': '${module.pages.length}'},
                  ),
                  style: context.text.caption,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
