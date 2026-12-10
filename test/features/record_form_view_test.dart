import 'package:findo_erp/core/design_system/widgets/app_button.dart';
import 'package:findo_erp/core/design_system/widgets/app_text_area.dart';
import 'package:findo_erp/core/design_system/widgets/app_text_field.dart';
import 'package:findo_erp/core/l10n/app_localization.dart';
import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/features/records/domain/default_entity_registry.dart';
import 'package:findo_erp/features/records/domain/record_response.dart';
import 'package:findo_erp/features/records/presentation/cubit/record_form_cubit.dart';
import 'package:findo_erp/features/records/presentation/widgets/record_form_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_layout_matrix.dart';
import '../helpers/record_form_fixtures.dart';

void main() {
  final leads = defaultEntityRegistry['leads']!;

  testWidgets('form fits Arabic and English at compact widths', (tester) async {
    final cubit = RecordFormCubit(leads, formTestRepository());
    addTearDown(cubit.close);

    await pumpLayoutMatrix(
      tester,
      (_) => _view(cubit),
      verify: (_, _, _) async {
        expect(find.byType(AppButton), findsNWidgets(2));
        final list = find.byType(ListView);
        await tester.drag(list, const Offset(0, -1600));
        await tester.pump();
        await tester.drag(list, const Offset(0, -1600));
        await tester.pump();
      },
    );
  });

  testWidgets('loads an existing record for editing', (tester) async {
    final cubit = RecordFormCubit(leads, formTestRepository(), id: 'lead-a');
    addTearDown(cubit.close);
    await cubit.load();

    await pumpApp(tester, _view(cubit), locale: AppLocalization.english);
    expect(find.text('Atlas opportunity'), findsOneWidget);
  });

  testWidgets('confirms before discarding unsaved changes', (tester) async {
    final cubit = RecordFormCubit(leads, formTestRepository());
    addTearDown(cubit.close);
    var closed = false;

    await pumpApp(
      tester,
      _view(cubit, onClose: () => closed = true),
      locale: AppLocalization.english,
    );
    await tester.enterText(find.byType(AppTextField).first, 'Draft lead');
    await tester.pump();

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Cancel'),
      ),
    );
    await tester.pumpAndSettle();
    expect(closed, isFalse);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(closed, isTrue);
  });

  testWidgets('maps a server validation error onto its field', (tester) async {
    final cubit = RecordFormCubit(leads, formTestRepository());
    addTearDown(cubit.close);

    await pumpApp(tester, _view(cubit), locale: AppLocalization.english);
    await tester.enterText(find.byType(AppTextField).first, 'FAIL422');
    await _chooseOwner(tester);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(cubit.state.errors['name'], 'common.form_fail422');
    expect(find.text('The server rejected this value'), findsOneWidget);
  });

  testWidgets('creates a lead and reports the saved id', (tester) async {
    final repository = formTestRepository();
    final cubit = RecordFormCubit(leads, repository);
    addTearDown(cubit.close);
    String? savedId;

    await pumpApp(
      tester,
      _view(cubit, onSaved: (id) => savedId = id),
      locale: AppLocalization.english,
    );
    await tester.enterText(find.byType(AppTextField).first, 'Fresh lead');
    await _chooseOwner(tester);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(savedId, isNotNull);
    final page = await repository.list('leads');
    expect(page, isA<Ok<RecordsPage>>());
    final names = (page as Ok<RecordsPage>).value.data.map((row) => row.name);
    expect(names, contains('Fresh lead'));
  });

  testWidgets('shows a reload action when an edit conflicts', (tester) async {
    final repository = formTestRepository();
    final cubit = RecordFormCubit(leads, repository, id: 'lead-a');
    addTearDown(cubit.close);
    await cubit.load();
    await repository.update('leads', 'lead-a', {
      'name': 'Renamed by teammate',
    }, lockVersion: 1);

    await pumpApp(tester, _view(cubit), locale: AppLocalization.english);
    await tester.enterText(find.byType(AppTextField).first, 'My version');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(
      find.text('Someone else changed this record first.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Reload and reapply'));
    await tester.pumpAndSettle();
    expect(cubit.state.conflict, isFalse);
    expect(cubit.state.values['name'], 'My version');
  });

  testWidgets('renders an attachment picker and line item editor', (
    tester,
  ) async {
    final proposals = defaultEntityRegistry['proposals']!;
    final cubit = RecordFormCubit(
      proposals,
      formTestRepository(),
      id: 'proposal-a',
    );
    addTearDown(cubit.close);
    await cubit.load();

    await pumpApp(tester, _view(cubit), locale: AppLocalization.english);
    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.byType(AppTextArea),
      300,
      scrollable: scrollable,
    );
    expect(find.byType(AppTextArea), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Add item'),
      300,
      scrollable: scrollable,
    );
    expect(find.text('Add item'), findsOneWidget);
  });
}

Future<void> _chooseOwner(WidgetTester tester) async {
  await tester.tap(find.text('Owner'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Mariam Hassan'));
  await tester.pumpAndSettle();
}

Widget _view(
  RecordFormCubit cubit, {
  ValueChanged<String>? onSaved,
  VoidCallback? onClose,
}) => BlocProvider.value(
  value: cubit,
  child: RecordFormView(
    config: cubit.config,
    today: DateTime(2026, 12, 10),
    onSaved: onSaved,
    onClose: onClose,
  ),
);
