import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/app/shell/module_registry.dart';
import 'package:findo_erp/app/shell/more/more_footer.dart';
import 'package:findo_erp/app/shell/more/more_item_tile.dart';
import 'package:findo_erp/app/shell/nav_badges_cubit.dart';
import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The "More" tab: every module and its pages, then language and version.
/// It replaces the old sidebar drawer (the app has no drawer).
class MorePage extends StatefulWidget {
  const MorePage({super.key, required this.version});

  final String version;

  @override
  State<MorePage> createState() => _MorePageState();
}

class _MorePageState extends State<MorePage> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<NavBadgesCubit>().refresh());
  }

  @override
  Widget build(BuildContext context) {
    final counts = context.select((NavBadgesCubit cubit) => cubit.state.counts);
    return ListView(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg + context.bottomInset,
      ),
      children: [
        for (final module in moduleRegistry) ...[
          SectionHeader(title: context.tr(module.labelKey)),
          const SizedBox(height: AppSpacing.xs),
          for (final item in module.items)
            MoreItemTile(
              item: item,
              badge: counts.forKey(item.badgeKey),
              onTap: () => context.go(item.path),
            ),
          const SizedBox(height: AppSpacing.lg),
        ],
        MoreFooter(version: widget.version),
      ],
    );
  }
}
