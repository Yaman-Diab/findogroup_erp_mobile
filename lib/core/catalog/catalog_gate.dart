import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../widgets/state_views.dart';
import 'catalog.dart';
import 'catalog_cubit.dart';

/// Builds [builder] once the catalog is available; shows a skeleton while it
/// loads and the server message with a retry when it fails.
class CatalogGate extends StatelessWidget {
  const CatalogGate({super.key, required this.builder});

  final Widget Function(BuildContext context, Catalog catalog) builder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CatalogCubit, CatalogState>(
      builder: (context, state) {
        final catalog = state.catalog;
        if (catalog != null) return builder(context, catalog);
        if (state.failure != null) {
          return ErrorState(
            message: state.failure!.message,
            retryLabel: 'common.retry'.tr(),
            onRetry: context.read<CatalogCubit>().load,
          );
        }
        return const SkeletonCardList();
      },
    );
  }
}
