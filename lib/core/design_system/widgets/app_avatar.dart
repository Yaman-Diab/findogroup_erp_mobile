import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:flutter/material.dart';

class AppAvatar extends StatelessWidget {
  const AppAvatar({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty);
    final initials = parts
        .take(2)
        .map((part) => String.fromCharCode(part.runes.first))
        .join()
        .toUpperCase();
    return Semantics(
      image: true,
      label: name,
      excludeSemantics: true,
      child: CircleAvatar(
        radius: AppSpacing.xl,
        backgroundColor: AppColors.harborSoft,
        foregroundColor: context.colors.accentStrong,
        child: initials.isEmpty
            ? const Icon(AppIcons.person)
            : Text(initials, maxLines: 1, overflow: TextOverflow.clip),
      ),
    );
  }
}
