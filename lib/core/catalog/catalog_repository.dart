import 'dart:convert';

import 'package:flutter/services.dart';

import '../mock/mock_config.dart';
import 'catalog.dart';

/// `GET /catalog` contract. The real implementation sends `If-None-Match`
/// and caches the last good copy per user (CATALOG_ANALYSIS.md §9).
abstract class CatalogRepository {
  Future<Catalog> load();
}

/// MOCK — reads the **real** `catalog.json` (backend commit `b50fa1a`,
/// 2026-12-06) bundled as an asset. The shape is the server's, so swapping
/// in the Dio-backed repository does not change [Catalog].
class MockCatalogRepository implements CatalogRepository {
  MockCatalogRepository(this._config, {AssetBundle? bundle})
      : _bundle = bundle ?? rootBundle;

  static const assetPath = 'assets/mock/catalog.json';

  final MockConfig _config;
  final AssetBundle _bundle;
  Catalog? _cached;

  @override
  Future<Catalog> load() async {
    await _config.delay();
    return _cached ??= Catalog.fromJson(
      (jsonDecode(await _bundle.loadString(assetPath)) as Map)
          .cast<String, Object?>(),
    );
  }
}
