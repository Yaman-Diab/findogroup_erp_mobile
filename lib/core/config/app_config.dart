final class AppConfig {
  const AppConfig({
    this.isMock = true,
    this.currencyCode = 'EGP',
    this.version = const String.fromEnvironment(
      'APP_VERSION',
      defaultValue: '1.0.0',
    ),
  });

  final bool isMock;
  final String currencyCode;
  final String version;
}
