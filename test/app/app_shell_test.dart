import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:findo_erp/app/app.dart';
import 'package:findo_erp/app/di.dart';
import 'package:findo_erp/app/shell/app_shell.dart';
import 'package:findo_erp/app/shell/module_registry.dart';
import 'package:findo_erp/app/shell/placeholder_page.dart';
import 'package:findo_erp/app/shell/sidebar/sidebar_item_tile.dart';
import 'package:findo_erp/app/shell/sidebar/sidebar_module_tile.dart';
import 'package:findo_erp/core/design_system/gallery/gallery_page.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/widgets/app_page_header.dart';
import 'package:findo_erp/core/design_system/widgets/error_state.dart';
import 'package:findo_erp/core/design_system/widgets/stage_badge.dart';
import 'package:findo_erp/core/l10n/app_localization.dart';
import 'package:findo_erp/features/records/data/mock_behavior.dart';
import 'package:findo_erp/features/records/presentation/widgets/record_card.dart';
import 'package:findo_erp/features/records/presentation/widgets/record_detail_view.dart';
import 'package:findo_erp/features/records/presentation/widgets/record_list_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

final _labels = {
  for (final language in ['ar', 'en'])
    language: jsonDecode(
      File('assets/translations/$language.json').readAsStringSync(),
    ) as Map<String, Object?>,
};

String _nav(Locale locale, String key) =>
    _labels[locale.languageCode]![key]! as String;

