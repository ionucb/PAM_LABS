/// Configuratia serviciului Web.
abstract final class ApiConfig {
  static const String baseUrl = 'https://test-api-jlbn.onrender.com/lab2026';

  /// Varianta de design (v1 = GemStore). Schimba in v2 / v3 / v4 pentru
  /// celelalte variante.
  static const String version = 'v1';

  static const String feedPath = '/$version/feed';
  static const String feedDetailsPath = '/$version/feed/details';

  /// Serverul gratuit de pe Render "adoarme" si poate avea nevoie de pana
  /// la un minut ca sa raspunda la prima cerere.
  static const Duration timeout = Duration(seconds: 60);
}
