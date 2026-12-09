import 'package:findo_erp/features/records/data/mock_session.dart';
import 'package:findo_erp/features/records/domain/abilities.dart';
import 'package:findo_erp/features/records/domain/entity_config.dart';
import 'package:findo_erp/features/records/domain/record_dto.dart';

Abilities recordAbilities(
  EntityConfig entity,
  MockSession actor,
  RecordDto record,
) {
  if (entity.pickerOnly) {
    return const Abilities();
  }
  final edit = actor.allows(entity, RecordAction.edit, record);
  final approve =
      entity.hasApproval &&
      record.status == 1 &&
      actor.allows(entity, RecordAction.approve, record);

  return Abilities(
    edit: edit,
    delete: actor.allows(entity, RecordAction.delete, record),
    approve: approve,
    comment: edit,
    transitions: List.unmodifiable([
      for (final stage in entity.stages)
        if (_canMove(
          entity,
          record.status,
          stage.index,
          edit: edit,
          approve: approve,
        ))
          stage.index,
    ]),
  );
}

bool _canMove(
  EntityConfig entity,
  int from,
  int to, {
  required bool edit,
  required bool approve,
}) {
  if (from == to) {
    return false;
  }
  if (entity.hasApproval) {
    return switch ((from, to)) {
      (0, 1) || (3, 0) => edit,
      (1, 2) || (1, 3) => approve,
      _ => false,
    };
  }
  if (!edit) {
    return false;
  }
  if (!entity.isPipeline) {
    return true;
  }
  return (from - to).abs() == 1 || to == 5 || to == 6;
}
