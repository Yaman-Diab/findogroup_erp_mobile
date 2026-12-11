import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/app/shell/nav_badges_cubit.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/app_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The bar above every signed-in page (prototype `topBar()`): an optional
/// back button and the Findo logo at the start; search and notifications at
/// the end. The notifications button carries a dot while unread ones exist.
class AppTopBar extends StatefulWidget {
  const AppTopBar({
    super.key,
    this.onBack,
    required this.onSearch,
    required this.onNotifications,
  });

  static const logoAsset = 'assets/brand/findo_logo.png';
  static const notificationsDotKey = ValueKey('top-bar-notifications-dot');

  /// `null` hides the back button (tab roots).
  final VoidCallback? onBack;
  final VoidCallback onSearch;
  final VoidCallback onNotifications;

  @override
  State<AppTopBar> createState() => _AppTopBarState();
}

class _AppTopBarState extends State<AppTopBar> {
  /// Logo width in the prototype's top bar (`.top .logo-art`).
  static const _logoWidth = 109.0;

  @override
  void initState() {
    super.initState();
    unawaited(context.read<NavBadgesCubit>().refresh());
  }

  @override
  Widget build(BuildContext context) {
    final unread = context.select(
      (NavBadgesCubit cubit) => cubit.state.counts.notifications,
    );
    final onBack = widget.onBack;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Row(
        spacing: AppSpacing.xs,
        children: [
          if (onBack != null)
            AppIconButton(
              icon: AppIcons.back,
              tooltip: context.tr('common.back'),
              onPressed: onBack,
            ),
          Semantics(
            image: true,
            label: context.tr('common.app_title'),
            excludeSemantics: true,
            child: Image.asset(AppTopBar.logoAsset, width: _logoWidth),
          ),
          const Spacer(),
          AppIconButton(
            icon: AppIcons.search,
            tooltip: context.tr('common.search'),
            onPressed: widget.onSearch,
          ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              AppIconButton(
                icon: AppIcons.notifications,
                tooltip: context.tr('nav.workspace.notifications'),
                onPressed: widget.onNotifications,
              ),
              if (unread > 0)
                const PositionedDirectional(
                  top: AppSpacing.sm,
                  end: AppSpacing.sm,
                  child: _Dot(key: AppTopBar.notificationsDotKey),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSpacing.sm,
      height: AppSpacing.sm,
      decoration: BoxDecoration(
        color: AppColors.ember,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.onAccent, width: 1.5),
      ),
    );
  }
}
