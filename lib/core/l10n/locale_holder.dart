/// The active language code (`ar` / `en`).
///
/// This is what the future Dio interceptor will send as `X-Locale`; today the
/// mock repositories read it to produce messages in the right language, the
/// way the server does. Updated by `FindoApp` whenever the locale changes.
abstract final class LocaleHolder {
  static String code = 'ar';
  static bool get isArabic => code == 'ar';
}
