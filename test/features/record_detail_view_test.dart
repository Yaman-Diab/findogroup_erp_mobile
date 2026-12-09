import 'package:findo_erp/core/error/failure.dart';
import 'package:findo_erp/core/l10n/app_localization.dart';
import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/features/records/data/mock_behavior.dart';
import 'package:findo_erp/features/records/data/mock_session.dart';
import 'package:findo_erp/features/records/domain/default_entity_registry.dart';
import 'package:findo_erp/features/records/domain/record_response.dart';
import 'package:findo_erp/features/records/presentation/cubit/record_detail_cubit.dart';
import 'package:findo_erp/features/records/presentation/widgets/activity_timeline.dart';
import 'package:findo_erp/features/records/presentation/widgets/decision_sheet.dart';
import 'package:findo_erp/features/records/presentation/widgets/record_detail_view.dart';
import 'package:findo_erp/features/records/presentation/widgets/warning_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_layout_matrix.dart';
import '../helpers/record_detail_fixtures.dart';

void main() {
  for (final locale in AppLocalization.supportedLocales) {
    testWidgets(
      'record detail gates edit and delete by role in ${locale.languageCode}',
      (tester) async {
        final isAr = locale == AppLocalization.arabic;
        final behavior = MockBehavior(latency: Duration.zero);
        final cube = RecordDetailCubit(
          defaultEntityRegistry['leads']!,
          'lead-a',
          detailTestRepository(behavior: behavior),
        );
        addTearDown(cube.close);
        await cube.load();
        await pumpApp(tester, _view(cube, onEdit: () {}), locale: locale);
        expect(find.text(isAr ? 'تعديل السجل' : 'Edit record'), findsOneWidget);
        expect(find.text(isAr ? 'حذف' : 'Delete'), findsOneWidget);

        behavior.role = MockRole.developer;
        await cube.load();
        await tester.pumpAndSettle();
        expect(find.text('Atlas opportunity'), findsOneWidget);
        expect(find.text(isAr ? 'تعديل السجل' : 'Edit record'), findsNothing);
        expect(find.text(isAr ? 'حذف' : 'Delete'), findsNothing);
      },
    );
  }

  testWidgets('shows the conflict warning and reloads the newer version', (
    tester,
  ) async {
    final repository = detailTestRepository();
    final cubit = RecordDetailCubit(
      defaultEntityRegistry['leads']!,
      'lead-a',
      repository,
    );
    addTearDown(cubit.close);
    await cubit.load();
    await repository.update('leads', 'lead-a', {
      'name': 'Renamed opportunity',
    }, lockVersion: 1);
    await pumpApp(tester, _view(cubit), locale: AppLocalization.english);

    await tester.tap(find.text('Move to stage'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Qualified'));
    await tester.pumpAndSettle();
    expect(find.byType(WarningBanner), findsOneWidget);
    await tester.tap(find.text('Reload record'));
    await tester.pumpAndSettle();
    expect(find.text('Renamed opportunity'), findsOneWidget);
    expect(find.byType(WarningBanner), findsNothing);
  });

  testWidgets('confirms delete, removes the record and calls the exit hook', (
    tester,
  ) async {
    final repository = detailTestRepository();
    final cubit = RecordDetailCubit(
      defaultEntityRegistry['leads']!,
      'lead-a',
      repository,
    );
    addTearDown(cubit.close);
    await cubit.load();
    var removed = false;
    await pumpApp(
      tester,
      _view(cubit, onDeleted: () => removed = true),
      locale: AppLocalization.english,
    );
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    final confirm = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.text('Delete'),
    );
    await tester.tap(confirm.last);
    await tester.pumpAndSettle();
    expect(removed, isTrue);
    expect(
      await repository.get('leads', 'lead-a'),
      isA<Err<RecordDetail>>().having(
        (err) => err.failure,
        'failure',
        isA<NotFound>(),
      ),
    );
  });

  testWidgets('approves a pending proposal through the decision sheet', (
    tester,
  ) async {
    final repository = detailTestRepository();
    final cubit = RecordDetailCubit(
      defaultEntityRegistry['proposals']!,
      'proposal-a',
      repository,
    );
    addTearDown(cubit.close);
    await cubit.load();
    await pumpApp(tester, _view(cubit), locale: AppLocalization.english);
    await tester.tap(find.text('Approval decision'));
    await tester.pumpAndSettle();
    expect(find.byType(DecisionSheet), findsOneWidget);
    await tester.tap(find.text('Submit decision'));
    await tester.pumpAndSettle();
    expect(cubit.state.detail?.data.status, 2);
    expect(find.text('Approved'), findsOneWidget);
    expect(find.text('Approval decision'), findsNothing);
  });

  testWidgets('renders offline retry, missing and forbidden distinctly', (
    tester,
  ) async {
    final behavior = MockBehavior(offline: true, latency: Duration.zero);
    final repository = detailTestRepository(behavior: behavior);
    final leads = defaultEntityRegistry['leads']!;
    final tasks = defaultEntityRegistry['tasks']!;
    final disconnected = RecordDetailCubit(leads, 'lead-a', repository);
    final missing = RecordDetailCubit(leads, 'missing', repository);
    final forbidden = RecordDetailCubit(tasks, 'task-a', repository);
    for (final cubit in [disconnected, missing, forbidden]) {
      addTearDown(cubit.close);
    }

    await disconnected.load();
    await pumpApp(tester, _view(disconnected), locale: AppLocalization.english);
    expect(find.text('Connection unavailable'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    behavior.offline = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Atlas opportunity'), findsOneWidget);

    await missing.load();
    await pumpApp(tester, _view(missing), locale: AppLocalization.english);
    expect(find.text('Record not found'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);

    behavior.role = MockRole.developer;
    await forbidden.load();
    await pumpApp(tester, _view(forbidden), locale: AppLocalization.english);
    expect(
      find.text('You do not have permission for this action'),
      findsOneWidget,
    );
  });

  testWidgets('detail facts and sections fit Arabic and English layouts', (
    tester,
  ) async {
    final cubit = RecordDetailCubit(
      defaultEntityRegistry['leads']!,
      'lead-a',
      detailTestRepository(),
    );
    addTearDown(cubit.close);
    await cubit.load();
    await pumpLayoutMatrix(
      tester,
      (_) => _view(cubit),
      verify: (_, _, _) async {
        expect(find.text('Atlas opportunity'), findsOneWidget);
        final scrollable = find.byType(Scrollable).first;
        await tester.scrollUntilVisible(
          find.byType(ActivityTimeline),
          270,
          scrollable: scrollable,
        );
        await tester.pump();
      },
    );
  });
}

Widget _view(
  RecordDetailCubit cubit, {
  VoidCallback? onEdit,
  VoidCallback? onDeleted,
}) => BlocProvider.value(
  value: cubit,
  child: RecordDetailView(
    config: cubit.config,
    today: detailTestClock.now(),
    onEdit: onEdit,
    onDeleted: onDeleted,
  ),
);
