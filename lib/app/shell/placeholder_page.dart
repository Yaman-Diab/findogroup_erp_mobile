import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/app/shell/module_registry.dart';
import 'package:findo_erp/core/design_system/widgets/empty_state.dart';
import 'package:flutter/widgets.dart';

class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({super.key, required this.item});

  final ModuleItemDef item;

  @override
  Widget build(BuildContext context) {
    return Center(child: EmptyState(title: context.tr(item.labelKey)));
  }
}

/// A screen that is routed but not built yet.
class ComingSoonPage extends StatelessWidget {
  const ComingSoonPage({super.key, required this.titleKey});

  final String titleKey;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: EmptyState(
        title: context.tr(titleKey),
        message: context.tr('common.coming_soon'),
      ),
    );
  }
}
