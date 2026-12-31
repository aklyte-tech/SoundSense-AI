
/// Central API configuration for SoundSense.
///
/// Chrome on your computer:
/// http://127.0.0.1:8000
///
/// Android emulator:
/// http://10.0.2.2:8000
///
/// Physical Android phone:
/// Use your computer's LAN IP address.
class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'SOUNDSENSE_API_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  static Uri endpoint(String path) {
    final normalizedPath =
        path.startsWith('/') ? path : '/$path';

    return Uri.parse('$baseUrl$normalizedPath');
  }
}
