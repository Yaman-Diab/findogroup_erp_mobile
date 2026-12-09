import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_motion.dart';
import 'package:findo_erp/core/design_system/tokens/app_radius.dart';
import 'package:flutter/widgets.dart';

class SkeletonBox extends StatefulWidget {
  const SkeletonBox({super.key, required this.height, this.width});

  final double height;
  final double? width;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.pulse,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.tr('common.loading'),
      child: FadeTransition(
        opacity: Tween<double>(begin: 0.45, end: 1).animate(_controller),
        child: SizedBox(
          width: widget.width ?? double.infinity,
          height: widget.height,
          child: const DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.lineStrong,
              borderRadius: AppRadius.base,
            ),
          ),
        ),
      ),
    );
  }
}
