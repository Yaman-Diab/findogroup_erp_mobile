import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('raw colors are declared only in design tokens', () {
    final literal = RegExp(
      r'\b(?:Color\s*\(\s*0x[\da-fA-F]+|Colors\.(?!transparent\b)\w+)',
    );
    final violations = <String>[];
    for (final file in Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>()) {
      final path = file.path.replaceAll('\\', '/');
      if (!path.endsWith('.dart') ||
          path.startsWith('lib/core/design_system/tokens/')) {
        continue;
      }
      for (final (index, line) in file.readAsLinesSync().indexed) {
        if (literal.hasMatch(line)) violations.add('$path:${index + 1}');
      }
    }
    expect(violations, isEmpty);
  });
}
