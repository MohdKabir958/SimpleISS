import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../core/network/api_client.dart';

part 'super_admin_api.g.dart';

class SuperAdminApi {
  final Dio _dio;

  SuperAdminApi(this._dio);

  // Restaurant Management
  Future<List<dynamic>> getRestaurants({int page = 1, int limit = 100}) async {
    final response = await _dio.get(
      '/admin/restaurants',
      queryParameters: {'page': page, 'limit': limit},
    );
    final body = response.data;
    if (body is Map && body['data'] != null) return body['data'] as List<dynamic>;
    return [];
  }

  Future<Map<String, dynamic>> getRestaurant(String id) async {
    final response = await _dio.get('/admin/restaurants/$id');
    return response.data['data'];
  }

  Future<Map<String, dynamic>> createRestaurant(Map<String, dynamic> data) async {
    final response = await _dio.post('/admin/restaurants', data: data);
    return response.data['data'];
  }

  Future<Map<String, dynamic>> updateRestaurant(String id, Map<String, dynamic> data) async {
    final response = await _dio.put('/admin/restaurants/$id', data: data);
    return response.data['data'];
  }

  Future<void> updateRestaurantStatus(String id, bool isActive) async {
    await _dio.patch('/admin/restaurants/$id/status', data: {
      'isActive': isActive,
    });
  }

  Future<void> deleteRestaurant(String id) async {
    await _dio.delete('/admin/restaurants/$id');
  }

  // User Management
  Future<List<dynamic>> getUsers({int page = 1, int limit = 100}) async {
    final response = await _dio.get(
      '/admin/users',
      queryParameters: {'page': page, 'limit': limit},
    );
    final body = response.data;
    if (body is Map && body['data'] != null) return body['data'] as List<dynamic>;
    return [];
  }

  Future<Map<String, dynamic>> createUser(Map<String, dynamic> data) async {
    final response = await _dio.post('/admin/users', data: data);
    return response.data['data'];
  }

  // Platform Stats
  Future<Map<String, dynamic>> getStats() async {
    final response = await _dio.get('/admin/stats');
    final body = response.data;
    if (body is Map && body['data'] != null) return body['data'] as Map<String, dynamic>;
    return {};
  }

  Future<List<dynamic>> getBehaviorRestaurants() async {
    final response = await _dio.get('/admin/behavior/restaurants');
    final body = response.data;
    if (body is Map && body['data'] is List) return body['data'] as List<dynamic>;
    return [];
  }

  Future<Map<String, dynamic>> getRestaurantBehavior(String restaurantId) async {
    final response = await _dio.get('/admin/behavior/restaurants/$restaurantId');
    final body = response.data;
    if (body is Map && body['data'] is Map<String, dynamic>) {
      return body['data'] as Map<String, dynamic>;
    }
    return {};
  }

  Future<Map<String, dynamic>> getBehaviorCustomerOrders({
    required String restaurantId,
    required String customerId,
    String? tableId,
  }) async {
    final response = await _dio.get(
      '/admin/behavior/restaurants/$restaurantId/customers/$customerId/orders',
      queryParameters: tableId == null ? null : {'tableId': tableId},
    );
    final body = response.data;
    if (body is Map && body['data'] is Map<String, dynamic>) {
      return body['data'] as Map<String, dynamic>;
    }
    return {};
  }
}

@Riverpod(keepAlive: true)
SuperAdminApi superAdminApi(Ref ref) {
  return SuperAdminApi(ref.watch(apiClientProvider));
}
