import 'package:findo_erp/core/design_system/tokens/stage_tone.dart';
import 'package:findo_erp/features/records/domain/field_def.dart';
import 'package:flutter/widgets.dart';

final class StageDef {
  const StageDef(this.index, this.labelAr, this.labelEn, this.tone);

  final int index;
  final String labelAr;
  final String labelEn;
  final StageTone tone;
}

final class EntityConfig {
  const EntityConfig({
    required this.key,
    required this.labelKey,
    required this.icon,
    required this.stages,
    required this.fields,
    this.requiredOnCreate = const ['name'],
    this.cardFields = const [],
    this.ownerField,
    this.dateField = 'created_at',
    this.hasApproval = false,
    this.supportsKanban = false,
    this.isPipeline = false,
    this.pickerOnly = false,
    this.relatedEntities = const [],
  }) : assert(cardFields.length <= 3);

  final String key;
  final String labelKey;
  final IconData icon;
  final List<StageDef> stages;
  final List<FieldDef> fields;
  final List<String> requiredOnCreate;
  final List<String> cardFields;
  final String? ownerField;
  final String dateField;
  final bool hasApproval;
  final bool supportsKanban;
  final bool isPipeline;
  final bool pickerOnly;
  final List<String> relatedEntities;

  FieldDef? field(String fieldKey) {
    for (final field in fields) {
      if (field.key == fieldKey) return field;
    }
    return null;
  }

  StageDef? stage(int index) {
    for (final stage in stages) {
      if (stage.index == index) return stage;
    }
    return null;
  }

  String stageKey(int index) => 'stage.$key.$index';
}
