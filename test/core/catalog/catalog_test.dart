import 'package:findogroup_erp_mobile/core/catalog/catalog.dart';
import 'package:findogroup_erp_mobile/core/config/mobile_scope.dart';
import 'package:findogroup_erp_mobile/features/modules/presentation/page_target.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_catalog.dart';

void main() {
  final catalog = loadTestCatalog();

  group('Catalog.fromJson (real catalog b50fa1a)', () {
    test('has every module the app opens', () {
      for (final key in MobileScope.modules) {
        expect(catalog.module(key), isNotNull, reason: key);
      }
    });

    test('stage labels come from the catalog, never hard-coded', () {
      expect(catalog.stageLabel('adPlatform', 1, 'en'), 'TikTok');
      expect(catalog.stageLabel('creative', 2, 'ar'), 'قيد المراجعة');
      // Unknown index degrades to the number instead of crashing.
      expect(catalog.stageLabel('creative', 99, 'en'), '99');
      expect(catalog.stageLabel('nope', 0, 'en'), '0');
    });

    test('approval blocks are parsed as stage indexes', () {
      final approval = catalog.entity('creative')!.approval!;
      expect(approval.pending, 2);
      expect(approval.approve, 3);
      expect(approval.reject, 1);
    });

    test('unknown field types fall back to text', () {
      expect(FieldType.parse('something-new'), FieldType.text);
      expect(FieldType.parse('enum'), FieldType.enumeration);
    });

    test('Label picks the requested language', () {
      const label = Label(ar: 'عميل', en: 'Client');
      expect(label.of('ar'), 'عميل');
      expect(label.of('en'), 'Client');
    });
  });

  group('resolvePage', () {
    PageTarget target(String module, String page) =>
        resolvePage(catalog, catalog.page(module, page)!);

    test('entity-key pages open the generic list', () {
      final t = target('support', 'tickets');
      expect(t, isA<ListTarget>());
      expect((t as ListTarget).entityKey, 'tickets');
    });

    test('the development workflow board lists tasks', () {
      expect((target('engineering', 'workflow') as ListTarget).entityKey,
          'tasks');
    });

    test('ad pages filter campaigns by platform', () {
      final t = target('marketing', 'tiktok') as ListTarget;
      expect(t.entityKey, 'campaigns');
      expect(t.filters, {'platform': 1});
      expect((target('marketing', 'linkedin') as ListTarget).filters,
          {'platform': 4});
    });

    test('publishing page lists the publishing entity', () {
      expect((target('marketing', 'publish') as ListTarget).entityKey,
          'publishing');
    });

    test('creative approvals is its own screen', () {
      expect(target('am', 'approvals'), isA<ApprovalsTarget>());
    });

    test('dashboards are not available yet', () {
      expect(target('engineering', 'overview'), isA<UnavailableTarget>());
      expect(target('am', 'overview'), isA<UnavailableTarget>());
    });

    test('every page of the four modules resolves to something', () {
      for (final key in MobileScope.modules) {
        for (final page in catalog.module(key)!.pages) {
          expect(() => resolvePage(catalog, page), returnsNormally,
              reason: '$key/${page.key}');
        }
      }
    });
  });
}
