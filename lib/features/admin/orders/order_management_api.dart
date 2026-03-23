import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/network/api_client.dart';
import '../../../shared/models/order_model.dart';

part 'order_management_api.g.dart';

class OrderManagementApi {
  final Dio _dio;

  OrderManagementApi(this._dio);

  Future<List<OrderModel>> getOrders({String? status}) async {
    final response = await _dio.get('/restaurant/orders', queryParameters: {
      'status': ?status,
    });
    final List data = response.data['data'];
    return data.map((json) => OrderModel.fromJson(json)).toList();
  }

  Future<List<OrderModel>> getActiveOrders() async {
    final response = await _dio.get('/restaurant/orders/active');
    final List data = response.data['data'];
    return data.map((json) => OrderModel.fromJson(json)).toList();
  }

  Future<OrderModel> updateOrderStatus(String id, String status, {String? reason}) async {
    final response = await _dio.patch('/restaurant/orders/$id/status', data: {
      'status': status,
      'rejectionReason': ?reason,
    });
    return OrderModel.fromJson(response.data['data']);
  }
}

@Riverpod(keepAlive: true)
OrderManagementApi orderManagementApi(Ref ref) {
  return OrderManagementApi(ref.watch(apiClientProvider));
}
