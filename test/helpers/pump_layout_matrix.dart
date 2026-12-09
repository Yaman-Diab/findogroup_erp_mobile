import 'dart:io';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:findo_erp/core/design_system/theme/app_theme.dart';
import 'package:findo_erp/core/design_system/tokens/app_text_styles.dart';
import 'package:findo_erp/core/l10n/app_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

const _assetsChannel = 'flutter/assets';
const _preferences = MethodChannel('plugins.flutter.io/shared_preferences');
bool _fontsLoaded = false;

Future<void> pumpApp(
  WidgetTester tester,
  Widget child, {
  Locale locale = AppLocalization.arabic,
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  final messenger = tester.binding.defaultBinaryMessenger;
  final translations = {
    for (final supported in AppLocalization.supportedLocales)
      'assets/translations/${supported.languageCode}.json':
          ByteData.sublistView(
            File('assets/translations/${supported.languageCode}.json')
                .readAsBytesSync(),
          ),
  };
  messenger.setMockMethodCallHandler(
    _preferences,
    (_) async => <String, Object?>{},
  );
  await tester.runAsync(() async {
    await AppLocalization.initialize();
    if (!_fontsLoaded) {
      final loader = FontLoader(AppTextStyles.fontFamily);
      for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
        loader.addFont(
          rootBundle.load('assets/fonts/IBMPlexSansArabic-$weight.ttf'),
        );
      }
      await loader.load();
      _fontsLoaded = true;
    }
  });
  for (final path in translations.keys) {
    rootBundle.evict(path);
  }
  messenger.setMockMessageHandler(_assetsChannel, (message) {
    final path = const StringCodec().decodeMessage(message);
    final bytes = translations[path];
    return bytes == null
        ? messenger.delegate.send(_assetsChannel, message)
        : SynchronousFuture(bytes);
  });
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(() {
    for (final path in translations.keys) {
      rootBundle.evict(path);
    }
    messenger.setMockMessageHandler(_assetsChannel, null);
    messenger.setMockMethodCallHandler(_preferences, null);
    tester.view.resetDevicePixelRatio();
    tester.view.resetPhysicalSize();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });

  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(
    AppLocalization.wrap(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        builder: (context, _) => MaterialApp(
          theme: AppTheme.light(),
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,
          builder: (context, content) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: content!,
          ),
          home: Scaffold(body: SafeArea(child: child)),
        ),
      ),
      startLocale: locale,
      saveLocale: false,
    ),
  );
  await tester.pump();
}

Future<void> pumpLayoutMatrix(
  WidgetTester tester,
  WidgetBuilder builder, {
  Future<void> Function(Locale locale, Size size, double textScale)? verify,
}) async {
  for (final locale in AppLocalization.supportedLocales) {
    for (final size in [const Size(320, 640), const Size(430, 932)]) {
      for (final scale in [1.0, 1.3]) {
        await pumpApp(
          tester,
          Builder(builder: builder),
          locale: locale,
          size: size,
          textScale: scale,
        );
        expect(
          tester.takeException(),
          isNull,
          reason: '$locale at $size and ${scale}x',
        );
        await verify?.call(locale, size, scale);
        expect(
          tester.takeException(),
          isNull,
          reason: '$locale at $size and ${scale}x',
        );
      }
    }
  }
}
