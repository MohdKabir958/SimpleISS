import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../shared/services/storage_service.dart';
import 'admin_api.dart';

part 'auth_provider.g.dart';

@Riverpod(keepAlive: true)
class AuthState extends _$AuthState {
  @override
  FutureOr<Map<String, dynamic>?> build() async {
    final storage = ref.watch(storageServiceProvider);
    return _loadUserFromToken(storage);
  }

  /// Loads profile; avoids clearing a freshly-saved token if an older [getMe]
  /// request fails after the user logs in (race between [build] and [login]).
  Future<Map<String, dynamic>?> _loadUserFromToken(
    StorageService storage, {
    int attempt = 0,
  }) async {
    final token = storage.getAccessToken()?.trim();
    if (token == null || token.isEmpty) return null;

    try {
      final api = ref.read(adminApiProvider);
      final user = await api.getMe();
      return user['data'] as Map<String, dynamic>?;
    } catch (e) {
      var isAuthError = false;
      if (e is DioException) {
        final statusCode = e.response?.statusCode;
        if (statusCode == 401 || statusCode == 403) {
          isAuthError = true;
        }
      } else {
        isAuthError = true;
      }

      if (isAuthError) {
        final current = storage.getAccessToken()?.trim();
        // Login replaced the token while this request was in flight — retry with new token.
        if (current != null &&
            current.isNotEmpty &&
            current != token &&
            attempt < 2) {
          return _loadUserFromToken(storage, attempt: attempt + 1);
        }
        // Only clear if the stored token is still the one that failed.
        if (current == token) {
          await storage.clearAccessToken();
          await storage.clearRefreshToken();
        }
      }
      return null;
    }
  }

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    try {
      final api = ref.read(adminApiProvider);
      final response = await api.login(email, password);

      final token = response['data']['accessToken'];
      final refreshToken = response['data']['refreshToken'];
      final user = response['data']['user'];

      await ref.read(storageServiceProvider).saveAccessToken(token);
      if (refreshToken != null && refreshToken is String) {
        await ref.read(storageServiceProvider).saveRefreshToken(refreshToken);
      }
      state = AsyncData(user);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> logout() async {
    state = const AsyncLoading();
    try {
      await ref.read(adminApiProvider).logout();
    } catch (_) {}

    await ref.read(storageServiceProvider).clearAccessToken();
    await ref.read(storageServiceProvider).clearRefreshToken();
    state = const AsyncData(null);
  }
}
