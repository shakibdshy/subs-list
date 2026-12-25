abstract final class AppInfo {
  static const name = 'Subs List';
  static const version = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '0.1.0',
  );
  static const buildNumber = String.fromEnvironment(
    'BUILD_NUMBER',
    defaultValue: '1',
  );
  static const versionLabel = '$version ($buildNumber)';
}
