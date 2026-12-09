import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('core never imports or exports app or features', () {
    final directives = RegExp(
      r'^\s*(?:import|export)\s+[^;]+;',
      multiLine: true,
    );
    final quotedUri = RegExp(r'''['"]([^'"]+)['"]''');
    final violations = <String>[];
    final forbidden = [
      Directory('lib/app').absolute.uri,
      Directory('lib/features').absolute.uri,
    ];

    for (final file in Directory(
      'lib/core',
    ).listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      for (final directive in directives.allMatches(file.readAsStringSync())) {
        for (final match in quotedUri.allMatches(directive.group(0)!)) {
          final target = match.group(1)!;
          final resolved = file.absolute.uri.resolve(target);
          if (target.startsWith('package:findo_erp/app/') ||
              target.startsWith('package:findo_erp/features/') ||
              forbidden.any(
                (root) => resolved.toString().startsWith(root.toString()),
              )) {
            violations.add('${file.path} imports or exports $target');
          }
        }
      }
    }

    expect(violations, isEmpty);
  });
}
