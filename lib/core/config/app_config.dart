final class AppConfig {
  const AppConfig({
    this.isMock = true,
    this.appName = 'FindoGroup ERP',
    this.currencyCode = 'EGP',
    this.defaultLocale = 'ar',
    this.version = const String.fromEnvironment(
      'APP_VERSION',
      defaultValue: '1.0.0',
    ),
  });

  final bool isMock;
  final String appName;
  final String currencyCode;
  final String defaultLocale;
  final String version;
}
