import 'package:dio/dio.dart';
import '../../shared/services/storage_service.dart';

class ApiInterceptor extends Interceptor {
  final StorageService storageService;
  final Dio dio;

  ApiInterceptor(this.storageService, this.dio);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Add auth token if exists
    final token = storageService.getAccessToken()?.trim();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    // Set JSON content type if not multipart
    if (options.data is! FormData) {
      options.headers['Content-Type'] = 'application/json';
    }

    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Handle 401 Unauthorized
    if (err.response?.statusCode == 401 && 
        err.requestOptions.path != '/auth/login' && 
        err.requestOptions.path != '/auth/refresh-token') {
      final refreshToken = storageService.getRefreshToken();
      if (refreshToken != null) {
        try {
          final refreshDio = Dio(BaseOptions(baseUrl: err.requestOptions.baseUrl));
          final refreshResponse = await refreshDio.post('/auth/refresh-token', data: {'refreshToken': refreshToken});
          
          final data = refreshResponse.data['data'];
          final newToken = data['accessToken'];
          final newRefreshToken = data['refreshToken'];
          
          if (newToken != null) await storageService.saveAccessToken(newToken);
          if (newRefreshToken != null) await storageService.saveRefreshToken(newRefreshToken);
        } catch (e) {
          // Refresh failed
          await storageService.clearAccessToken();
          await storageService.clearRefreshToken();
          return super.onError(err, handler);
        }

        // Retry the original request
        try {
          final options = err.requestOptions;
          options.headers['Authorization'] = 'Bearer ${storageService.getAccessToken()}';
          final cloneReq = await dio.fetch(options);
          return handler.resolve(cloneReq);
        } on DioException catch (retryErr) {
          return handler.reject(retryErr);
        }
      } else {
        await storageService.clearAccessToken();
        super.onError(err, handler);
      }
    } else {
      super.onError(err, handler);
    }
  }
}
