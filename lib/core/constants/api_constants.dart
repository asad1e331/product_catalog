class ApiConstants {
  ApiConstants._();

  /// Default: Android emulator se computer ka localhost (json-server).
  ///   - Android emulator : http://10.0.2.2:3000
  ///   - iOS simulator    : http://localhost:3000
  ///   - Real device      : http://<computer-ka-LAN-IP>:3000
  ///   - mocky.io         : mocky wala URL (https://run.mocky.io/v3/...)
  ///
  /// Code badle baghair change karne ke liye:
  ///   flutter run --dart-define=API_BASE_URL=http://192.168.1.5:3000
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000',
  );

  static const String productsEndpoint = '/products';

  static const Duration requestTimeout = Duration(seconds: 15);

  static Uri get productsUri => Uri.parse('$baseUrl$productsEndpoint');
}
