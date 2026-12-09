import 'package:findo_erp/core/design_system/widgets/skeleton_list.dart';
import 'package:findo_erp/core/error/failure.dart';
import 'package:findo_erp/core/l10n/app_localization.dart';
import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/features/records/domain/default_entity_registry.dart';
import 'package:findo_erp/features/records/domain/record_dto.dart';
import 'package:findo_erp/features/records/domain/record_query.dart';
import 'package:findo_erp/features/records/domain/record_response.dart';
import 'package:findo_erp/features/records/domain/records_repository.dart';
import 'package:findo_erp/features/records/presentation/cubit/record_list_cubit.dart';
import 'package:findo_erp/features/records/presentation/widgets/record_card.dart';
import 'package:findo_erp/features/records/presentation/widgets/record_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/pump_layout_matrix.dart';

class _Repository extends Mock implements RecordsRepository {}

void main() {
  final config = defaultEntityRegistry['leads']!;
  setUpAll(() => registerFallbackValue(const RecordQuery()));

  for (final locale in AppLocalization.supportedLocales) {
    testWidgets(
      'record list displays loading, empty, offline and ready in ${locale.languageCode}',
      (tester) async {
        final repo = _Repository();
        final cubit = RecordListCubit(config, repo);
        addTearDown(cubit.close);
        var createTaps = 0;
        await pumpApp(
          tester,
          BlocProvider.value(
            value: cubit,
            child: RecordListView(config: config, onCreate: () => createTaps++),
          ),
          locale: locale,
        );
        expect(find.byType(SkeletonList), findsOneWidget);
        final isArabic = locale == AppLocalization.arabic;
        final addLabel = isArabic ? 'إضافة سجل' : 'Add record';

        when(() => repo.list('leads', any<RecordQuery>()))
            .thenAnswer((_) async => _page([], canCreate: false));
        await cubit.load();
        await tester.pump();
        expect(
          find.text(isArabic ? 'لا توجد عناصر' : 'No items'),
          findsOneWidget,
        );
        expect(find.text(addLabel), findsNothing);

        when(() => repo.list('leads', any<RecordQuery>()))
            .thenAnswer((_) async => _page([]));
        await cubit.load();
        await tester.pump();
        await tester.tap(find.text(addLabel));
        expect(createTaps, 1);

        when(() => repo.list('leads', any<RecordQuery>()))
            .thenAnswer((_) async => const Err(Offline()));
        await cubit.refresh();
        await tester.pump();
        expect(
          find.text(isArabic ? 'الاتصال غير متاح' : 'Connection unavailable'),
          findsOneWidget,
        );

        when(() => repo.list('leads', any<RecordQuery>()))
            .thenAnswer((_) async => _page([_lead]));
        await tester.tap(find.text(isArabic ? 'إعادة المحاولة' : 'Retry'));
        await tester.pump();
        expect(find.byType(RecordCard), findsOneWidget);
        expect(find.byType(RefreshIndicator), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'record cards and filter controls fit the bilingual layout matrix',
    (tester) async {
      final repo = _Repository();
      final cubit = RecordListCubit(config, repo);
      addTearDown(cubit.close);
      when(() => repo.list('leads', any<RecordQuery>()))
          .thenAnswer((_) async => _page([_lead]));
      await cubit.load();

      await pumpLayoutMatrix(
        tester,
        (_) => BlocProvider.value(
          value: cubit,
          child: RecordListView(config: config, today: DateTime(2026, 12, 8)),
        ),
        verify: (_, _, _) async {
          expect(find.byType(RecordCard), findsOneWidget);
          expect(find.text(_lead.name), findsOneWidget);
          expect(find.text(_lead.code), findsOneWidget);
        },
      );
    },
  );
}

final _lead = RecordDto({
  'id': 'lead-1',
  'name': 'متابعة تطوير الخدمات الرقمية والتسليم',
  'code': 'LD-0001',
  'owner': 'owner-1',
  'channel': 1,
  'due': '2026-12-11',
  'status': 0,
});

Result<RecordsPage> _page(List<RecordDto> records, {bool canCreate = true}) {
  return Ok(
    RecordsPage(
      data: records,
      refs: const {
        'employees': {
          'owner-1': RecordRef(
            id: 'owner-1',
            code: 'EMP-01',
            name: 'مريم حسن',
            status: 0,
          ),
        },
      },
      meta: PageMeta(total: records.length, page: 1, perPage: 20, lastPage: 1),
      canCreate: canCreate,
    ),
  );
}
