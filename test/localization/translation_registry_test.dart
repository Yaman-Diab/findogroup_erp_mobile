import 'dart:convert';
import 'dart:io';

import 'package:findo_erp/app/shell/module_registry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final arabic = _readTranslationLeaves('ar');
  final english = _readTranslationLeaves('en');

  test('Arabic and English define the same translation keys', () {
    expect(arabic.keys.toSet(), english.keys.toSet());
    for (final category in ['zero', 'one', 'two', 'few', 'many', 'other']) {
      expect(arabic, contains('common.item_count.$category'));
    }
  });

  test('registry keeps the initial module and item counts and validates every entry', () {
    final items = moduleRegistry.expand((module) => module.items).toList();
    final keys = [
      ...moduleRegistry.map((module) => module.key),
      ...items.map((item) => item.key),
    ];
    final labels = [
      ...moduleRegistry.map((module) => module.labelKey),
      ...items.map((item) => item.labelKey),
    ];

    expect(moduleRegistry, hasLength(4));
    expect(items, hasLength(33));
    expect(keys.toSet(), hasLength(keys.length));
    expect(labels.toSet(), hasLength(labels.length));
    expect(moduleItemsByPath, hasLength(items.length));
    expect(firstModulePath, moduleRegistry.first.items.first.path);
    for (final item in items) {
      expect(Uri.parse(item.path).pathSegments, hasLength(2));
      expect(currentModuleAndItem(item.path)?.item, same(item));
      expect(
        currentModuleAndItem('${item.path}?tab=summary')?.item,
        same(item),
      );
    }
    expect(arabic.keys, containsAll(labels));
    expect(english.keys, containsAll(labels));
  });
}

Map<String, String> _readTranslationLeaves(String language) {
  final json = jsonDecode(
    File('assets/translations/$language.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final leaves = <String, String>{};

  void collect(Map<String, Object?> entries, String prefix) {
    for (final entry in entries.entries) {
      final key = '$prefix${entry.key}';
      final value = entry.value;
      switch (value) {
        case final String text when text.trim().isNotEmpty:
          if (leaves.containsKey(key)) {
            throw FormatException('Duplicate key $key');
          }
          leaves[key] = text;
        case final Map<String, Object?> nested:
          collect(nested, '$key.');
        default:
          throw FormatException('Expected a nonempty string or object at $key');
      }
    }
  }

  collect(json, '');
  return leaves;
}
