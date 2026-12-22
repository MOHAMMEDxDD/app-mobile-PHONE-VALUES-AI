/// Centralised configuration.
/// The backend URL is editable at runtime in Settings (stored in SharedPreferences).
class AppConfig {
  /// Android emulator -> host machine is 10.0.2.2.
  /// Physical phone   -> use the PC's LAN IP, e.g. http://192.168.1.20:8000
  static const String defaultBaseUrl = 'http://127.0.0.1:8000';
  static const Duration timeout = Duration(seconds: 15);
  static const String version = '1.0.0';
}
