import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../errors/failure.dart';
import 'catalog.dart';
import 'catalog_repository.dart';

class CatalogState extends Equatable {
  const CatalogState({this.catalog, this.loading = false, this.failure});

  final Catalog? catalog;
  final bool loading;
  final Failure? failure;

  @override
  List<Object?> get props => [catalog, loading, failure];
}

/// App-scope holder of the catalog (FLUTTER_ARCHITECTURE.md §5.1). Loaded
/// after sign-in; cleared on sign-out because the payload is per account.
class CatalogCubit extends Cubit<CatalogState> {
  CatalogCubit(this._repository) : super(const CatalogState());

  final CatalogRepository _repository;

  Future<void> load() async {
    emit(CatalogState(catalog: state.catalog, loading: true));
    try {
      final catalog = await _repository.load();
      emit(CatalogState(catalog: catalog));
    } on Failure catch (f) {
      emit(CatalogState(catalog: state.catalog, failure: f));
    }
  }

  void clear() => emit(const CatalogState());
}
