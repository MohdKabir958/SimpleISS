import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/network/api_client.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../shared/models/session_model.dart';
import '../../../shared/models/order_model.dart';
import '../../../shared/services/storage_service.dart';

part 'customer_api.g.dart';

class CustomerApi {
  final Dio _dio;
  final StorageService _storage;
  CustomerApi(this._dio, this._storage);

  Options _customerAuthOptions() {
    final token = _storage.getCustomerAccessToken()?.trim();
    if (token == null || token.isEmpty) {
      throw Exception('Please login as customer to continue');
    }
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  Future<Map<String, dynamic>> getPublicMenu(String slug, String tableId) async {
    final response = await _dio.get(ApiEndpoints.publicMenu(slug, tableId));
    return response.data;
  }

  Future<SessionModel> createOrResumeSession(String slug, String tableId, String? existingSessionId) async {
    final response = await _dio.post(
      ApiEndpoints.publicSession(slug, tableId),
      data: {'sessionId': existingSessionId},
    );
    return SessionModel.fromJson(response.data['data']);
  }

  Future<OrderModel> placeOrder(String sessionId, List<OrderItemModel> items, double totalAmount, String idempotencyKey) async {
    final orderData = {
      'items': items.map((item) => {
        'menuItemId': item.menuItemId,
        'quantity': item.quantity,
        'notes': item.notes,
      }).toList(),
      'totalAmount': totalAmount,
      'idempotencyKey': idempotencyKey,
    };

    final response = await _dio.post(
      ApiEndpoints.publicPlaceOrder(sessionId),
      data: orderData,
      options: _customerAuthOptions(),
    );
    
    return OrderModel.fromJson(response.data['data']);
  }

  Future<void> requestBill(String sessionId) async {
    await _dio.post(ApiEndpoints.publicRequestBill(sessionId), data: {}, options: _customerAuthOptions());
  }

  Future<List<OrderModel>> getSessionOrders(String sessionId) async {
    final response = await _dio.get(
      ApiEndpoints.publicOrders(sessionId),
      options: _customerAuthOptions(),
    );
    final List<dynamic> data = response.data['data'];
    return data.map((e) => OrderModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<OrderModel>> getCustomerOrderHistory() async {
    final response = await _dio.get(
      '/public/customer/orders',
      options: _customerAuthOptions(),
    );
    final List<dynamic> data = response.data['data'];
    return data.map((e) => OrderModel.fromJson(e as Map<String, dynamic>)).toList();
  }
}

@Riverpod(keepAlive: true)
CustomerApi customerApi(Ref ref) {
  return CustomerApi(
    ref.watch(apiClientProvider),
    ref.watch(storageServiceProvider),
  );
}
