import 'package:findo_erp/features/records/domain/entity_config.dart';
import 'package:findo_erp/features/records/domain/record_dto.dart';

enum MockRole { pm, salesManager, developer }

enum RecordAction { view, create, edit, delete, approve, export }

enum PermissionScope { all, own }

final class MockSession {
  const MockSession({
    required this.employeeId,
    required this.role,
    required this.permissions,
  });

  static const pmId = '01KD0000000000000000000001';
  static const salesManagerId = '01KD0000000000000000000002';
  static const developerId = '01KD0000000000000000000003';

  final String employeeId;
  final MockRole role;
  final Map<String, Map<RecordAction, PermissionScope>> permissions;

  static const _all = {
    RecordAction.view: PermissionScope.all,
    RecordAction.create: PermissionScope.all,
    RecordAction.edit: PermissionScope.all,
    RecordAction.delete: PermissionScope.all,
    RecordAction.approve: PermissionScope.all,
    RecordAction.export: PermissionScope.all,
  };
  static const _own = {
    RecordAction.view: PermissionScope.own,
    RecordAction.create: PermissionScope.own,
    RecordAction.edit: PermissionScope.own,
    RecordAction.delete: PermissionScope.own,
  };
  static const _read = {RecordAction.view: PermissionScope.all};

  // ASSUMPTION(api): Local presets approximate representative roles.
  static const pm = MockSession(
    employeeId: pmId,
    role: MockRole.pm,
    permissions: {'*': _all},
  );
  static const salesManager = MockSession(
    employeeId: salesManagerId,
    role: MockRole.salesManager,
    permissions: {
      '*': _read,
      'leads': _all,
      'contacts': _all,
      'deals': _all,
      'proposals': _all,
      'activities': _all,
      'services': _all,
      'clients': _all,
      'renewals': _all,
      'notifications': _own,
      'tasks': _own,
      'files': _own,
    },
  );
  static const developer = MockSession(
    employeeId: developerId,
    role: MockRole.developer,
    permissions: {
      '*': _read,
      'tasks': _own,
      'notifications': _own,
      'files': _own,
      'timesheets': _own,
    },
  );

  static MockSession forRole(MockRole role) => switch (role) {
    MockRole.pm => pm,
    MockRole.salesManager => salesManager,
    MockRole.developer => developer,
  };

  PermissionScope? scope(String entityKey, RecordAction action) =>
      (permissions[entityKey] ?? permissions['*'])?[action];

  bool owns(EntityConfig entity, RecordDto record) {
    final ownerField = entity.ownerField;
    final explicitOwner = ownerField == null ? null : record.text(ownerField);
    final owner = explicitOwner == null || explicitOwner.isEmpty
        ? record.text('created_by')
        : explicitOwner;
    return owner == employeeId;
  }

  bool allows(EntityConfig entity, RecordAction action, RecordDto record) =>
      switch (scope(entity.key, action)) {
        PermissionScope.all => true,
        PermissionScope.own => owns(entity, record),
        null => false,
      };
}
