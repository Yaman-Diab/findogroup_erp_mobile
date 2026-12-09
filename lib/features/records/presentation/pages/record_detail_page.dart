import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/clock/clock.dart';
import 'package:findo_erp/core/design_system/widgets/error_state.dart';
import 'package:findo_erp/features/records/domain/entity_config.dart';
import 'package:findo_erp/features/records/domain/entity_registry.dart';
import 'package:findo_erp/features/records/presentation/cubit/record_detail_cubit.dart';
import 'package:findo_erp/features/records/presentation/record_paths.dart';
import 'package:findo_erp/features/records/presentation/widgets/record_detail_view.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

typedef RecordDetailFactory = RecordDetailCubit Function(
  EntityConfig config,
  String id,
);

class RecordDetailPage extends StatelessWidget {
  const RecordDetailPage({
    super.key,
    required this.entityKey,
    required this.id,
  });

  final String entityKey;
  final String id;

  @override
  Widget build(BuildContext context) {
    final config = context.read<EntityRegistry>()[entityKey];
    if (config == null || config.pickerOnly) {
      return Center(
        child: ErrorState(title: context.tr('common.error_not_found')),
      );
    }

    return BlocProvider<RecordDetailCubit>(
      key: ValueKey((entityKey, id)),
      create: (context) {
        final cubit = context.read<RecordDetailFactory>()(config, id);
        unawaited(cubit.load());
        return cubit;
      },
      child: RecordDetailView(
        config: config,
        today: context.read<Clock>().now(),
        onOpenRecord: (entity, recordId) =>
            unawaited(context.push<void>(recordDetailPath(entity, recordId))),
        onEdit: () =>
            unawaited(context.push<void>(recordEditPath(entityKey, id))),
        onDeleted: () => context.go(recordListPath(entityKey)),
        onBackToList: () => context.go(recordListPath(entityKey)),
      ),
    );
  }
}
