import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../shared/services/storage_service.dart';

part 'customer_auth_provider.g.dart';

class CustomerAuthApi {
  final Dio _dio;
  CustomerAuthApi(this._dio);

  Future<Map<String, dynamic>> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _dio.post('/auth/customer/signup', data: {
      'name': name,
      'email': email,
      'password': password,
    });
    return response.data['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post('/auth/customer/login', data: {
      'email': email,
      'password': password,
    });
    return response.data['data'] as Map<String, dynamic>;
  }
}

@Riverpod(keepAlive: true)
CustomerAuthApi customerAuthApi(Ref ref) {
  return CustomerAuthApi(ref.watch(apiClientProvider));
}

@Riverpod(keepAlive: true)
class CustomerAuthState extends _$CustomerAuthState {
  @override
  FutureOr<Map<String, dynamic>?> build() async {
    final storage = ref.watch(storageServiceProvider);
    final token = storage.getCustomerAccessToken();
    if (token == null || token.trim().isEmpty) return null;
    // Lightweight local session marker; server profile endpoint can be added later.
    return {'token': token};
  }

  Future<void> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final data = await ref.read(customerAuthApiProvider).signup(
            name: name,
            email: email,
            password: password,
          );
      final accessToken = data['accessToken'] as String?;
      final refreshToken = data['refreshToken'] as String?;
      if (accessToken == null || accessToken.isEmpty) {
        throw Exception('Signup did not return access token');
      }
      final storage = ref.read(storageServiceProvider);
      await storage.saveCustomerAccessToken(accessToken);
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await storage.saveCustomerRefreshToken(refreshToken);
      }
      return data['user'] as Map<String, dynamic>? ?? {'email': email};
    });
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final data = await ref.read(customerAuthApiProvider).login(
            email: email,
            password: password,
          );
      final accessToken = data['accessToken'] as String?;
      final refreshToken = data['refreshToken'] as String?;
      if (accessToken == null || accessToken.isEmpty) {
        throw Exception('Login did not return access token');
      }
      final storage = ref.read(storageServiceProvider);
      await storage.saveCustomerAccessToken(accessToken);
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await storage.saveCustomerRefreshToken(refreshToken);
      }
      return data['user'] as Map<String, dynamic>? ?? {'email': email};
    });
  }

  Future<void> logout() async {
    final storage = ref.read(storageServiceProvider);
    await storage.clearCustomerAccessToken();
    await storage.clearCustomerRefreshToken();
    await storage.clearSessionId();
    state = const AsyncData(null);
  }
}

