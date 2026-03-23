/// Backend base URLs. Override at build/run time:
/// `flutter run --dart-define=API_URL=http://localhost:3000/api/v1 --dart-define=SOCKET_URL=http://localhost:3000`
class ApiEndpoints {
  // Production (Render) — default so USB/device builds hit hosted API without extra flags
  static const String _prodApiRoot = 'https://simpleiss-backend.onrender.com';

  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: '$_prodApiRoot/api/v1',
  );

  static const String socketUrl = String.fromEnvironment(
    'SOCKET_URL',
    defaultValue: _prodApiRoot,
  );

  // Auth
  static const String login = '/auth/login';
  static const String refreshToken = '/auth/refresh-token';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';

  // Public (Customer)
  static String publicMenu(String slug, String tableId) =>
      '/public/r/$slug/t/$tableId/menu';
  static String publicSession(String slug, String tableId) =>
      '/public/r/$slug/t/$tableId/session';
  static String publicOrders(String sessionId) =>
      '/public/session/$sessionId/orders';
  static String publicPlaceOrder(String sessionId) =>
      '/public/session/$sessionId/order';
  static String publicSessionStatus(String sessionId) =>
      '/public/session/$sessionId/status';
  static String publicRequestBill(String sessionId) =>
      '/public/session/$sessionId/bill';

  // Common helpers
  static String imageUrl(String path) {
    if (path.isEmpty) return path;
    if (path.startsWith('http')) return path;

    // Remove /api/v1 from baseUrl to get the root URL for images
    final rootUrl = baseUrl.replaceAll('/api/v1', '');
    return '$rootUrl$path';
  }
}
