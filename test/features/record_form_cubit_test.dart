import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/features/records/data/mock_session.dart';
import 'package:findo_erp/features/records/domain/default_entity_registry.dart';
import 'package:findo_erp/features/records/domain/record_dto.dart';
import 'package:findo_erp/features/records/domain/record_response.dart';
import 'package:findo_erp/features/records/presentation/cubit/record_form_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/record_form_fixtures.dart';

void main() {
  final leads = defaultEntityRegistry['leads']!;

  test('validates required fields declared by the entity config', () {
    final cubit = RecordFormCubit(leads, formTestRepository());
    addTearDown(cubit.close);

    final errors = cubit.validate();
    expect(errors['name'], 'common.required_field');
    expect(errors['owner'], 'common.required_field');
  });

  test('validates email, phone, percent, hours and date ranges', () {
    final repository = formTestRepository();
    final leadCubit = RecordFormCubit(leads, repository);
    final dealCubit = RecordFormCubit(
      defaultEntityRegistry['deals']!,
      repository,
    );
    final timesheetCubit = RecordFormCubit(
      defaultEntityRegistry['timesheets']!,
      repository,
    );
    final projectCubit = RecordFormCubit(
      defaultEntityRegistry['projects']!,
      repository,
    );
    for (final cubit in [leadCubit, dealCubit, timesheetCubit, projectCubit]) {
      addTearDown(cubit.close);
    }

    leadCubit
      ..setValue('name', 'Lead')
      ..setValue('owner', MockSession.pmId)
      ..setValue('email', 'not-an-email')
      ..setValue('phone', '123');
    expect(leadCubit.validate()['email'], 'common.form_invalid_email');
    expect(leadCubit.validate()['phone'], 'common.form_invalid_phone');

    dealCubit.setValue('probability', 140);
    expect(dealCubit.validate()['probability'], 'common.form_invalid_percent');

    timesheetCubit.setValue('hours', 25);
    expect(timesheetCubit.validate()['hours'], 'common.form_invalid_hours');

    projectCubit
      ..setValue('date', '2026-12-20')
      ..setValue('end', '2026-12-10');
    expect(projectCubit.validate()['end'], 'common.form_invalid_range');
  });

  test('blocks submit while validation fails', () async {
    final cubit = RecordFormCubit(leads, formTestRepository());
    addTearDown(cubit.close);

    expect(await cubit.submit(), isFalse);
    expect(cubit.state.errors, isNotEmpty);
    expect(cubit.state.submitting, isFalse);
  });

  test('creates a record that appears in the list', () async {
    final repository = formTestRepository();
    final cubit = RecordFormCubit(leads, repository);
    addTearDown(cubit.close);

    cubit
      ..setValue('name', 'New lead')
      ..setValue('owner', MockSession.pmId);
    expect(await cubit.submit(), isTrue);
    expect(cubit.state.savedId, isNotNull);

    final page = await repository.list('leads');
    expect(page, isA<Ok<RecordsPage>>());
    final names = (page as Ok<RecordsPage>).value.data.map((row) => row.name);
    expect(names, contains('New lead'));
  });

  test('maps a server 422 payload onto the matching field', () async {
    final cubit = RecordFormCubit(leads, formTestRepository());
    addTearDown(cubit.close);

    cubit
      ..setValue('name', 'FAIL422')
      ..setValue('owner', MockSession.pmId);
    expect(await cubit.submit(), isFalse);
    expect(cubit.state.errors['name'], 'common.form_fail422');
    expect(cubit.state.savedId, isNull);
  });

  test('detects a lock version conflict and reapplies after reload', () async {
    final repository = formTestRepository();
    final cubit = RecordFormCubit(leads, repository, id: 'lead-a');
    addTearDown(cubit.close);
    await cubit.load();

    final stale = await repository.update('leads', 'lead-a', {
      'name': 'Renamed by teammate',
    }, lockVersion: 1);
    expect(stale, isA<Ok<RecordDto>>());

    cubit.setValue('name', 'My version');
    expect(await cubit.submit(), isFalse);
    expect(cubit.state.conflict, isTrue);

    await cubit.reloadAndReapply();
    expect(cubit.state.conflict, isFalse);
    expect(cubit.state.values['name'], 'My version');
    expect(await cubit.submit(), isTrue);
    expect(cubit.state.savedId, 'lead-a');
  });

  test('creates a deal with a prefilled lead and amount', () async {
    final deals = defaultEntityRegistry['deals']!;
    final repository = formTestRepository();
    final cubit = RecordFormCubit(
      deals,
      repository,
      prefill: {'lead': 'lead-a'},
    );
    addTearDown(cubit.close);
    await cubit.load();

    expect(
      cubit.state.relationRef(deals.field('lead')!)?.name,
      'Atlas opportunity',
    );

    cubit
      ..setValue('name', 'New deal')
      ..setValue('amount', 5000);
    expect(await cubit.submit(), isTrue);

    final page = await repository.list('deals');
    final names = (page as Ok<RecordsPage>).value.data.map((row) => row.name);
    expect(names, contains('New deal'));
  });

  test('tracks dirty state and resolves prefilled relations', () async {
    final cubit = RecordFormCubit(
      leads,
      formTestRepository(),
      prefill: {'owner': MockSession.pmId},
    );
    addTearDown(cubit.close);

    expect(cubit.state.values['owner'], MockSession.pmId);
    expect(cubit.state.dirty, isFalse);

    await cubit.load();
    expect(
      cubit.state.relationRef(leads.field('owner')!)?.name,
      'Mariam Hassan',
    );

    cubit.setValue('name', 'Prefilled lead');
    expect(cubit.state.dirty, isTrue);
    cubit.setValue('name', null);
    expect(cubit.state.dirty, isFalse);
  });
}
