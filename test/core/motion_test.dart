import 'package:findogroup_erp_mobile/core/theme/app_motion.dart';
import 'package:findogroup_erp_mobile/core/theme/app_page_transitions.dart';
import 'package:findogroup_erp_mobile/core/theme/app_theme.dart';
import 'package:findogroup_erp_mobile/core/widgets/app_button.dart';
import 'package:findogroup_erp_mobile/core/widgets/motion.dart';
import 'package:findogroup_erp_mobile/core/widgets/segmented_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(
  Widget child, {
  bool reduced = false,
  TextDirection direction = TextDirection.ltr,
}) {
  return MaterialApp(
    theme: AppTheme.light(isArabic: false),
    builder: (context, app) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
      child: Directionality(textDirection: direction, child: app!),
    ),
    home: Scaffold(
      body: Center(child: SizedBox(width: 300, child: child)),
    ),
  );
}

const probe = Key('probe');
const box = SizedBox(key: probe, width: 40, height: 40);

void main() {
  group('Shake', () {
    Future<double> shiftAfterTrigger(
      WidgetTester tester, {
      required bool reduced,
    }) async {
      await tester.pumpWidget(
        host(const Shake(trigger: 0, child: box), reduced: reduced),
      );
      final rest = tester.getCenter(find.byKey(probe)).dx;
      await tester.pumpWidget(
        host(const Shake(trigger: 1, child: box), reduced: reduced),
      );
      await tester.pump();
      await tester.pump(AppMotion.base ~/ 8);
      final shift = tester.getCenter(find.byKey(probe)).dx - rest;
      await tester.pumpAndSettle();
      expect(tester.getCenter(find.byKey(probe)).dx, closeTo(rest, 0.01));
      return shift;
    }

    testWidgets('moves when the trigger changes', (tester) async {
      expect(await shiftAfterTrigger(tester, reduced: false), isNot(0));
    });

    testWidgets('stays still under reduced motion', (tester) async {
      expect(await shiftAfterTrigger(tester, reduced: true), 0);
    });
  });

  group('RiseIn', () {
    testWidgets('rises into place, later items later', (tester) async {
      await tester.pumpWidget(host(const RiseIn(index: 2, child: box)));
      final start = tester.getTopLeft(find.byKey(probe)).dy;
      // Still waiting for its turn.
      await tester.pump(AppMotion.stagger);
      expect(tester.getTopLeft(find.byKey(probe)).dy, start);
      await tester.pumpAndSettle();
      expect(start - tester.getTopLeft(find.byKey(probe)).dy, AppMotion.rise);
    });

    testWidgets('is already in place under reduced motion', (tester) async {
      await tester.pumpWidget(
        host(const RiseIn(index: 2, child: box), reduced: true),
      );
      final start = tester.getTopLeft(find.byKey(probe)).dy;
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byKey(probe)).dy, start);
    });
  });

  testWidgets('GrowIn opens only for new items', (tester) async {
    await tester.pumpWidget(
      host(const Column(children: [GrowIn(animate: false, child: box)])),
    );
    expect(tester.getSize(find.byType(GrowIn)).height, 40);

    await tester.pumpWidget(
      host(
        const Column(
          children: [GrowIn(key: Key('new'), animate: true, child: box)],
        ),
      ),
    );
    expect(tester.getSize(find.byType(GrowIn)).height, 0);
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(GrowIn)).height, 40);
  });

  testWidgets('AppButton drops a pixel while pressed', (tester) async {
    await tester.pumpWidget(host(AppButton(label: 'Go', onPressed: () {})));
    final rest = tester.getTopLeft(find.text('Go')).dy;

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Go')),
    );
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Go')).dy - rest, AppMotion.pressDrop);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Go')).dy, rest);
  });

  group('SegmentedPill', () {
    Widget pill(String selected, TextDirection direction) => host(
      SegmentedPill<String>(
        values: const ['a', 'b'],
        selected: selected,
        labelOf: (v) => v,
        onSelected: (_) {},
      ),
      direction: direction,
    );

    double indicator(WidgetTester tester) =>
        tester.getCenter(find.byType(FractionallySizedBox)).dx;

    for (final direction in TextDirection.values) {
      testWidgets('sits under the choice and slides ($direction)', (
        tester,
      ) async {
        await tester.pumpWidget(pill('a', direction));
        await tester.pumpAndSettle();
        expect(
          indicator(tester),
          closeTo(tester.getCenter(find.text('a')).dx, 1),
        );

        await tester.pumpWidget(pill('b', direction));
        await tester.pump();
        await tester.pump(AppMotion.segment ~/ 4);
        final midway = indicator(tester);
        await tester.pumpAndSettle();
        expect(
          indicator(tester),
          closeTo(tester.getCenter(find.text('b')).dx, 1),
        );
        expect(midway, isNot(closeTo(indicator(tester), 1)));
      });
    }
  });

  testWidgets('Android pages only fade under reduced motion', (tester) async {
    const builder = ReducibleTransitionsBuilder(
      PredictiveBackPageTransitionsBuilder(),
    );
    late Widget built;
    await tester.pumpWidget(
      host(
        Builder(
          builder: (context) {
            built = builder.buildTransitions<void>(
              MaterialPageRoute<void>(builder: (_) => box),
              context,
              kAlwaysCompleteAnimation,
              kAlwaysDismissedAnimation,
              box,
            );
            return const SizedBox.shrink();
          },
        ),
        reduced: true,
      ),
    );
    expect(built, isA<FadeTransition>());
  });

  testWidgets('durations resolve to zero under reduced motion', (tester) async {
    for (final reduced in [false, true]) {
      late Duration resolved;
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) {
              resolved = AppMotion.resolve(context, AppMotion.base);
              return const SizedBox.shrink();
            },
          ),
          reduced: reduced,
        ),
      );
      await tester.pumpAndSettle();
      expect(resolved, reduced ? Duration.zero : AppMotion.base);
    }
  });
}
