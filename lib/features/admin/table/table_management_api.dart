import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/network/api_client.dart';
import '../../../shared/models/table_model.dart';

part 'table_management_api.g.dart';

class TableManagementApi {
  final Dio _dio;

  TableManagementApi(this._dio);

  Future<List<TableModel>> getTables() async {
    final response = await _dio.get('/restaurant/tables');
    final List data = response.data['data'];
    return data.map((json) => TableModel.fromJson(json)).toList();
  }

  Future<TableModel> createTable(int tableNumber, int capacity) async {
    final response = await _dio.post('/restaurant/tables', data: {
      'tableNumber': tableNumber,
      'capacity': capacity,
    });
    return TableModel.fromJson(response.data['data']);
  }

  Future<TableModel> updateTable(String id, {int? tableNumber, int? capacity, bool? isActive}) async {
    final body = <String, dynamic>{};
    if (tableNumber != null) body['tableNumber'] = tableNumber;
    if (capacity != null) body['capacity'] = capacity;
    if (isActive != null) body['isActive'] = isActive;
    final response = await _dio.put('/restaurant/tables/$id', data: body);
    return TableModel.fromJson(response.data['data']);
  }

  Future<TableModel> toggleTableStatus(String id, bool isActive) async {
    return updateTable(id, isActive: isActive);
  }

  Future<void> deleteTable(String id) async {
    await _dio.delete('/restaurant/tables/$id');
  }

  /// PNG bytes for printing or saving (QR encodes customer ordering URL).
  Future<Uint8List> downloadTableQrPng(String tableId) async {
    final response = await _dio.get<List<int>>(
      '/restaurant/tables/$tableId/qr/download',
      queryParameters: {'format': 'png'},
      options: Options(responseType: ResponseType.bytes),
    );
    final data = response.data;
    if (data == null) return Uint8List(0);
    return Uint8List.fromList(data);
  }

  Future<Map<String, dynamic>> getTableSession(String tableId) async {
    final response = await _dio.get('/restaurant/tables/$tableId/session');
    return response.data['data'];
  }
}

@Riverpod(keepAlive: true)
TableManagementApi tableManagementApi(Ref ref) {
  return TableManagementApi(ref.watch(apiClientProvider));
}
