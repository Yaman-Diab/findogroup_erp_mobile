import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/clock/clock.dart';
import 'package:findo_erp/core/design_system/widgets/error_state.dart';
import 'package:findo_erp/features/records/domain/entity_config.dart';
import 'package:findo_erp/features/records/domain/entity_registry.dart';
import 'package:findo_erp/features/records/presentation/cubit/record_form_cubit.dart';
import 'package:findo_erp/features/records/presentation/record_paths.dart';
import 'package:findo_erp/features/records/presentation/widgets/record_form_view.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

typedef RecordFormFactory = RecordFormCubit Function(
  EntityConfig config,
  String? id,
  Map<String, Object?> prefill,
);

class RecordFormPage extends StatelessWidget {
  const RecordFormPage({
    super.key,
    required this.entityKey,
    this.id,
    this.prefill = const {},
  });

  final String entityKey;
  final String? id;
  final Map<String, Object?> prefill;

  @override
  Widget build(BuildContext context) {
    final config = context.read<EntityRegistry>()[entityKey];
    if (config == null || config.pickerOnly) {
      return Center(
        child: ErrorState(title: context.tr('common.error_not_found')),
      );
    }

    return BlocProvider<RecordFormCubit>(
      key: ValueKey((entityKey, id)),
      create: (context) {
        final cubit = context.read<RecordFormFactory>()(config, id, prefill);
        unawaited(cubit.load());
        return cubit;
      },
      child: RecordFormView(
        config: config,
        today: context.read<Clock>().now(),
        onSaved: (savedId) => context.go(recordDetailPath(entityKey, savedId)),
        onClose: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go(recordListPath(entityKey));
          }
        },
      ),
    );
  }
}
