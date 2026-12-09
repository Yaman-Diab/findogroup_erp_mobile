import 'package:findo_erp/features/records/domain/entity_config.dart';

final class EntityRegistry {
  const EntityRegistry(this.entities);

  final List<EntityConfig> entities;

  EntityConfig? operator [](String key) {
    for (final config in entities) {
      if (config.key == key) return config;
    }
    return null;
  }
}
