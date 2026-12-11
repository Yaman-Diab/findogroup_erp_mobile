import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:flutter/material.dart';

class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions = const [],
    this.padding = defaultPadding,
  });

  static const defaultPadding = EdgeInsetsDirectional.fromSTEB(
    AppSpacing.lg,
    AppSpacing.sm,
    AppSpacing.lg,
    AppSpacing.lg,
  );

  /// Inside a page that already pads its sides, pass [EdgeInsetsDirectional]
  /// with zero start and end.
  final EdgeInsetsGeometry padding;

  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(title, style: context.texts.headlineLarge),
                ),
                if (subtitle != null)
                  Text(subtitle!, style: context.texts.bodySmall),
              ],
            ),
          ),
          if (actions.isNotEmpty)
            Flexible(
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: AppSpacing.xs,
                children: actions,
              ),
            ),
        ],
      ),
    );
  }
}
