import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/network/api_client.dart';
import '../../../shared/services/storage_service.dart';

part 'admin_api.g.dart';

class AdminApi {
  final Dio _dio;
  final StorageService _storageService;

  AdminApi(this._dio, this._storageService);

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> getMe() async {
    final response = await _dio.get('/auth/me');
    return response.data;
  }

  Future<void> logout() async {
    final refreshToken = _storageService.getRefreshToken();
    await _dio.post('/auth/logout', data: {'refreshToken': refreshToken});
  }
}

@Riverpod(keepAlive: true)
AdminApi adminApi(Ref ref) {
  return AdminApi(
    ref.watch(apiClientProvider),
    ref.watch(storageServiceProvider),
  );
}
