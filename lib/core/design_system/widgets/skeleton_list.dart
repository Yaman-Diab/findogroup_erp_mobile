import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/skeleton_box.dart';
import 'package:flutter/widgets.dart';

class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 3});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: List.generate(
        count,
        (_) => const SkeletonBox(height: AppSpacing.skeletonRow),
      ),
    );
  }
}
