import 'package:equatable/equatable.dart';
import 'package:findo_erp/core/state/load_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class SidebarState extends Equatable {
  const SidebarState({this.expandedModuleKey, this.status = LoadStatus.ready});

  final String? expandedModuleKey;
  final LoadStatus status;

  SidebarState copyWith({
    String? expandedModuleKey,
    bool collapse = false,
    LoadStatus? status,
  }) {
    return SidebarState(
      expandedModuleKey: collapse
          ? null
          : expandedModuleKey ?? this.expandedModuleKey,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [expandedModuleKey, status];
}

final class SidebarCubit extends Cubit<SidebarState> {
  SidebarCubit() : super(const SidebarState());

  void showActiveModule(String? moduleKey) {
    emit(
      state.copyWith(expandedModuleKey: moduleKey, collapse: moduleKey == null),
    );
  }

  void toggleModule(String moduleKey) {
    if (state.expandedModuleKey == moduleKey) {
      showActiveModule(null);
    } else {
      showActiveModule(moduleKey);
    }
  }
}
