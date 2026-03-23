import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/network/api_client.dart';

part 'reports_api.g.dart';

class ReportsApi {
  final Dio _dio;

  ReportsApi(this._dio);

  Future<Map<String, dynamic>> getStats() async {
    final response = await _dio.get('/restaurant/reports/stats');
    return response.data['data'];
  }

  Future<Map<String, dynamic>> getRevenue() async {
    final response = await _dio.get('/restaurant/reports/revenue');
    return response.data['data'];
  }

  Future<List<dynamic>> getPopularItems() async {
    final response = await _dio.get('/restaurant/reports/popular-items');
    return response.data['data'];
  }
}

@Riverpod(keepAlive: true)
ReportsApi reportsApi(Ref ref) {
  return ReportsApi(ref.watch(apiClientProvider));
}
