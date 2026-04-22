/// Environment configuration.
///
/// Selected at build time via `--dart-define=DRIVEHUB_ENV=prod|staging|dev`.
/// Dev defaults to the local Laravel server (adjust if your machine's IP differs).
class Env {
  static const String current = String.fromEnvironment(
    'DRIVEHUB_ENV',
    defaultValue: 'dev',
  );

  static String get apiBaseUrl {
    switch (current) {
      case 'prod':
        return 'https://api.drivehub.ng/api/v1';
      case 'staging':
        return 'https://staging-api.drivehub.ng/api/v1';
      case 'dev':
      default:
        // When running on a physical Android device, replace with your
        // machine's LAN IP (e.g. http://192.168.1.10:8000/api/v1).
        // Android emulator uses 10.0.2.2 to reach the host's localhost.
        return 'http://10.0.2.2:8000/api/v1';
    }
  }

  static bool get isDev => current == 'dev';
  static bool get isProd => current == 'prod';
}
