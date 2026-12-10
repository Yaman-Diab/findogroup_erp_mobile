import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/catalog/catalog.dart';
import '../../../core/di/injector.dart';
import '../../../core/events/record_change_bus.dart';
import '../domain/records_repository.dart';
import 'record_list_cubit.dart';
import 'record_list_view.dart';

/// A [RecordListView] with its own [RecordListCubit] (one per open list).
class RecordListPane extends StatelessWidget {
  const RecordListPane({
    super.key,
    required this.entity,
    required this.catalog,
    this.filters = const {},
    this.fixedStatuses,
    this.showStageFilter = true,
  });

  final EntityDef entity;
  final Catalog catalog;
  final Map<String, int> filters;
  final List<int>? fixedStatuses;
  final bool showStageFilter;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RecordListCubit(
        getIt<RecordsRepository>(),
        getIt<RecordChangeBus>(),
        type: entity.key,
        filters: filters,
        fixedStatuses: fixedStatuses,
      ),
      child: RecordListView(
        entity: entity,
        catalog: catalog,
        showStageFilter: showStageFilter,
      ),
    );
  }
}
