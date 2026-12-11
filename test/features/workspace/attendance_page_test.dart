import 'package:findo_erp/core/clock/clock.dart';
import 'package:findo_erp/core/design_system/widgets/hero_card.dart';
import 'package:findo_erp/core/design_system/widgets/metric_tiles_row.dart';
import 'package:findo_erp/core/design_system/widgets/week_bars_card.dart';
import 'package:findo_erp/core/l10n/app_localization.dart';
import 'package:findo_erp/features/workspace/data/fake_attendance_repository.dart';
import 'package:findo_erp/features/workspace/presentation/cubit/attendance_cubit.dart';
import 'package:findo_erp/features/workspace/presentation/pages/attendance_page.dart';
import 'package:findo_erp/features/workspace/presentation/widgets/shift_hero.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_layout_matrix.dart';

FakeAttendanceRepository _repo(AttendanceScenario scenario) =>
    FakeAttendanceRepository(
      clock: FixedClock(DateTime(2026, 12, 11)),
      scenario: scenario,
      latency: Duration.zero,
    );

Widget _page(
  FakeAttendanceRepository repo, {
  VoidCallback? onOpenLog,
  VoidCallback? onOpenLeaves,
}) => AttendancePage(
  createCubit: () => AttendanceCubit(repo),
  onOpenLog: onOpenLog ?? () {},
  onOpenLeaves: onOpenLeaves ?? () {},
);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('fits ar/en, small/large and 1.3x text', (tester) async {
    await pumpLayoutMatrix(
      tester,
      (_) => _page(_repo(AttendanceScenario.ready)),
      verify: (locale, size, scale) async {
        await _settle(tester);
        expect(find.byType(ShiftHero), findsOneWidget);
        expect(find.byKey(ShiftHero.punchKey), findsOneWidget);
        expect(find.byType(MetricTile), findsNWidgets(3));
        await tester.scrollUntilVisible(find.byType(WeekBarsCard), 200);
        expect(find.byType(WeekBarsCard), findsOneWidget);
      },
    );
  });

  testWidgets('one tap checks in (no confirm sheet), then offers check-out', (
    tester,
  ) async {
    final repo = _repo(AttendanceScenario.ready);
    await pumpApp(tester, _page(repo), locale: AppLocalization.english);
    await _settle(tester);
    expect(find.text('Ready to check in'), findsOneWidget);
    expect(find.text('Check-in is open from 09:00 to 12:00'), findsOneWidget);

    await tester.tap(find.byKey(ShiftHero.punchKey));
    await _settle(tester);

    expect(find.text('Confirm check-in'), findsNothing);
    expect(repo.todayJson()['record'], isNotNull);
    expect(find.text('Checked in'), findsWidgets); // badge and toast
    expect(
      find.descendant(
        of: find.byKey(ShiftHero.punchKey),
        matching: find.text('Check out'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the week runs Saturday to Friday with one-letter days', (
    tester,
  ) async {
    await pumpApp(tester, _page(_repo(AttendanceScenario.ready)));
    await _settle(tester);
    await tester.scrollUntilVisible(find.byType(WeekBarsCard), 200);
    final card = tester.widget<WeekBarsCard>(find.byType(WeekBarsCard));
    expect(card.bars.map((bar) => bar.label), [
      'س',
      'ح',
      'ن',
      'ث',
      'ر',
      'خ',
      'ج',
    ]);
    // 2026-12-11 is a Friday: the last bar is today.
    expect(card.highlightIndex, 6);
  });

  testWidgets('a refusal shows the server message', (tester) async {
    await pumpApp(
      tester,
      _page(_repo(AttendanceScenario.location)),
      locale: AppLocalization.english,
    );
    await _settle(tester);
    expect(
      find.text('Check-in requires you to be within the office area.'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(ShiftHero.punchKey));
    await _settle(tester);
    expect(find.text('Allow location access to check in.'), findsOneWidget);
  });

  testWidgets('after the cut-off there is no punch, only the log', (
    tester,
  ) async {
    var opened = 0;
    await pumpApp(
      tester,
      _page(_repo(AttendanceScenario.cutoff), onOpenLog: () => opened++),
      locale: AppLocalization.english,
    );
    await _settle(tester);
    expect(find.text('Self check-in closed'), findsOneWidget);
    expect(find.byKey(ShiftHero.punchKey), findsNothing);
    await tester.tap(find.text('View my log'));
    expect(opened, 1);
  });

  testWidgets('on leave offers the leave screen', (tester) async {
    var opened = 0;
    await pumpApp(
      tester,
      _page(_repo(AttendanceScenario.onLeave), onOpenLeaves: () => opened++),
      locale: AppLocalization.english,
    );
    await _settle(tester);
    expect(find.text('You have approved leave today'), findsOneWidget);
    await tester.tap(find.text('View leave'));
    expect(opened, 1);
  });

  testWidgets('offline shows the retry card, retry reloads', (tester) async {
    final repo = _repo(AttendanceScenario.network);
    await pumpApp(tester, _page(repo), locale: AppLocalization.english);
    await _settle(tester);
    expect(find.text('No connection'), findsOneWidget);
    expect(find.byType(HeroCard), findsOneWidget);

    repo.scenario = AttendanceScenario.checkedIn;
    await tester.tap(find.text('Retry'));
    await _settle(tester);
    expect(find.text('09:58'), findsOneWidget);
    expect(find.text('Check out'), findsOneWidget);
  });
}
