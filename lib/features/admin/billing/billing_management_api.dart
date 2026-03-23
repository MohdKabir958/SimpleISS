import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/network/api_client.dart';

part 'billing_management_api.g.dart';

class BillingManagementApi {
  final Dio _dio;

  BillingManagementApi(this._dio);

  Future<List<dynamic>> getPendingPayments() async {
    final response = await _dio.get('/restaurant/sessions/active');
    return response.data['data'];
  }

  Future<void> completePayment(String sessionId, String method) async {
    await _dio.patch('/restaurant/sessions/$sessionId/complete-payment', data: {
      'paymentMethod': method,
    });
  }

  Future<void> closeSession(String sessionId, String paymentMethod) async {
    await _dio.patch('/restaurant/sessions/$sessionId/close', data: {
      'paymentMethod': paymentMethod,
    });
  }
}

@Riverpod(keepAlive: true)
BillingManagementApi billingManagementApi(Ref ref) {
  return BillingManagementApi(ref.watch(apiClientProvider));
}
