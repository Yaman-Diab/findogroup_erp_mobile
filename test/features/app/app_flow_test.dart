import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:findogroup_erp_mobile/app.dart';
import 'package:findogroup_erp_mobile/core/di/injector.dart';
import 'package:findogroup_erp_mobile/core/mock/mock_config.dart';
import 'package:findogroup_erp_mobile/core/widgets/app_avatar.dart';
import 'package:findogroup_erp_mobile/core/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Reads the translation files from disk synchronously, so loading never
/// depends on real asset IO under the test's fake clock.
class _FileAssetLoader extends AssetLoader {
  const _FileAssetLoader();

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) =>
      Future.value(
        (jsonDecode(
          File('$path/${locale.languageCode}.json').readAsStringSync(),
        ) as Map)
            .cast<String, dynamic>(),
      );
}

/// Serves `assets/…` straight from disk (synchronously completing futures).
class _DiskBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) {
    final bytes = File(key).readAsBytesSync();
    return Future.value(ByteData.sublistView(bytes));
  }

  // The default decodes big files in an isolate, which a fake clock never
  // completes.
  @override
  Future<String> loadString(String key, {bool cache = true}) =>
      Future.value(File(key).readAsStringSync());
}

Future<void> boot(WidgetTester tester, {String locale = 'en'}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({});
  await EasyLocalization.ensureInitialized();
  await initializeDateFormatting();
  await configureDependencies(config: MockConfig.instant, bundle: _DiskBundle());

  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [Locale('ar'), Locale('en')],
      fallbackLocale: const Locale('ar'),
      startLocale: Locale(locale),
      path: 'assets/translations',
      assetLoader: const _FileAssetLoader(),
      child: const FindoApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> signIn(WidgetTester tester, {String password = 'secret1'}) async {
  await tester.enterText(find.byType(TextField).at(0), 'ziad@example.com');
  await tester.enterText(find.byType(TextField).at(1), password);
  await tester.tap(find.widgetWithText(AppButton, 'Sign in'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('starts on sign-in (Arabic, RTL) when there is no session',
      (tester) async {
    await boot(tester, locale: 'ar');
    expect(find.text('تسجيل الدخول'), findsWidgets);
    final direction = Directionality.of(
      tester.element(find.textContaining('البريد الإلكتروني', findRichText: true).first),
    );
    expect(direction, ui.TextDirection.rtl);
  });

  testWidgets('empty fields show required errors, nothing is sent',
      (tester) async {
    await boot(tester);
    await tester.tap(find.widgetWithText(AppButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });

  testWidgets('wrong credentials show the server message under the email',
      (tester) async {
    await boot(tester);
    await signIn(tester, password: '123');
    expect(
      find.text('These credentials do not match our records.'),
      findsOneWidget,
    );
  });

  testWidgets('sign in → modules → service desk → tickets → record detail',
      (tester) async {
    await boot(tester);
    await signIn(tester);

    // Home shows only the four chosen modules, with catalog labels.
    expect(find.text('Engineering & IT'), findsOneWidget);
    expect(find.text('Service desk'), findsOneWidget);
    expect(find.text('Client accounts'), findsOneWidget);
    expect(find.text('Marketing'), findsOneWidget);
    expect(find.text('Finance'), findsNothing);

    await tester.tap(find.text('Service desk'));
    await tester.pumpAndSettle();
    expect(find.text('Tickets'), findsOneWidget);

    await tester.tap(find.text('Tickets'));
    await tester.pumpAndSettle();
    expect(find.text('All'), findsOneWidget);
    expect(find.textContaining('TKT-'), findsWidgets);

    // Open the first record.
    await tester.tapAt(tester.getCenter(find.textContaining('TKT-').first));
    await tester.pumpAndSettle();
    expect(find.text('Details'), findsWidgets);
  });

  testWidgets('record dates use Latin digits in Arabic', (tester) async {
    await boot(tester, locale: 'ar');
    await tester.enterText(find.byType(TextField).at(0), 'ziad@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'secret1');
    await tester.tap(find.byType(AppButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.support_agent_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.confirmation_number_outlined));
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getCenter(find.textContaining('TKT-').first));
    await tester.pumpAndSettle();

    expect(find.textContaining('2026'), findsWidgets);
    expect(find.textContaining(RegExp('[٠-٩]')), findsNothing);
  });

  testWidgets('dashboards say "coming soon"', (tester) async {
    await boot(tester);
    await signIn(tester);
    await tester.tap(find.text('Engineering & IT'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Engineering dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('Coming soon'), findsOneWidget);
  });

  testWidgets('creative approvals has a tab per request type',
      (tester) async {
    await boot(tester);
    await signIn(tester);
    await tester.tap(find.text('Client accounts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Creative approvals'));
    await tester.pumpAndSettle();
    expect(find.text('Design requests'), findsOneWidget);
    expect(find.text('Video requests'), findsOneWidget);
  });

  testWidgets('account screen signs out back to sign-in', (tester) async {
    await boot(tester);
    await signIn(tester);

    await tester.tap(find.byType(AppAvatar));
    await tester.pumpAndSettle();
    expect(find.text('My account'), findsWidgets);

    await tester.tap(find.widgetWithText(AppButton, 'Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsWidgets);
  });
}
