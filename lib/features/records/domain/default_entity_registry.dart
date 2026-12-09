import 'package:findo_erp/features/records/domain/configs/clients_entities.dart';
import 'package:findo_erp/features/records/domain/configs/projects_entities.dart';
import 'package:findo_erp/features/records/domain/configs/sales_entities.dart';
import 'package:findo_erp/features/records/domain/configs/workspace_entities.dart';
import 'package:findo_erp/features/records/domain/entity_registry.dart';

const defaultEntityRegistry = EntityRegistry([
  ...workspaceEntities,
  ...salesEntities,
  ...clientsEntities,
  ...projectsEntities,
]);
