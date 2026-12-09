import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

abstract final class AppLocalization {
  static const arabic = Locale('ar');
  static const english = Locale('en');
  static const supportedLocales = [arabic, english];

  static Future<void> initialize() => EasyLocalization.ensureInitialized();

  static Widget wrap(
    Widget child, {
    Locale startLocale = arabic,
    bool saveLocale = true,
  }) {
    return EasyLocalization(
      supportedLocales: supportedLocales,
      path: 'assets/translations',
      startLocale: startLocale,
      fallbackLocale: english,
      ignorePluralRules: false,
      saveLocale: saveLocale,
      child: child,
    );
  }
}
