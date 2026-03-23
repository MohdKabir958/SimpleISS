import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'kitchen_api.dart';
import '../../../shared/services/storage_service.dart';

part 'kitchen_auth_provider.g.dart';

@Riverpod(keepAlive: true)
class KitchenAuthState extends _$KitchenAuthState {
  @override
  FutureOr<Map<String, dynamic>?> build() async {
    final storage = ref.watch(storageServiceProvider);
    return _loadKitchenUser(storage);
  }

  Future<Map<String, dynamic>?> _loadKitchenUser(
    StorageService storage, {
    int attempt = 0,
  }) async {
    final token = storage.getAccessToken()?.trim();
    if (token == null || token.isEmpty) return null;

    try {
      return await ref.read(kitchenApiProvider).getCurrentUser();
    } catch (e) {
      final current = storage.getAccessToken()?.trim();
      if (current != null && current.isNotEmpty && current != token && attempt < 2) {
        return _loadKitchenUser(storage, attempt: attempt + 1);
      }
      if (current == token) {
        await storage.clearAccessToken();
        await storage.clearRefreshToken();
      }
      return null;
    }
  }

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final data = await ref.read(kitchenApiProvider).login(email, password);
      final token = data['accessToken'] as String?;
      final refreshToken = data['refreshToken'] as String?;
      final user = data['user'] as Map<String, dynamic>?;
      if (token == null || user == null) throw Exception('Invalid login response');
      await ref.read(storageServiceProvider).saveAccessToken(token);
      if (refreshToken != null) {
        await ref.read(storageServiceProvider).saveRefreshToken(refreshToken);
      }
      return user;
    });
  }

  Future<void> logout() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      try {
        await ref.read(kitchenApiProvider).logout();
      } catch (_) {}
      await ref.read(storageServiceProvider).clearAccessToken();
      await ref.read(storageServiceProvider).clearRefreshToken();
      return null;
    });
  }
}
