import 'dart:convert';
import 'dart:io';

import 'package:findogroup_erp_mobile/core/catalog/catalog.dart';
import 'package:findogroup_erp_mobile/core/catalog/catalog_repository.dart';
import 'package:findogroup_erp_mobile/core/events/record_change_bus.dart';
import 'package:findogroup_erp_mobile/core/mock/mock_config.dart';
import 'package:findogroup_erp_mobile/features/auth/data/mock_auth_repository.dart';
import 'package:findogroup_erp_mobile/features/records/data/mock_records_repository.dart';

/// The real catalog asset, read straight from disk (no asset bundle needed).
Catalog loadTestCatalog() => Catalog.fromJson(
      (jsonDecode(File('assets/mock/catalog.json').readAsStringSync()) as Map)
          .cast<String, Object?>(),
    );

class FakeCatalogRepository implements CatalogRepository {
  FakeCatalogRepository(this.catalog);
  final Catalog catalog;

  @override
  Future<Catalog> load() async => catalog;
}

/// Zero-latency mock records server over the real catalog.
MockRecordsRepository newMockRecords({
  RecordChangeBus? bus,
  String userName = 'زياد حسن',
}) =>
    MockRecordsRepository(
      FakeCatalogRepository(loadTestCatalog()),
      MockConfig.instant,
      bus ?? RecordChangeBus(),
      meEmployeeId: MockAuthRepository.demoEmployeeId,
      currentUserName: () => userName,
      clock: () => DateTime(2026, 12, 8, 10),
    );
