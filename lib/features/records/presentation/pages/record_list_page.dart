import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/clock/clock.dart';
import 'package:findo_erp/core/design_system/widgets/error_state.dart';
import 'package:findo_erp/features/records/domain/entity_config.dart';
import 'package:findo_erp/features/records/domain/entity_registry.dart';
import 'package:findo_erp/features/records/domain/record_dto.dart';
import 'package:findo_erp/features/records/domain/record_query.dart';
import 'package:findo_erp/features/records/presentation/cubit/record_list_cubit.dart';
import 'package:findo_erp/features/records/presentation/record_paths.dart';
import 'package:findo_erp/features/records/presentation/widgets/record_list_view.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

typedef RecordListFactory = RecordListCubit Function(EntityConfig, RecordQuery);

class RecordListPage extends StatelessWidget {
  const RecordListPage({
    super.key,
    required this.entityKey,
    this.query = const RecordQuery(),
    this.onRecord,
    this.onCreate,
  });

  final String entityKey;
  final RecordQuery query;
  final ValueChanged<RecordDto>? onRecord;
  final VoidCallback? onCreate;

  @override
  Widget build(BuildContext context) {
    final config = context.read<EntityRegistry>()[entityKey];
    if (config == null || config.pickerOnly) {
      return Center(
        child: ErrorState(title: context.tr('common.error_not_found')),
      );
    }

    return BlocProvider<RecordListCubit>(
      key: ValueKey((entityKey, query)),
      create: (context) {
        final cubit = context.read<RecordListFactory>()(config, query);
        unawaited(cubit.load());
        return cubit;
      },
      child: RecordListView(
        config: config,
        today: context.read<Clock>().now(),
        onRecord:
            onRecord ??
            (record) => unawaited(
              context.push<void>(recordDetailPath(entityKey, record.id)),
            ),
        onCreate: onCreate,
      ),
    );
  }
}