String _common(Locale locale, String key) {
  final common =
      _labels[locale.languageCode]!['common']! as Map<String, Object?>;
  return common[key]! as String;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const preferences = MethodChannel('plugins.flutter.io/shared_preferences');

  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          preferences,
          (call) async => switch (call.method) {
            'getAll' => <String, Object?>{},
            'setString' => true,
            _ => throw MissingPluginException(call.method),
          },
        );
    await AppLocalization.initialize();

    final font = FontLoader('IBMPlexSansArabic');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      font.addFont(
        rootBundle.load('assets/fonts/IBMPlexSansArabic-$weight.ttf'),
      );
    }
    await font.load();
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(preferences, null);
  });

  testWidgets('Arabic launches at the first registry item', (tester) async {
    final router = await _mountApp(tester);
    final first = moduleRegistry.first.items.first;

    expect(router.routeInformationProvider.value.uri.path, first.path);
    final header = tester.widget<AppPageHeader>(find.byType(AppPageHeader));
    expect(header.title, _nav(AppLocalization.arabic, first.labelKey));
    expect(
      Directionality.of(tester.element(find.byType(AppPageHeader))),
      TextDirection.rtl,
    );
    final context = tester.element(find.byType(AppPageHeader));
    expect(context.plural('common.item_count', 0), 'لا عناصر');
    expect(context.plural('common.item_count', 1), 'عنصر واحد');
    expect(context.plural('common.item_count', 2), 'عنصران');
    expect(context.plural('common.item_count', 3), '3 عناصر');
    expect(context.plural('common.item_count', 11), '11 عنصرًا');
    expect(context.plural('common.item_count', 100), '100 عنصر');
  });

  testWidgets(
    'accordion navigates, closes the drawer and marks the current item',
    (tester) async {
      const locale = AppLocalization.english;
      final router = await _mountApp(tester, locale: locale);
      final firstModule = moduleRegistry.first;
      final nextModule = moduleRegistry[1];
      final nextItem = nextModule.items[1];

      await _openDrawer(tester, locale);
      expect(_expandedModules(tester), [firstModule]);
      await tester.tap(find.text(_nav(locale, nextModule.labelKey)));
      await tester.pumpAndSettle();
      expect(_expandedModules(tester), [nextModule]);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is SidebarItemTile &&
              widget.item == firstModule.items.first,
        ),
        findsNothing,
      );

      await tester.tap(find.text(_nav(locale, nextItem.labelKey)));
      await tester.pumpAndSettle();
      expect(find.byType(Drawer), findsNothing);
      expect(router.routeInformationProvider.value.uri.path, nextItem.path);
      expect(
        tester.widget<AppPageHeader>(find.byType(AppPageHeader)).title,
        _nav(locale, nextItem.labelKey),
      );

      await _openDrawer(tester, locale);
      expect(_expandedModules(tester), [nextModule]);
      final active = find.byWidgetPredicate(
        (widget) =>
            widget is SidebarItemTile &&
            widget.item == nextItem &&
            widget.isActive,
      );
      expect(active, findsOneWidget);
      final label = tester.widget<Text>(
        find.descendant(
          of: active,
          matching: find.text(_nav(locale, nextItem.labelKey)),
        ),
      );
      expect(label.style?.color, AppColors.emberStrong);
      expect(label.style?.fontWeight, FontWeight.w700);
      expect(
        tester
            .widgetList<SidebarModuleTile>(find.byType(SidebarModuleTile))
            .where((tile) => tile.isActive)
            .map((tile) => tile.module),
        [nextModule],
      );
    },
  );

  testWidgets(
    'language toggle flips the drawer edge and keeps the selected route',
    (tester) async {
      final router = await _mountApp(tester);
      final path = router.routeInformationProvider.value.uri.path;
      await _openDrawer(tester, AppLocalization.arabic);
      final width = MediaQuery.sizeOf(tester.element(find.byType(Drawer)))
          .width;
      expect(tester.getRect(find.byType(Drawer)).right, closeTo(width, 0.01));

      await tester.tap(
        find.text(_common(AppLocalization.arabic, 'language_en')),
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byType(Drawer)).left, closeTo(0, 0.01));
      expect(router.routeInformationProvider.value.uri.path, path);
      expect(
        tester.widget<AppPageHeader>(find.byType(AppPageHeader)).title,
        _nav(
          AppLocalization.english,
          moduleRegistry.first.items.first.labelKey,
        ),
      );
    },
  );

  testWidgets(
    'every registered entry renders its own header and configured screen',
    (tester) async {
      const locale = AppLocalization.english;
      final router = await _mountApp(tester, locale: locale);

      for (final item in moduleRegistry.expand((module) => module.items)) {
        router.go(item.path);
        await tester.pumpAndSettle();
        if (item.screenBuilder == null) {
          expect(
            tester.widget<PlaceholderPage>(find.byType(PlaceholderPage)).item,
            item,
          );
        } else {
          expect(find.byType(RecordListView), findsOneWidget);
        }
        expect(
          tester.widget<AppPageHeader>(find.byType(AppPageHeader)).title,
          _nav(locale, item.labelKey),
        );
      }

      router.go('/unknown');
      await tester.pumpAndSettle();
      expect(find.byType(ErrorState), findsOneWidget);
      await tester.tap(find.text(_common(locale, 'go_home')));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, firstModulePath);
    },
  );

  testWidgets('the debug gallery has its own scaffold outside the shell', (
    tester,
  ) async {
    final router = await _mountApp(tester);
    router.go('/gallery');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final gallery = find.byType(GalleryPage);
    expect(gallery, findsOneWidget);
    expect(
      find.ancestor(of: gallery, matching: find.byType(AppShell)),
      findsNothing,
    );
    expect(
      find.ancestor(of: gallery, matching: find.byType(Scaffold)),
      findsOneWidget,
    );
  });

  testWidgets('the record route and Leads screen use the same mock records', (
    tester,
  ) async {
    final router = await _mountApp(tester, locale: AppLocalization.english);
    router.go('/r/leads');
    await tester.pumpAndSettle();
    expect(find.byType(RecordListView), findsOneWidget);
    expect(find.byType(RecordCard), findsWidgets);
    expect(
      tester.widget<AppPageHeader>(find.byType(AppPageHeader)).title,
      'Leads',
    );

    router.go('/sales/leads');
    await tester.pumpAndSettle();
    expect(find.byType(RecordCard), findsWidgets);
    expect(
      tester.widget<AppPageHeader>(find.byType(AppPageHeader)).title,
      'Leads',
    );
  });

  testWidgets('opening a mock lead shows its detail through the shell', (
    tester,
  ) async {
    final router = await _mountApp(tester, locale: AppLocalization.english);
    router.go('/sales/leads');
    await tester.pumpAndSettle();

    final first = tester.widget<RecordCard>(find.byType(RecordCard).first);
    await tester.tap(find.text(first.record.name));
    await tester.pumpAndSettle();
    expect(
      GoRouterState.of(tester.element(find.byType(RecordDetailView))).uri.path,
      '/r/leads/${first.record.id}',
    );
    expect(find.byType(RecordDetailView), findsOneWidget);
    expect(find.text(first.record.name).hitTestable(), findsOneWidget);
  });

  testWidgets('drawer badges show the unread and pending mock counts', (
    tester,
  ) async {
    const locale = AppLocalization.english;
    await _mountApp(tester, locale: locale);
    await _openDrawer(tester, locale);
    final widgets = tester.widgetList<SidebarItemTile>(
      find.byType(SidebarItemTile),
    );
    expect(
      {
        for (final tile in widgets.where((tile) => tile.badge > 0))
          tile.item.key: tile.badge,
      },
      {'my_approvals': 2, 'notifications': 3},
    );
    expect(find.byType(StageBadge), findsNWidgets(2));
  });

  for (final locale in AppLocalization.supportedLocales) {
    for (final size in [const Size(320, 640), const Size(430, 932)]) {
      for (final scale in [1.0, 1.3]) {
        testWidgets('drawer fits ${locale.languageCode}, $size, ${scale}x', (
          tester,
        ) async {
          final router = await _mountApp(
            tester,
            locale: locale,
            width: size.width,
            height: size.height,
            textScale: scale,
          );
          final longest = moduleRegistry.reduce(
            (a, b) => a.items.length > b.items.length ? a : b,
          );
          router.go(longest.items.first.path);
          await tester.pumpAndSettle();
          await _openDrawer(tester, locale);

          final drawer = find.byType(Drawer);
          final rect = tester.getRect(drawer);
          final isRtl = locale == AppLocalization.arabic;
          expect(
            isRtl ? rect.right : rect.left,
            closeTo(isRtl ? size.width : 0, 0.01),
          );
          expect(
            rect.width,
            closeTo(size.width == 320 ? size.width * 0.86 : 320, 0.01),
          );
          expect(
            MediaQuery.textScalerOf(tester.element(drawer)).scale(10),
            closeTo(scale * 10, 0.01),
          );
          expect(_expandedModules(tester), [longest]);

          final scroll = find.descendant(
            of: drawer,
            matching: find.byType(Scrollable),
          );
          final lastItem = find.text(_nav(locale, longest.items.last.labelKey));
          await tester.scrollUntilVisible(lastItem, 240, scrollable: scroll);
          await tester.pump();
          expect(lastItem.hitTestable(), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}

Future<GoRouter> _mountApp(
  WidgetTester tester, {
  Locale locale = AppLocalization.arabic,
  double width = 390,
  double height = 844,
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, height);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;

  final locator = GetIt.asNewInstance();
  setupCoreDependencies(locator: locator);
  locator<MockBehavior>().latency = Duration.zero;
  final router = locator<GoRouter>();
  const assetsChannel = 'flutter/assets';
  final messenger = tester.binding.defaultBinaryMessenger;
  final translations = {
    for (final locale in AppLocalization.supportedLocales)
      'assets/translations/${locale.languageCode}.json': ByteData.sublistView(
        File('assets/translations/${locale.languageCode}.json')
            .readAsBytesSync(),
      ),
    for (final entity in [
      'leads',
      'employees',
      'campaigns',
      'activities',
      'deals',
    ])
      'assets/mock/$entity.json': ByteData.sublistView(
        File('assets/mock/$entity.json').readAsBytesSync(),
      ),
  };
  messenger.setMockMessageHandler(assetsChannel, (message) {
    final path = const StringCodec().decodeMessage(message);
    final data = translations[path];
    return data == null
        ? messenger.delegate.send(assetsChannel, message)
        : SynchronousFuture(data);
  });
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await locator.reset();
    messenger.setMockMessageHandler(assetsChannel, null);
    for (final path in translations.keys) {
      rootBundle.evict(path);
    }
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });

  await tester.pumpWidget(
    AppLocalization.wrap(
      App(router: router),
      startLocale: locale,
      saveLocale: false,
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

Future<void> _openDrawer(WidgetTester tester, Locale locale) async {
  await tester.tap(find.byTooltip(_common(locale, 'open_menu')));
  await tester.pumpAndSettle();
}

Iterable<ModuleDef> _expandedModules(WidgetTester tester) {
  return tester
      .widgetList<SidebarModuleTile>(find.byType(SidebarModuleTile))
      .where((tile) => tile.isExpanded)
      .map((tile) => tile.module);
}
