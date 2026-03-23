import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/network/api_client.dart';

part 'kitchen_api.g.dart';

class KitchenApi {
  final Dio _dio;

  KitchenApi(this._dio);

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
      'role': 'KITCHEN',
    });
    return response.data['data'];
  }

  Future<void> logout() async {
    await _dio.post('/auth/logout');
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    final response = await _dio.get('/auth/me');
    return response.data['data'];
  }
}

@Riverpod(keepAlive: true)
KitchenApi kitchenApi(Ref ref) {
  return KitchenApi(ref.watch(apiClientProvider));
}
