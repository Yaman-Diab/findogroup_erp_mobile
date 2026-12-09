import 'package:bloc_test/bloc_test.dart';
import 'package:findo_erp/app/shell/module_registry.dart';
import 'package:findo_erp/app/shell/sidebar/sidebar_cubit.dart';

void main() {
  final firstKey = moduleRegistry.first.key;
  final secondKey = moduleRegistry[1].key;

  blocTest<SidebarCubit, SidebarState>(
    'opens the active module, switches modules, then collapses the open module',
    build: SidebarCubit.new,
    act: (cubit) => cubit
      ..showActiveModule(firstKey)
      ..toggleModule(secondKey)
      ..toggleModule(secondKey),
    expect: () => [
      SidebarState(expandedModuleKey: firstKey),
      SidebarState(expandedModuleKey: secondKey),
      const SidebarState(),
    ],
  );
}
