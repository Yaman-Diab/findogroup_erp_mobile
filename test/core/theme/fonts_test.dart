import 'dart:convert';

import 'package:findogroup_erp_mobile/core/theme/app_text_styles.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// A missing or misnamed font falls back to the system font silently, so the
/// bundle itself is checked.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the identity font is bundled with its four weights', () async {
    final manifest =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    final family = manifest.cast<Map<String, dynamic>>().singleWhere(
          (f) => f['family'] == AppTextStyles.fontFamily,
        );
    final fonts = (family['fonts'] as List).cast<Map<String, dynamic>>();

    expect(fonts.map((f) => f['weight']), [400, 500, 600, 700]);
    for (final font in fonts) {
      final data = await rootBundle.load(font['asset'] as String);
      expect(data.lengthInBytes, greaterThan(100000), reason: '$font');
    }
  });
}
