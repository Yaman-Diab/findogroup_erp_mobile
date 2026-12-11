import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/core/design_system/widgets/confirm_sheet.dart';
import 'package:findo_erp/core/design_system/widgets/hero_card.dart';
import 'package:findo_erp/core/design_system/widgets/metric_tiles_row.dart';
import 'package:findo_erp/core/design_system/widgets/quick_tiles_grid.dart';
import 'package:findo_erp/core/design_system/widgets/week_bars_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_layout_matrix.dart';

const _bars = [
  WeekBar(label: 'Sat', ratio: 1),
  WeekBar(label: 'Sun', ratio: 0.9),
  WeekBar(label: 'Mon', ratio: 1),
  WeekBar(label: 'Tue', ratio: 0.5),
  WeekBar(label: 'Wed', ratio: 0),
  WeekBar(label: 'Thu', ratio: 0),
  WeekBar(label: 'Fri', ratio: 0.25),
];

Widget _sample({
  VoidCallback? onPrimary,
  VoidCallback? onMetric,
  VoidCallback? onQuick,
  bool busy = false,
}) => ListView(
  padding: const EdgeInsets.all(15),
  children: [
    HeroCard(
      icon: AppIcons.time,
      eyebrow: 'وردية اليوم — Today shift with a long label',
      badge: 'حضور متأخر',
      badgeTone: HeroBadgeTone.attention,
      value: '10:42',
      valueSemantics: 'Time 10:42',
      message: 'انتهت فترة السماح الساعة 10:30 — grace ended',
      primary: HeroAction(
        key: const ValueKey('hero-primary'),
        label: 'تسجيل الحضور',
        icon: AppIcons.time,
        busy: busy,
        onPressed: onPrimary,
      ),
      secondary: HeroAction(label: 'سجلي', onPressed: () {}),
    ),
    const SizedBox(height: 8),
    MetricTilesRow(
      items: [
        MetricTileData(
          icon: AppIcons.time,
          value: '10:00',
          label: 'بداية الدوام',
          onTap: onMetric,
        ),
        const MetricTileData(
          icon: AppIcons.info,
          value: '10:30',
          label: 'التأخير بعد — late after',
          tint: MetricTint.pink,
        ),
        const MetricTileData(
          icon: AppIcons.calendar,
          value: '—',
          label: 'إغلاق الحضور',
          tint: MetricTint.olive,
        ),
      ],
    ),
    const SizedBox(height: 8),
    QuickTilesGrid(
      items: [
        QuickTileData(
          icon: AppIcons.history,
          label: 'سجل الحضور',
          onTap: onQuick,
        ),
        const QuickTileData(
          icon: AppIcons.leave,
          label: 'الإجازات',
          onTap: null,
        ),
        QuickTileData(icon: AppIcons.team, label: 'حضور الفريق', onTap: () {}),
      ],
    ),
    const SizedBox(height: 8),
    const WeekBarsCard(
      title: 'الحضور خلال الأسبوع',
      summary: '99%',
      highlightIndex: 6,
      bars: _bars,
    ),
  ],
);

void main() {
  testWidgets('dashboard blocks fit ar/en, small/large and 1.3x text', (
    tester,
  ) async {
    await pumpLayoutMatrix(
      tester,
      (_) => _sample(onPrimary: () {}),
      verify: (locale, size, scale) async {
        expect(find.byType(HeroCard), findsOneWidget);
        expect(find.byType(MetricTile), findsNWidgets(3));
        expect(find.byType(QuickTile), findsNWidgets(3));
        await tester.scrollUntilVisible(find.byType(WeekBarsCard), 200);
        expect(find.text('99%'), findsOneWidget);
      },
    );
  });

  testWidgets('hero action fires, and busy shows a spinner without firing', (
    tester,
  ) async {
    var taps = 0;
    await pumpApp(tester, _sample(onPrimary: () => taps++));
    await tester.tap(find.byKey(const ValueKey('hero-primary')));
    expect(taps, 1);

    await pumpApp(tester, _sample(onPrimary: () => taps++, busy: true));
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('hero-primary')),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('hero-primary')));
    expect(taps, 1);
  });

  testWidgets('hero value reads its semantics label', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, _sample());
    expect(find.bySemanticsLabel('Time 10:42'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('metric and quick tiles tap; a disabled tile does not', (
    tester,
  ) async {
    var metric = 0;
    var quick = 0;
    await pumpApp(
      tester,
      _sample(onMetric: () => metric++, onQuick: () => quick++),
    );
    await tester.tap(find.text('بداية الدوام'));
    await tester.tap(find.text('سجل الحضور'));
    await tester.tap(find.text('الإجازات'));
    expect(metric, 1);
    expect(quick, 1);
  });

  testWidgets('tapping a bar shows its percent, tapping again the summary', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const SingleChildScrollView(
        child: WeekBarsCard(title: 'Week', summary: '99%', bars: _bars),
      ),
    );
    expect(find.text('99%'), findsOneWidget);
    await tester.tap(find.text('Tue'));
    await tester.pump();
    expect(find.text('50%'), findsOneWidget);
    await tester.tap(find.text('Tue'));
    await tester.pump();
    expect(find.text('99%'), findsOneWidget);
  });

  testWidgets('confirm sheet resolves true on confirm, false on cancel', (
    tester,
  ) async {
    final results = <bool>[];
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => results.add(
            await showConfirmSheet(
              context,
              title: 'تأكيد الحضور',
              message: 'يُحفظ الوقت من ساعة السيرفر.',
              confirmLabel: 'سجّل الحضور',
              icon: AppIcons.check,
            ),
          ),
          child: const Text('open'),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-sheet-confirm')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();

    expect(results, [true, false]);
  });
}
