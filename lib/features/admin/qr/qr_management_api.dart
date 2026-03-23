import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/network/api_client.dart';

part 'qr_management_api.g.dart';

class QRManagementApi {
  final Dio _dio;

  QRManagementApi(this._dio);

  Future<String> getQRDownloadUrl(String tableId) async {
    final response = await _dio.get('/restaurant/tables/$tableId/qr/download');
    return response.data['data']['qrCodeUrl'];
  }

  Future<Map<String, dynamic>> getAllQRCodes() async {
    final response = await _dio.get('/restaurant/qr/all');
    return response.data['data'];
  }
}

@Riverpod(keepAlive: true)
QRManagementApi qrManagementApi(Ref ref) {
  return QRManagementApi(ref.watch(apiClientProvider));
}
