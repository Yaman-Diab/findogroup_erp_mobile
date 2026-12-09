import 'package:findo_erp/core/clock/clock.dart';
import 'package:findo_erp/core/l10n/app_localization.dart';
import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/features/records/data/fake_records_repository.dart';
import 'package:findo_erp/features/records/data/mock_behavior.dart';
import 'package:findo_erp/features/records/domain/abilities.dart';
import 'package:findo_erp/features/records/domain/default_entity_registry.dart';
import 'package:findo_erp/features/records/domain/record_dto.dart';
import 'package:findo_erp/features/records/domain/record_response.dart';
import 'package:findo_erp/features/records/domain/records_repository.dart';
import 'package:findo_erp/features/records/presentation/pages/record_components_gallery.dart';
import 'package:findo_erp/features/records/presentation/widgets/activity_timeline.dart';
import 'package:findo_erp/features/records/presentation/widgets/attachment_picker.dart';
import 'package:findo_erp/features/records/presentation/widgets/comments_section.dart';
import 'package:findo_erp/features/records/presentation/widgets/date_field.dart';
import 'package:findo_erp/features/records/presentation/widgets/decision_sheet.dart';
import 'package:findo_erp/features/records/presentation/widgets/key_value_rows.dart';
import 'package:findo_erp/features/records/presentation/widgets/line_items_editor.dart';
import 'package:findo_erp/features/records/presentation/widgets/money_field.dart';
import 'package:findo_erp/features/records/presentation/widgets/percent_slider.dart';
import 'package:findo_erp/features/records/presentation/widgets/pipeline_board.dart';
import 'package:findo_erp/features/records/presentation/widgets/related_records_section.dart';
import 'package:findo_erp/features/records/presentation/widgets/relation_picker.dart';
import 'package:findo_erp/features/records/presentation/widgets/time_field.dart';
import 'package:findo_erp/features/records/presentation/widgets/warning_banner.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_layout_matrix.dart';

final _lead = RecordDto({
  'id': 'demo-lead',
  'name': 'Atlas opportunity',
  'code': 'LD-0001',
  'status': 0,
  'lock_version': 1,
});
final _clock = FixedClock.mock();
final _leads = defaultEntityRegistry['leads']!;

FakeRecordsRepository _repository() => FakeRecordsRepository(
  registry: defaultEntityRegistry,
  load: (key) async => key == 'leads' ? [_lead] : [],
  clock: _clock,
  behavior: MockBehavior(latency: Duration.zero),
);

void main() {
  testWidgets('long press drags the lead into the adjacent stage', (
    tester,
  ) async {
    final repo = _repository();
    await pumpApp(tester, _board(repo), locale: AppLocalization.english);
    final label = find.text(_lead.name);
    final nextStage = find.byKey(const ValueKey('pipeline-stage-1'));
    final viewport = tester.getRect(find.byType(PageView));
    final target = tester.getRect(nextStage).intersect(viewport).center;

    final gesture = await tester.startGesture(tester.getCenter(label));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await gesture.moveTo(target);
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    final detail =
        (await repo.get('leads', _lead.id) as Ok<RecordDetail>).value;
    expect(detail.data.status, 1);
    expect(detail.data.lockVersion, 2);
  });

  testWidgets(
    'Arabic board snaps from the right and menu moves to an allowed stage',
    (tester) async {
      final repo = _repository();
      await pumpApp(tester, _board(repo));
      final first = tester.getRect(
        find.byKey(const ValueKey('pipeline-stage-0')),
      );
      final second = tester.getRect(
        find.byKey(const ValueKey('pipeline-stage-1')),
      );
      expect(first.center.dx, greaterThan(second.center.dx));

      await tester.tap(find.byKey(const ValueKey('pipeline-move-demo-lead')));
      await tester.pumpAndSettle();
      expect(find.byType(PopupMenuItem<int>), findsNWidgets(3));
      expect(find.widgetWithText(PopupMenuItem<int>, 'اجتماع'), findsNothing);
      await tester.tap(
        find.widgetWithText(PopupMenuItem<int>, 'مغلق دون اتفاق'),
      );
      await tester.pumpAndSettle();

      final detail =
          (await repo.get('leads', _lead.id) as Ok<RecordDetail>).value;
      expect(detail.data.status, 6);
    },
  );

  for (final locale in AppLocalization.supportedLocales) {
    testWidgets('decision validates the note limit in ${locale.languageCode}', (
      tester,
    ) async {
      DecisionInput? decision;
      await pumpApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => decision = await DecisionSheet.show(
              context,
              initial: RecordDecision.reject,
            ),
            child: const Text('Open'),
          ),
        ),
        locale: locale,
        size: const Size(320, 640),
        textScale: 1.3,
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final submit = find.text(
        locale == AppLocalization.arabic ? 'إرسال القرار' : 'Submit decision',
      );
      await tester.enterText(
        find.byType(TextField),
        'x' * (DecisionSheet.noteLimit + 1),
      );
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(decision, isNull);
      expect(find.byType(DecisionSheet), findsOneWidget);
      expect(find.textContaining('1000'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '  Follow up  ');
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(decision?.decision, RecordDecision.reject);
      expect(decision?.note, 'Follow up');
    });
  }

  testWidgets(
    'relation picker selects from options and distinguishes clear from dismissal',
    (tester) async {
      final repo = _repository();
      RecordRef? picked;
      await pumpApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) => RelationPicker(
            repository: repo,
            entityKey: 'leads',
            label: 'Lead',
            selected: picked,
            onChanged: (value) => setState(() => picked = value),
          ),
        ),
        locale: AppLocalization.english,
      );
      await tester.tap(find.text('Lead'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Atlas');
      await tester.pump(const Duration(milliseconds: 340));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_lead.name));
      await tester.pumpAndSettle();
      expect(picked?.id, _lead.id);
      await tester.tap(find.text('Lead'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear selection'));
      await tester.pumpAndSettle();
      expect(picked, isNull);
    },
  );

  testWidgets('record component gallery fits both languages and text sizes', (
    tester,
  ) async {
    await pumpLayoutMatrix(
      tester,
      (_) => ListView(
        children: [
          RecordComponentsGallery(repository: _repository(), clock: _clock),
        ],
      ),
      verify: (_, _, _) async {
        await tester.pumpAndSettle();
        for (final type in [
          PipelineBoard,
          RelationPicker,
          AttachmentPicker,
          LineItemsEditor,
          DateField,
          TimeField,
          MoneyField,
          PercentSlider,
          CommentsSection,
          ActivityTimeline,
          RelatedRecordsSection,
          WarningBanner,
          KeyValueRows,
        ]) {
          expect(find.byType(type), findsWidgets);
        }
      },
    );
  });
}

Widget _board(RecordsRepository repo) => PipelineBoard(
  config: _leads,
  records: [_lead],
  repository: repo,
  abilities: const {
    'demo-lead': Abilities(transitions: [1, 5, 6]),
  },
  cardBuilder: (context, record) => Padding(
    padding: const EdgeInsetsDirectional.all(16),
    child: Text(record.name),
  ),
);
