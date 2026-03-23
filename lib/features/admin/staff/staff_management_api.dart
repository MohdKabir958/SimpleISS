import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';

class StaffManagementApi {
  final Dio _dio;
  StaffManagementApi(this._dio);

  Future<List<dynamic>> listStaff() async {
    final response = await _dio.get('/restaurant/staff');
    final data = response.data['data'];
    if (data is List) return data;
    return [];
  }

  Future<Map<String, dynamic>> createStaff({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _dio.post('/restaurant/staff', data: {
      'name': name,
      'email': email.trim().toLowerCase(),
      'password': password,
    });
    return response.data['data'] as Map<String, dynamic>;
  }

  Future<void> deleteStaff(String staffId) async {
    await _dio.delete('/restaurant/staff/$staffId');
  }
}

final staffManagementApiProvider = Provider<StaffManagementApi>((ref) {
  return StaffManagementApi(ref.watch(apiClientProvider));
});
