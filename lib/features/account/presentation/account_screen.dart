import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/locale_holder.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/reduce_motion_cubit.dart';
import '../../../core/theme/theme_mode_cubit.dart';
import '../../../core/widgets/app_avatar.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/segmented_pill.dart';
import '../../auth/presentation/session_cubit.dart';

/// Profile, language, appearance and sign-out.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  Future<void> _confirmSignOut(BuildContext context) async {
    final session = context.read<SessionCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('account.sign_out_title'.tr()),
        content: Text('account.sign_out_message'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text('common.cancel'.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text('account.sign_out'.tr()),
          ),
        ],
      ),
    );
    if (confirmed == true) await session.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final state = context.watch<SessionCubit>().state;
    final user = state is SessionSignedIn ? state.user : null;
    final themeMode = context.watch<ThemeModeCubit>().state;
    final reduceMotion = context.watch<ReduceMotionCubit>().state;
    final code = context.locale.languageCode;

    return AppScaffold(
      appBar: AppBar(title: Text('account.title'.tr())),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.page,
          AppSpacing.xs,
          AppSpacing.page,
          AppSpacing.xl,
        ),
        children: [
          if (user != null)
            GlassCard(
              child: Row(
                children: [
                  AppAvatar(name: user.name, size: 56),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name, style: text.subtitle),
                        Text(user.roleLabel, style: text.bodySmall),
                        if (user.employee?.department != null)
                          Text(user.employee!.department!, style: text.caption),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(user.email, style: text.caption),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.cardGap),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('settings.language'.tr(), style: text.label),
                const SizedBox(height: AppSpacing.xs),
                SegmentedPill<String>(
                  values: const ['ar', 'en'],
                  selected: code,
                  labelOf: (value) => value == 'ar'
                      ? 'settings.arabic'.tr()
                      : 'settings.english'.tr(),
                  onSelected: (value) => _setLanguage(context, value),
                ),
                const SizedBox(height: AppSpacing.md),
                Text('settings.theme'.tr(), style: text.label),
                const SizedBox(height: AppSpacing.xs),
                SegmentedPill<ThemeMode>(
                  values: ThemeMode.values,
                  selected: themeMode,
                  labelOf: (mode) => switch (mode) {
                    ThemeMode.system => 'settings.theme_system'.tr(),
                    ThemeMode.light => 'settings.theme_light'.tr(),
                    ThemeMode.dark => 'settings.theme_dark'.tr(),
                  },
                  onSelected: context.read<ThemeModeCubit>().set,
                ),
                const SizedBox(height: AppSpacing.xs),
                Material(
                  type: MaterialType.transparency,
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'settings.reduce_motion'.tr(),
                      style: text.label,
                    ),
                    subtitle: Text(
                      'settings.reduce_motion_hint'.tr(),
                      style: text.caption,
                    ),
                    value: reduceMotion,
                    onChanged: context.read<ReduceMotionCubit>().set,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'account.sign_out'.tr(),
            kind: AppButtonKind.secondary,
            icon: Icons.logout_rounded,
            onPressed: () => _confirmSignOut(context),
          ),
        ],
      ),
    );
  }

  Future<void> _setLanguage(BuildContext context, String code) async {
    LocaleHolder.code = code;
    await context.setLocale(Locale(code));
  }
}
