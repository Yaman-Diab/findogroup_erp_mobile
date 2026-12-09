import 'package:findo_erp/core/design_system/gallery/gallery_page.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/widgets/stage_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_layout_matrix.dart';

void main() {
  testWidgets(
    'all gallery controls and overlays fit the bilingual layout matrix',
    (tester) async {
      await pumpLayoutMatrix(
        tester,
        (_) => const GalleryPage(),
        verify: (locale, size, scale) async {
          final gallery = find.byType(GalleryPage);
          expect(gallery, findsOneWidget);
          expect(
            Directionality.of(tester.element(gallery)),
            locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          );
          expect(MediaQuery.sizeOf(tester.element(gallery)), size);
          expect(
            MediaQuery.textScalerOf(tester.element(gallery)).scale(10),
            closeTo(scale * 10, 0.01),
          );

          final scroll = find
              .descendant(of: gallery, matching: find.byType(Scrollable))
              .first;
          final toastButton = find.byKey(const ValueKey('gallery-toast'));
          final dialogButton = find.byKey(const ValueKey('gallery-dialog'));
          final sheetButton = find.byKey(const ValueKey('gallery-sheet'));
          final skeleton = find.byKey(const ValueKey('gallery-skeleton'));

          await _reveal(tester, toastButton, scroll);
          await tester.tap(toastButton);
          await _animate(tester);
          expect(find.byType(SnackBar), findsOneWidget);
          ScaffoldMessenger.of(tester.element(gallery)).hideCurrentSnackBar();
          await _animate(tester);

          await _reveal(tester, dialogButton, scroll);
          await tester.tap(dialogButton);
          await _animate(tester);
          final dialog = find.byType(AlertDialog);
          expect(dialog, findsOneWidget);
          Navigator.of(tester.element(dialog)).pop(false);
          await _animate(tester);

          await _reveal(tester, sheetButton, scroll);
          await tester.tap(sheetButton);
          await _animate(tester);
          final sheet = find.byType(BottomSheet);
          expect(sheet, findsOneWidget);
          expect(
            find.descendant(of: sheet, matching: find.byType(BackdropFilter)),
            findsOneWidget,
          );
          Navigator.of(tester.element(sheet)).pop();
          await _animate(tester);

          await _reveal(tester, skeleton, scroll);
        },
      );
    },
  );

  testWidgets('every badge tone uses its text and surface colors', (
    tester,
  ) async {
    const expected = {
      StageTone.neutral: (AppColors.mutedValue, AppColors.surface3),
      StageTone.ok: (AppColors.ok, AppColors.okSoft),
      StageTone.warn: (AppColors.warn, AppColors.warnSoft),
      StageTone.bad: (AppColors.bad, AppColors.badSoft),
      StageTone.violet: (AppColors.violet, AppColors.violetSoft),
      StageTone.ember: (AppColors.emberStrong, AppColors.emberSoft),
    };
    await pumpApp(
      tester,
      Wrap(
        children: [
          for (final tone in StageTone.values)
            StageBadge(key: ValueKey(tone), label: tone.name, tone: tone),
        ],
      ),
    );

    for (final entry in expected.entries) {
      final badge = find.byKey(ValueKey(entry.key));
      final label = tester.widget<Text>(
        find.descendant(of: badge, matching: find.byType(Text)),
      );
      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find.descendant(
                      of: badge,
                      matching: find.byType(DecoratedBox),
                    ),
                  )
                  .decoration
              as BoxDecoration;
      expect(label.style?.color, entry.value.$1);
      expect(decoration.color, entry.value.$2);
    }
  });
}

Future<void> _reveal(WidgetTester tester, Finder target, Finder scroll) async {
  await tester.scrollUntilVisible(target, 200, scrollable: scroll);
  await tester.pump();
  expect(target.hitTestable(), findsOneWidget);
}

Future<void> _animate(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 420));
}
