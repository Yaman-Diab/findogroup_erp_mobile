import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('core and features respect layer boundaries', () {
    final directives = RegExp(
      r'^\s*(?:import|export)\s+[^;]+;',
      multiLine: true,
    );
    final quotedUri = RegExp(r'''['"]([^'"]+)['"]''');
    final violations = <String>[];
    final layers = {
      'core': ['app', 'features'],
      'features': ['app'],
    };

    for (final layer in layers.entries) {
      final forbidden = layer.value.map(
        (name) => Directory('lib/$name').absolute.uri.toString(),
      );
      for (final file in Directory(
        'lib/${layer.key}',
      ).listSync(recursive: true).whereType<File>()) {
        if (!file.path.endsWith('.dart')) continue;
        for (final directive in directives.allMatches(
          file.readAsStringSync(),
        )) {
          for (final match in quotedUri.allMatches(directive.group(0)!)) {
            final target = match.group(1)!;
            final resolved = file.absolute.uri.resolve(target).toString();
            if (layer.value.any(
                  (name) => resolved.startsWith('package:findo_erp/$name/'),
                ) ||
                forbidden.any(resolved.startsWith)) {
              violations.add('${file.path} imports or exports $target');
            }
          }
        }
      }
    }
    expect(violations, isEmpty);
  });
}
